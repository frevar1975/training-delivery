"""AI-3026 · Ejecutar junto a .env con python agent_gui.py"""
import os
import json
import threading
import tkinter as tk
from tkinter.scrolledtext import ScrolledText
from pathlib import Path
from queue import Queue, Empty
from uuid import uuid4

URL = "https://learn.microsoft.com/api/mcp"
QUESTION = "Consulta Microsoft Learn mediante MCP. ¿Qué comandos de Azure CLI necesito para crear una Azure Container App con identidad administrada del sistema? Incluye la fuente."
events, decisions = Queue(), Queue()


def emit(kind, value):
    events.put((kind, value))


def permission(name, arguments):
    try:
        arguments = json.dumps(json.loads(arguments), indent=2, ensure_ascii=False)
    except (TypeError, ValueError):
        pass
    emit("ask", f"{name}\n{URL}\n{arguments}")
    try:
        return decisions.get(timeout=300)
    except Empty:
        raise TimeoutError("Tiempo de aprobación agotado. Inicia otra consulta.") from None


def live(question):
    from dotenv import load_dotenv
    from azure.identity import DefaultAzureCredential
    from azure.ai.projects import AIProjectClient
    from azure.ai.projects.models import PromptAgentDefinition, MCPTool
    from openai.types.responses.response_input_param import McpApprovalResponse

    load_dotenv(Path(__file__).with_name(".env"))
    endpoint = os.getenv("PROJECT_ENDPOINT")
    model = os.getenv("MODEL_DEPLOYMENT_NAME")
    if not endpoint or not model:
        raise ValueError("Revisa PROJECT_ENDPOINT y MODEL_DEPLOYMENT_NAME en .env")
    emit("log", "Conectando a Foundry  ·  " + model)
    with (DefaultAzureCredential() as cred,
          AIProjectClient(endpoint=endpoint, credential=cred) as project,
          project.get_openai_client() as client):
        tool = MCPTool(server_label="api-specs", server_url=URL, require_approval="always")
        agent = project.agents.create_version(
            agent_name="DemoMCP-" + uuid4().hex[:10],
            definition=PromptAgentDefinition(model=model, tools=[tool],
                instructions="Responde en español. Consulta Microsoft Learn mediante MCP antes de responder. Cita las fuentes consultadas. Si se deniega el permiso, respeta la decisión y no vuelvas a pedirlo. Solo explica, nunca ejecutes comandos."))
        try:
            emit("log", f"{agent.name}  ·  versión {agent.version}")
            ref = {"agent_reference": {"name": agent.name, "type": "agent_reference"}}
            conversation = client.conversations.create()
            emit("log", "Conversación creada. Esperando al agente…")
            response = client.responses.create(conversation=conversation.id, input=question, extra_body=ref)
            for _ in range(12):
                approvals = []
                for item in response.output:
                    if item.type == "mcp_approval_request":
                        if item.server_label != "api-specs" or not item.id:
                            raise ValueError("Solicitud MCP inesperada. Se detuvo la consulta.")
                        allowed = permission(item.name, item.arguments)
                        approvals.append(McpApprovalResponse(type="mcp_approval_response",
                            approve=allowed, approval_request_id=item.id))
                    elif item.type == "mcp_call":
                        emit("log", f"MCP · {item.name} · {getattr(item, 'status', '')}")
                        if getattr(item, "output", None):
                            emit("log", "Extracto de la herramienta\n" + str(item.output)[:450])
                if not approvals:
                    emit("answer", response.output_text or f"Sin texto. Estado: {response.status}")
                    return
                response = client.responses.create(input=approvals, previous_response_id=response.id, extra_body=ref)
            raise RuntimeError("Se alcanzó el límite de rondas MCP.")
        finally:
            try:
                project.agents.delete_version(agent_name=agent.name, agent_version=agent.version)
                emit("log", "Versión temporal eliminada.")
            except Exception as exc:
                emit("log", f"Revisa la limpieza de {agent.name} en Foundry. {type(exc).__name__}")


def run(question, rehearsal):
    try:
        if rehearsal:
            emit("log", "ENSAYO LOCAL · Ejemplo fijo sin conexión a Azure")
            if permission("microsoft_docs_search", '{"query":"Azure Container Apps system assigned managed identity"}'):
                emit("answer", "RESPUESTA SIMULADA\n\nLa identidad del sistema pertenece a la aplicación. Como ejemplo, para habilitarla en una aplicación existente usarías\n\naz containerapp identity assign --name MI_APP --resource-group MI_GRUPO --system-assigned\n\nEn vivo, el agente generará la respuesta completa.")
            else:
                emit("answer", "ENSAYO · Permiso rechazado. No se consultó Microsoft Learn.")
        else:
            live(question)
    except Exception as exc:
        emit("log", f"{type(exc).__name__} · {str(exc)[:450]}")
    finally:
        emit("done", "")


def main():
    root = tk.Tk()
    root.title("AI-3026  /  Laboratorio 03")
    root.geometry("1120x710")
    bg, white, teal = "#101c32", "#f5f8ff", "#67e6cd"
    root.configure(bg=bg, padx=24, pady=18)
    def label(parent, title, size=12, color=white):
        return tk.Label(parent, text=title, bg=bg, fg=color, font=("Segoe UI", size, "bold"))
    def button(parent, title, command, color=teal):
        return tk.Button(parent, text=title, command=command, bg=color, fg=bg,
                         font=("Segoe UI", 11, "bold"), relief="flat", padx=16, pady=7)
    def box(parent, height, size):
        return ScrolledText(parent, height=height, width=1, wrap="word", font=("Segoe UI", size),
                            bg="#1b2c48", fg=white, insertbackground=white, relief="flat", padx=13, pady=10)
    label(root, "AI-3026     /     03     •     MICROSOFT FOUNDRY", 11, teal).pack(anchor="w")
    label(root, "¿Qué puede consultar el agente?", 22).pack(anchor="w", pady=(0,10))
    prompt = box(root, 3, 14)
    prompt.pack(fill="x")
    prompt.insert("end", QUESTION)
    bar = tk.Frame(root, bg=bg)
    bar.pack(fill="x", pady=12)
    rehearsal = tk.BooleanVar(value=False)
    def write(widget, value, clear=False):
        widget.config(state="normal")
        if clear:
            widget.delete("1.0", "end")
        widget.insert("end", value)
        widget.see("end")
        widget.config(state="disabled")
    def start():
        q = prompt.get("1.0", "end").strip()
        if not q:
            return
        while not decisions.empty():
            decisions.get_nowait()
        for w in (send, mode, prompt):
            w.config(state="disabled")
        write(trace, "", True)
        write(output, "", True)
        status.config(text="Consultando…")
        threading.Thread(target=run, args=(q, rehearsal.get()), daemon=True).start()
    send = button(bar, "Enviar pregunta", start)
    send.pack(side="left")
    mode = tk.Checkbutton(bar, text="Ensayo local (ejemplo fijo)", variable=rehearsal,
                          bg=bg, fg=white, selectcolor=bg, font=("Segoe UI", 11))
    mode.pack(side="left", padx=14)
    status = label(bar, "Listo", 11, teal)
    status.pack(side="right")
    panels = tk.Frame(root, bg=bg)
    panels.pack(fill="both", expand=True)
    left, right = [tk.Frame(panels, bg=bg) for _ in range(2)]
    panels.columnconfigure(0, weight=2, uniform="p")
    panels.columnconfigure(1, weight=3, uniform="p")
    panels.rowconfigure(0, weight=1)
    left.grid(row=0, column=0, sticky="nsew", padx=(0,14))
    right.grid(row=0, column=1, sticky="nsew")
    label(left, "01    Actividad y permisos MCP").pack(anchor="w", pady=6)
    label(right, "02    Respuesta del agente").pack(anchor="w", pady=6)
    def decide(ok):
        for b in buttons:
            b.config(state="disabled")
        write(trace, "Aprobado\n\n" if ok else "Rechazado\n\n")
        status.config(text="Procesando…")
        decisions.put(ok)
    actions = tk.Frame(left, bg=bg)
    actions.pack(side="bottom", fill="x", pady=6)
    buttons = [button(actions, "Aprobar", lambda: decide(True)),
               button(actions, "Rechazar", lambda: decide(False), "#ffb8a9")]
    for b in buttons:
        b.pack(side="left", padx=3)
        b.config(state="disabled")
    trace, output = box(left, 8, 12), box(right, 8, 14)
    for w in (trace, output):
        w.pack(fill="both", expand=True)
        w.config(state="disabled")
    write(trace, "Servidor MCP\n" + URL + "\n\nCada solicitud requiere tu aprobación.")
    write(output, "Aquí aparecerá la respuesta. Los comandos se muestran sin ejecutarse.")
    def poll():
        while not events.empty():
            kind, value = events.get_nowait()
            if kind == "done":
                for w in (send, mode, prompt):
                    w.config(state="normal")
                for b in buttons:
                    b.config(state="disabled")
                status.config(text="Ensayo finalizado" if rehearsal.get() else "Finalizado")
            elif kind == "answer":
                write(output, value, True)
                output.yview_moveto(0)
            else:
                write(trace, value + "\n\n")
                if kind == "ask":
                    status.config(text="Permiso pendiente · 5 min")
                    for b in buttons:
                        b.config(state="normal")
        root.after(100, poll)
    poll()
    root.mainloop()


if __name__ == "__main__":
    main()
