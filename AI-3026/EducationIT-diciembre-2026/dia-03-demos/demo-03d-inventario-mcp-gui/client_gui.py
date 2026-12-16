"""AI-3026 | Demo 03D. Guardar junto a server.py y .env. Python 3.11+."""
import asyncio
import json
import os
import sys
import threading
import tkinter as tk
from tkinter.scrolledtext import ScrolledText
from contextlib import ExitStack
from pathlib import Path
from queue import Queue, Empty
from uuid import uuid4
from mcp import ClientSession, StdioServerParameters
from mcp.client.stdio import stdio_client

ROOT = Path(__file__).resolve().parent
STOCK, SALES = "get_inventory_levels", "get_weekly_sales"
events, jobs = Queue(), Queue()
stop = threading.Event()


def emit(kind, value):
    events.put((kind, value))


def classify(stock, sales):
    if stock < 10 and sales > 15:
        return "Reabastecer"
    if stock > 20 and sales < 5:
        return "Liquidar"
    return "Sin regla"


async def read_tool(session, name, origin):
    if name not in (STOCK, SALES):
        raise ValueError("Herramienta desconocida")
    emit("log", f"{origin}  →  {name}()")
    result = await asyncio.wait_for(session.call_tool(name, {}), 25)
    if getattr(result,"is_error",getattr(result,"isError",False)):
        raise RuntimeError(str(result.content)[:250])
    data = getattr(result,"structured_content",None) or getattr(result, "structuredContent", None)
    if not data:
        data = json.loads(result.content[0].text)
    if isinstance(data, dict) and isinstance(data.get("result"), dict):
        data = data["result"]
    if not isinstance(data, dict) or not data or not all(type(v) is int for v in data.values()):
        raise ValueError("Se esperaba un diccionario de productos y unidades.")
    emit("log", f"Recibidos {len(data)} productos · {sum(data.values())} unidades")
    return data


async def refresh(session):
    a = await read_tool(session, STOCK, "Tablero")
    b = await read_tool(session, SALES, "Tablero")
    if a.keys() != b.keys():
        raise ValueError("Los productos de inventario y ventas no coinciden.")
    rows = [(p, a[p], b[p], classify(a[p], b[p])) for p in a]
    emit("rows", rows)
    return rows


def cleanup(project, agent):
    try:
        project.agents.delete_version(agent_name=agent.name, agent_version=agent.version)
        emit("log", "Versión temporal eliminada.")
    except Exception as exc:
        emit("error", f"Revisa {agent.name} en Foundry. Falló la limpieza ({type(exc).__name__}).")


def connect(stack, tools):
    from dotenv import load_dotenv
    from azure.identity import DefaultAzureCredential
    from azure.ai.projects import AIProjectClient
    from azure.ai.projects.models import FunctionTool, PromptAgentDefinition
    load_dotenv(ROOT / ".env")
    endpoint, model = os.getenv("PROJECT_ENDPOINT"), os.getenv("MODEL_DEPLOYMENT_NAME")
    if not endpoint or not model:
        raise ValueError("Completa PROJECT_ENDPOINT y MODEL_DEPLOYMENT_NAME en .env")
    cred = stack.enter_context(DefaultAzureCredential())
    project = stack.enter_context(AIProjectClient(endpoint=endpoint, credential=cred))
    client = stack.enter_context(project.get_openai_client())
    definitions = [FunctionTool(name=t.name, description=t.description or t.name,
                    parameters={"type":"object", "properties":{}, "required":[],
                                "additionalProperties":False}, strict=True)
                   for t in tools if t.name in (STOCK, SALES)]
    agent = project.agents.create_version(agent_name="inventory-demo-" + uuid4().hex[:10],
        definition=PromptAgentDefinition(model=model, tools=definitions, instructions=(
            "Eres especialista en inventario. Responde en español, con texto breve y sin tablas Markdown. "
            "Para datos de inventario o ventas usa la herramienta correspondiente. Para recomendaciones "
            "consulta ambas herramientas en el turno actual. Recomienda reabastecer si stock < 10 y ventas "
            "semanales > 15. Recomienda liquidar si stock > 20 y ventas semanales < 5. En otros casos "
            "indica que no aplica ninguna regla. Justifica con cifras. No inventes datos ni ejecutes compras.")))
    stack.callback(cleanup, project, agent)
    emit("log", f"Foundry · {model} · {agent.name}")
    return client, agent.name, client.conversations.create().id


async def ask(session, connection, question):
    client, name, conversation = connection
    ref = {"agent_reference":{"name":name, "type":"agent_reference"}}
    args = dict(input=question, conversation=conversation)
    for _ in range(10):
        if stop.is_set():
            return
        response = client.responses.create(extra_body=ref, **args)
        if response.status in ("failed", "incomplete", "cancelled"):
            raise RuntimeError(f"Foundry · {response.status} · {getattr(response,'error',None)}")
        outputs = []
        for item in response.output:
            if item.type != "function_call":
                continue
            if json.loads(item.arguments or "{}") != {}:
                raise ValueError("Estas herramientas no aceptan argumentos.")
            data = await read_tool(session, item.name, "Agente")
            outputs.append(dict(type="function_call_output", call_id=item.call_id,
                                output=json.dumps(data, ensure_ascii=False)))
        if not outputs:
            emit("answer", response.output_text or "El agente terminó sin texto.")
            return
        args = dict(previous_response_id=response.id, input=outputs)
    raise RuntimeError("Se alcanzó el límite de rondas de herramientas.")


async def worker():
    path = ROOT / "server.py"
    if not path.is_file():
        raise FileNotFoundError("Guarda client_gui.py junto a server.py")
    params = StdioServerParameters(command=sys.executable, args=[str(path)])
    async with stdio_client(params) as streams, ClientSession(*streams) as session:
        await asyncio.wait_for(session.initialize(), 30)
        tools = (await session.list_tools()).tools
        names = {t.name for t in tools}
        emit("log", "Descubrimiento MCP · STDIO\n" + "\n".join(sorted(names)))
        if not {STOCK, SALES} <= names:
            raise ValueError("Verifica las dos herramientas de server.py")
        with ExitStack() as stack:
            connection = None
            jobs.put(("refresh", ""))
            while not stop.is_set():
                try:
                    cmd, question = jobs.get_nowait()
                except Empty:
                    await asyncio.sleep(.1)
                    continue
                try:
                    if cmd == "refresh":
                        await refresh(session)
                    elif cmd == "local":
                        rows = await refresh(session)
                        emit("local", "\n".join(action + " · " + ", ".join(
                            p for p, _, _, c in rows if c == action)
                            for action in ("Reabastecer", "Liquidar", "Sin regla")))
                    else:
                        if connection is None:
                            connection = connect(stack, tools)
                        await ask(session, connection, question)
                except Exception as exc:
                    emit("error", f"{type(exc).__name__} · {str(exc)[:450]}")
                    if cmd == "chat":
                        connection = None
                        stack.close()
                finally:
                    emit("ready", "")


def run():
    try:
        asyncio.run(worker())
    except Exception as exc:
        while hasattr(exc, "exceptions"):
            exc = exc.exceptions[0]
        emit("error", f"{type(exc).__name__} · {exc}")
    finally:
        emit("end", "")


def main():
    root = tk.Tk()
    root.title("AI-3026   /   Inventario MCP")
    root.geometry("1200x760")
    bg, panel, ink, mint, coral, muted = "#101c32","#1b2c48","#f4f8ff","#68e5cc","#ffb49d","#b6c9e5"
    root.configure(bg=bg, padx=18, pady=12)
    def label(parent, text, size=11, color=ink, base=bg):
        return tk.Label(parent, text=text, font=("Segoe UI",size,"bold"), fg=color,bg=base,anchor="w")
    def frame(parent):
        return tk.Frame(parent,bg=bg)
    def box(parent, size):
        w = ScrolledText(parent, bg=panel,fg=ink,wrap="word",width=1,height=3,
                         font=("Segoe UI",size),relief="flat",padx=10,pady=6,state="disabled")
        w.pack(fill="both",expand=True)
        return w
    def add(w, title, msg):
        w.config(state="normal")
        w.tag_config("title",foreground=mint,font=("Segoe UI",11,"bold"))
        if title:
            w.insert("end", title+"\n", "title")
        w.insert("end",msg+"\n\n")
        w.see("end")
        w.config(state="disabled")
    controls = []
    def button(parent, title, fn, primary=False):
        w = tk.Button(parent,text=title,command=fn,bg=mint if primary else panel,
                      fg=bg if primary else ink,relief="flat",font=("Segoe UI",10,"bold"),
                      padx=10,pady=6,state="disabled")
        w.pack(side="left",padx=(0,6))
        controls.append(w)
    top = frame(root)
    top.pack(fill="x")
    label(top,"AI-3026    /    DEMO 03D     •     MCP LOCAL",10,mint).pack(side="left")
    status = label(top,"Iniciando server.py…",10)
    status.pack(side="right")
    label(root,"Inventario y ventas semanales",20).pack(anchor="w")
    cards = frame(root)
    cards.pack(fill="x",pady=8)
    counters = []
    for i,(name,color) in enumerate(zip(("EN STOCK","VENTAS · 7 DÍAS","REABASTECER","LIQUIDAR"),(ink,ink,mint,coral))):
        cards.columnconfigure(i,weight=1,uniform="cards")
        card = tk.Frame(cards,bg=panel,padx=12,pady=5)
        card.grid(row=0,column=i,sticky="ew",padx=(0,5))
        label(card,name,9,muted,panel).pack(anchor="w")
        value = label(card,"—",17,color,panel)
        value.pack(anchor="w")
        counters.append(value)
    body = frame(root)
    body.pack(fill="both",expand=True)
    body.rowconfigure(0,weight=1)
    for i in range(2):
        body.columnconfigure(i,weight=1,uniform="body")
    left,right = frame(body),frame(body)
    left.grid(row=0,column=0,sticky="nsew",padx=(0,12))
    right.grid(row=0,column=1,sticky="nsew")
    bar = frame(left)
    bar.pack(fill="x",pady=4)
    button(bar,"Actualizar datos",lambda:submit("refresh"))
    button(bar,"Aplicar reglas sin Azure",lambda:submit("local"))
    table = frame(left)
    table.pack(fill="x")
    for i in range(4):
        table.columnconfigure(i,weight=1)
    def draw(rows):
        for w in table.winfo_children():
            w.destroy()
        for i,row in enumerate([("Producto","Stock","Ventas","Regla local")]+rows):
            for j,val in enumerate(row):
                color = muted if not i else {"Liquidar":coral,"Reabastecer":mint}.get(val,ink)
                cell = label(table,str(val),10,color,panel if i%2 else bg)
                cell.grid(row=i,column=j,sticky="ew",ipadx=3,ipady=1)
        values = [sum(r[1] for r in rows),sum(r[2] for r in rows)]
        values += [sum(r[3]==s for r in rows) for s in ("Reabastecer","Liquidar")]
        for w,v in zip(counters,values):
            w.config(text=str(v))
    label(left,"Actividad MCP  /  Origen de cada llamada",11,mint).pack(anchor="w",pady=5)
    log = box(left,10)
    label(right,"Conversación con Foundry",13).pack(anchor="w",pady=6)
    bottom = frame(right)
    bottom.pack(side="bottom",fill="x")
    chat = box(right,12)
    add(chat,"Cómo empezar","El tablero consulta server.py al abrirse. Para probar sin Azure, pulsa «Aplicar reglas sin Azure». Para usar Foundry, elige una pregunta y pulsa Enviar.")
    opts = frame(bottom)
    opts.pack(fill="x",pady=5)
    prompt = tk.Text(bottom,height=3,wrap="word",font=("Segoe UI",12),bg=panel,fg=ink,
                     insertbackground=ink,relief="flat",padx=8,pady=5)
    prompt.pack(fill="x")
    def fill(q):
        prompt.delete("1.0","end")
        prompt.insert("1.0",q)
    for title,q in [("Inventario","Consulta el inventario de todos los productos."),
                    ("Ventas","Consulta las ventas semanales de cada producto."),
                    ("Recomendaciones","Consulta las dos herramientas. ¿Qué productos debo reabastecer o liquidar? Justifica con cifras.")]:
        button(opts,title,lambda q=q:fill(q))
    fill(q)
    sendbar = frame(bottom)
    sendbar.pack(fill="x",pady=5)
    button(sendbar,"Enviar a Foundry",lambda:submit("chat"),True)
    label(sendbar,"Ctrl + Enter",9,muted).pack(side="left")
    def enable(on):
        for w in controls:
            w.config(state="normal" if on else "disabled")
    def submit(cmd):
        if controls[0]["state"]=="disabled":
            return
        q = prompt.get("1.0","end").strip()
        if cmd=="chat":
            if not q:
                return
            add(chat,"Tú",q)
        enable(False)
        status.config(text="Consultando Foundry…" if cmd=="chat" else "Leyendo MCP…")
        jobs.put((cmd,q))
    root.bind("<Control-Return>",lambda e:submit("chat"))
    def close():
        enable(False)
        stop.set()
        status.config(text="Cerrando sesión y limpiando recursos…")
        if not thread.is_alive():
            root.destroy()
    root.protocol("WM_DELETE_WINDOW",close)
    def pump():
        while not events.empty():
            kind,msg = events.get_nowait()
            if kind=="rows":
                draw(msg)
            elif kind=="log":
                add(log,"",msg)
            elif kind=="ready" and not stop.is_set():
                enable(True)
                status.config(text="MCP conectado")
            elif kind=="end":
                if stop.is_set():
                    root.destroy()
                    return
                enable(False)
                status.config(text="MCP desconectado · revisa la terminal")
            elif kind in ("answer","local","error"):
                add(chat,{"answer":"Agente Foundry","local":"Reglas locales · sin IA","error":"Aviso"}[kind],msg)
                if kind=="error":
                    print(msg,file=sys.stderr)
                    if stop.is_set():
                        from tkinter.messagebox import showwarning
                        showwarning("Cierre",msg)
        root.after(80,pump)
    thread = threading.Thread(target=run,daemon=True)
    thread.start()
    pump()
    root.mainloop()


if __name__ == "__main__":
    main()
