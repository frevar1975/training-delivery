"""Genera SVG locales, sin descargas ni dependencias externas. Python 3.9+."""
from pathlib import Path
import sys, json, html, textwrap
from architecture_data import D
ROOT=Path(__file__).resolve().parent.parent
OUT=ROOT/"arquitecturas"
OUT.mkdir(exist_ok=True)
X=[35,327,619,911]
Y=[154,343,532]
W,H=232,110
COLORS={"data":"#0078d4","control":"#7651ac","evidence":"#008477","optional":"#728198","blocked":"#bd3434"}
STYLES={"person":("#53677a","user"),"terminal":("#53677a","terminal"),"identity":("#7651ac","user"),"shield":("#7651ac","shield"),"lock":("#a64736","lock"),"key":("#0985b5","key"),"cloud":("#0078d4","cloud"),"folder":("#0078d4","folder"),"app":("#0078d4","app"),"api":("#0078d4","api"),"network":("#0078d4","network"),"vm":("#0078d4","vm"),"database":("#0078d4","database"),"file":("#008477","file"),"list":("#008477","list"),"dashboard":("#008477","dashboard"),"log":("#008477","list"),"check":("#008477","check"),"agent":("#7651ac","agent"),"container":("#0078d4","container")}
# Original pictograms, not Microsoft trademarks/logos.
ICON={
"user":'<circle cx="16" cy="9" r="5"/><path d="M5 28v-3a11 11 0 0 1 22 0v3z"/>',
"shield":'<path d="M16 3 28 8v9c0 7-5 11-12 15C9 28 4 24 4 17V8z"/><path d="m10 17 4 4 8-9"/>',
"lock":'<rect x="6" y="14" width="20" height="16" rx="3"/><path d="M10 14V9a6 6 0 0 1 12 0v5M16 20v4"/>',
"key":'<circle cx="10" cy="11" r="7"/><path d="m15 16 13 13m-7-7 5-5m-1 9 5-5"/>',
"cloud":'<path d="M7 25a7 7 0 0 1-2-13 10 10 0 0 1 19-2 7.5 7.5 0 1 1 1 15z"/>',
"folder":'<path d="M3 8h11l4 4h11v16H3z"/><path d="M3 12h26"/>',
"app":'<rect x="3" y="5" width="26" height="23" rx="3"/><path d="M3 12h26M7 9h1m3 0h1m3 0h1m-5 9-3 3 3 3m10-6 3 3-3 3"/>',
"api":'<path d="m11 4-8 12 8 12m10-24 8 12-8 12m-3-24-4 24"/>',
"network":'<rect x="3" y="3" width="9" height="9" rx="2"/><rect x="20" y="3" width="9" height="9" rx="2"/><rect x="11.5" y="21" width="9" height="9" rx="2"/><path d="M7.5 12v5h17v-5M16 17v4"/>',
"vm":'<rect x="2" y="4" width="28" height="21" rx="2"/><path d="M12 25v5m8-5v5M8 30h16M7 10h18v10H7z"/>',
"database":'<ellipse cx="16" cy="7" rx="12" ry="5"/><path d="M4 7v18c0 7 24 7 24 0V7M4 16c0 7 24 7 24 0"/>',
"file":'<path d="M7 3h12l7 7v19H7zM19 3v8h7M11 16h10m-10 5h10m-10 5h7"/>',
"list":'<rect x="4" y="3" width="24" height="27" rx="3"/><path d="M9 10h1m5 0h8M9 17h1m5 0h8M9 24h1m5 0h8"/>',
"dashboard":'<rect x="3" y="3" width="26" height="27" rx="3"/><path d="M8 24v-7m6 7V12m6 12v-4m5 4V8"/>',
"check":'<circle cx="16" cy="16" r="13"/><path d="m9 16 5 5 10-11"/>',
"terminal":'<rect x="2" y="5" width="28" height="22" rx="3"/><path d="m7 11 5 5-5 5m9 0h8"/>',
"agent":'<rect x="5" y="8" width="22" height="20" rx="5"/><path d="M16 8V3m-3 0h6M1 16h4m22 0h4m-21 6h12"/><circle cx="11" cy="15" r="1.5"/><circle cx="21" cy="15" r="1.5"/>',
"container":'<path d="m16 3 13 7v14l-13 7-13-7V10zM3 10l13 7 13-7M16 17v14M9 6l14 8"/>'
}
def esc(s):return html.escape(str(s),quote=True)
def rect(x,y,w,h,fill,stroke="none",rx=8,extra=""):
    return f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="{rx}" fill="{fill}" stroke="{stroke}" {extra}/>'
def txt(x,y,s,size=14,color="#263b50",weight=400,anchor="start",extra=""):
    return f'<text x="{x}" y="{y}" font-size="{size}" font-weight="{weight}" fill="{color}" text-anchor="{anchor}" {extra}>{esc(s)}</text>'
def lines(s,n):
    return textwrap.wrap(s,n,break_long_words=False,break_on_hyphens=False)
def width(s,size,weight=400):
    # Conservative estimate for Segoe UI/Arial; no third-party dependency.
    return size*sum(.31 if x in "ilI1.,:;!| " else .85 if x in "MW@%&" else .66 if x.isupper() else .58 for x in s)*(1.04 if weight>=600 else 1)
def wrap_px(s,max_width,size,weight=400):
    out=[];line=""
    for word in s.split():
        test=(line+" "+word).strip()
        if line and width(test,size,weight)>max_width:out.append(line);line=word
        else:line=test
    if line:out.append(line)
    return out
def header(title,description,height,tag=None):
    parts=[f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1200 {height}" role="img" aria-labelledby="title desc" font-family="Segoe UI, Arial, sans-serif">',f'<title id="title">{esc(title)}</title><desc id="desc">{esc(description)}</desc>',rect(0,0,1200,height,"#fff","none",0)]
    parts.append('<defs>'+''.join(f'<marker id="{k}" markerWidth="8" markerHeight="8" refX="7" refY="4" orient="auto" markerUnits="userSpaceOnUse"><path d="M0 0L8 4L0 8z" fill="{c}"/></marker>' for k,c in COLORS.items())+'</defs>')
    parts += [txt(32,31,tag or "SC-500  /  ARQUITECTURA DE PRÁCTICA",13,"#53677a",700),txt(32,70,title,27,"#162f48",700)]
    return parts
def icon(x,y,kind,scale=1):
    color,symbol=STYLES[kind]
    return f'<g transform="translate({x} {y}) scale({scale})" fill="none" stroke="{color}" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">{ICON[symbol]}</g>'
def node(n):
    id,c,r,kind,title,*detail=n
    x,y=X[c],Y[r]; color,_=STYLES[kind]
    out=[rect(x,y,W,H,"#ffffff","#bacbdc",7),rect(x,y,5,H,color,"none",2),rect(x+12,y+12,39,39,"#f0f5fa","none",8),icon(x+16,y+16,kind,.95)]
    size=15
    title_lines=wrap_px(title,159,size,700)
    while len(title_lines)>2 or max(width(l,size,700) for l in title_lines)>159:
        size-=.5;title_lines=wrap_px(title,159,size,700)
    assert size>=12,(id,title_lines)
    for i,l in enumerate(title_lines):out.append(txt(x+61,y+25+i*17,l,size,"#173550",700))
    # Details occupy their own line(s); long labels use two short lines at most each.
    detail_lines=[]
    size=12.5
    for d in detail:detail_lines.extend(wrap_px(d,205,size))
    while len(detail_lines)>3 or max(width(l,size) for l in detail_lines)>205:
        size-=.5;detail_lines=[l for d in detail for l in wrap_px(d,205,size)]
    assert size>=11,(id,detail_lines)
    for i,l in enumerate(detail_lines):out.append(txt(x+14,y+67+i*15,l,size,"#435a70"))
    return ''.join(out)
def edge(a,b,kind,label,nodes):
    s,t=nodes[a],nodes[b]; x,y=X[s[1]],Y[s[2]]; u,v=X[t[1]],Y[t[2]]
    # Arrow between adjacent boxes, or a diagonal using the horizontal corridor.
    if y==v:
        assert abs(s[1]-t[1])==1,(a,b)
        if u>x: p=(x+W,y+H/2);q=(u-5,v+H/2)
        else: p=(x,y+H/2);q=(u+W+5,v+H/2)
        route=f'M {p[0]} {p[1]} L {q[0]} {q[1]}'; lx=(p[0]+q[0])/2;ly=p[1]-17; lim=10
    elif x==u:
        assert abs(s[2]-t[2])==1,(a,b)
        if v>y:p=(x+W/2,y+H);q=(u+W/2,v-5)
        else:p=(x+W/2,y);q=(u+W/2,v+H+5)
        route=f'M {p[0]} {p[1]} L {q[0]} {q[1]}'; lx=p[0]+10;ly=(p[1]+q[1])/2-4; lim=18
    else:
        assert abs(s[1]-t[1])==1 and abs(s[2]-t[2])==1,(a,b)
        # Exit vertically, turn in the gap, arrive vertically. Offset from vertical centerline.
        delta=1 if v>y else -1
        p=(x+W*.72,y+H if delta==1 else y)
        q=(u+W*.25,v-5 if delta==1 else v+H+5)
        mid=(p[1]+q[1])/2
        route=f'M {p[0]} {p[1]} V {mid} H {q[0]} V {q[1]}';lx=(p[0]+q[0])/2;ly=mid-9;lim=18
    color=COLORS[kind]; dash="" if kind=="data" else 'stroke-dasharray="7 5"'
    out=[f'<path d="{route}" fill="none" stroke="{color}" stroke-width="2.1" {dash} marker-end="url(#{kind})"/>']
    if label:
        ls=lines(label,lim)
        assert len(ls)<=2,(a,b,label)
        anchor="middle" if y==v or x!=u else "start"
        # White paint behind label ensures the label does not disappear into group lines.
        for i,l in enumerate(ls): out.append(txt(lx,ly+i*12,l,10.8,color,650,anchor,'paint-order="stroke" stroke="#fff" stroke-width="3.5" stroke-linejoin="round"'))
    return ''.join(out)
def render_demo(id,d):
    des=d["outcome"]+" "+d["explanation"]
    parts=header(d["title"],des,774,f"SC-500   /   {'LAB' if id=='00' else 'DEMO'} {id}   /   ARQUITECTURA DE PRÁCTICA")
    env="TENANT COPILOT · MCT" if d["env"]=="mct" else "SUSCRIPCIÓN AZURE ACTUAL"
    color="#7651ac" if d["env"]=="mct" else "#0078d4"
    parts += [rect(20,92,266,565,"#f7f9fc","#c7d2df",8),txt(35,118,"EQUIPO / USUARIOS",13,"#53677a",700),txt(35,137,"Contexto de ejecución",12,"#53677a"),rect(307,92,866,565,"#f5faff" if d["env"]=="azure" else "#faf7ff",color,8,'stroke-width="1.6"'),txt(325,118,env,13,color,700),txt(325,137,d["scope"],12,"#40566c")]
    for name,c0,r0,c1,r1 in d["groups"]:
        gx,gy=X[c0]-10,Y[r0]-10;gw=X[c1]+W+10-gx;gh=Y[r1]+H+10-gy
        parts.append(rect(gx,gy,gw,gh,"#e6f3ff","#6e9bc0",6,'stroke-dasharray="5 4" stroke-width="1.5"'))
        parts.append(txt(gx+5,gy+6,name,10.5,"#246493",700))
    nodes={n[0]:n for n in d["nodes"]}
    assert len(nodes)==len(d["nodes"])
    assert len({(n[1],n[2]) for n in d["nodes"]})==len(nodes)
    for e in d["edges"]:parts.append(edge(*e,nodes))
    for n in d["nodes"]:parts.append(node(n))
    parts += [rect(20,669,1153,66,"#e9f5f0","#b7d9cb",7),icon(34,683,"check",.92),txt(76,691,d["outcome"],16,"#075b48",700),txt(76,716,d["explanation"],12.7,"#2e514b")]
    pos=32
    for kind,caption in [("data","Flujo de acceso / datos"),("control","Control / configuración"),("evidence","Evidencia / telemetría"),("optional","Condicional / conceptual"),("blocked","Denegación")]:
        parts.append(f'<path d="M{pos} 754h29" stroke="{COLORS[kind]}" stroke-width="2" '+('' if kind=="data" else 'stroke-dasharray="5 3"')+f' marker-end="url(#{kind})"/>')
        parts.append(txt(pos+39,759,caption,11.5,"#435a70"));pos+=231
    parts.append("</svg>")
    return "\n".join(parts)
CLASS={
1:("Identidad y acceso","Separar control de recursos de identidad M365."),
2:("Protección de secretos y gobernanza","Mínimo privilegio, protección de datos y control de cambios."),
3:("Seguridad de datos","Combinar identidad, conectividad y auditoría para Storage y SQL."),
4:("Seguridad de red y servidores","Segmentación, acceso temporal, Arc, Defender y cifrado de discos."),
5:("Seguridad de datos para IA","Reducir exposición en Microsoft 365 antes de usar Copilot."),
6:("Seguridad de workloads de IA y contenedores","Controlar acceso e inferencia y revisar postura de recursos."),
7:("Aplicaciones, postura y agentes","Proteger apps Azure y agentes M365 sin mezclar directorios."),
8:("Operaciones de seguridad","Separar SIEM Azure y Security Copilot MCT; decisiones con evidencia.")
}
MINI={
"01":("Usuario → ARM","RBAC del RG","Reader / Contributor"),"02":("App Service → Key Vault","Identidad administrada / RBAC","Prueba 403 / 200"),"03":("Usuario → Office 365","CA Report-only","What If / Sign-in logs"),"04":("Python MSAL → Entra","Public client / User.Read","Claims sin secretos"),"14":("Usuario → PIM","Eligible / Active temporal","Audit history"),"05":("ARM / Key Vault","Secrets Officer","Versiones y metadata"),"06":("App Service → Key Vault","Grant / Revoke Secrets User","403 → 200 → 403"),"07":("Secreto → Recover","Soft Delete / Purge Protection","Retención y recuperación"),"08":("ARM → Azure Policy","Audit / Deny CentroCosto","Compliance / error"),"09":("ARM → NSG","CanNotDelete / ReadOnly","ScopeLocked"),"10":("Cliente → Blob","SAS / Storage firewall","Blob logs / Defender"),"11":("Cliente privado → SQL","Entra / PE / DNS","Auditoría / Log Analytics"),"12":("Hub ↔ Spoke → Blob","NSG / ASG / Private Link","Network Watcher"),"13":("SharePoint → Copilot","ACL / etiquetas / DLP","DSPM IA y remediación"),"15":("Cliente → APIM → Foundry","Auth / token limit / guardrails","401/403 / 429 / respuesta"),"16":("Inventario → Defender","Plan de AI Services","Recomendaciones / alertas"),"17":("AKS → ACR","Kubelet identity / red","Events / Defender"),"18":("Cliente → WAF / APIM → App","WAF / auth / access restrictions","WAF logs / prueba"),"19":("Inventario → Defender CSPM","Secure Score / Attack paths","Owner y fecha"),"20":("Agente → recursos","Agent ID / CA si elegible","XDR / blast radius"),"21":("Azure Activity → Sentinel","Conector / KQL / automation","Incidente / playbook"),"22":("SOC → Security Copilot","Capacidad / plugins autorizados","Fuentes y validación humana")
}
MINI.update({
"23":("Administrador → JIT → VM","NSG / Trusted Launch","IP flow antes/después"),
"24":("Servidor externo → Azure Arc","Connected Machine agent","Estado Connected"),
"25":("VM → Defender for Servers","Plan / cobertura / evaluación","Recomendaciones / CVE"),
"26":("Key Vault → DES → disco","PMK vs CMK / RBAC","Encryption type / DES ID")
})
def render_class(c,cat):
    ds=[i for i in cat if i["cl"]==c]
    if len(ds)==1:
        d=ds[0]; return render_demo(d["id"],D[d["id"]]).replace("SC-500   /   DEMO "+d["id"]+"   /   ARQUITECTURA DE PRÁCTICA",f"SC-500   /   CLASE {c:02d}   /   ARQUITECTURA DE PRÁCTICA",1)
    buckets=[(env,[d for d in ds if d["environment"]==env]) for env in ("azure","mct")]
    buckets=[(e,g) for e,g in buckets if g]
    height=167+sum(48+150*((len(g)+2)//3)+20 for e,g in buckets)+55
    title,sub=CLASS[c]
    parts=header(title,sub,height,f"SC-500  /  CLASE {c:02d}  /  MAPA DE LABORATORIOS")
    parts.append(txt(32,96,sub,16,"#53677a"))
    y=120
    for env,g in buckets:
        color="#0078d4" if env=="azure" else "#7651ac"
        rows=(len(g)+2)//3
        parts.append(rect(20,y,1160,48+150*rows,"#f5faff" if env=="azure" else "#faf7ff",color,8,'stroke-width="1.5"'))
        parts.append(txt(36,y+24,"SUSCRIPCIÓN AZURE ACTUAL · DIRECTORIO ASOCIADO" if env=="azure" else "TENANT COPILOT · DIRECTORIO MCT",14,color,700))
        for ix,d in enumerate(g):
            cols=min(3,len(g)); card_w=(1128-14*(cols-1))/cols
            x=36+(ix%cols)*(card_w+14); yy=y+38+(ix//cols)*150
            flow,control,evidence=MINI[d["id"]]
            parts.extend([rect(x,yy,card_w,139,"#fff","#bacbdc",7),txt(x+12,yy+21,"DEMO "+d["id"],11,color,700),txt(x+12,yy+42,flow,15,"#173550",700),icon(x+14,yy+53,"shield",.56),txt(x+38,yy+69,control,12,"#59447c",600),icon(x+14,yy+81,"log",.56),txt(x+38,yy+97,evidence,12,"#00796c",600),txt(x+12,yy+122,d["environment"]=="mct" and "Graph / portales M365" or "Azure CLI / portal Azure",11,"#53677a")])
        y+=48+150*rows+20
    parts.append(rect(20,y,1160,58,"#e9f5f0","#b7d9cb",7))
    parts.append(txt(36,y+24,"Escenarios de práctica independientes; no implican un despliegue compartido.",15,"#075b48",700))
    parts.append(txt(36,y+45,"Cada demo detalla flujos y evidencias. Los cambios y conexiones requieren autorización dentro de su propio entorno.",12,"#2e514b"))
    parts.append("</svg>")
    return "\n".join(parts)
def main():
    cat=json.loads((ROOT/"scripts/catalog.json").read_text(encoding="utf-8"))
    assert set(D)=={"00",*(d["id"] for d in cat)}
    for id,d in sorted(D.items()):
        (OUT/f"demo-{id}.svg").write_text(render_demo(id,d),encoding="utf-8")
    for c in CLASS:(OUT/f"lab-{c:02d}.svg").write_text(render_class(c,cat),encoding="utf-8")
    print(f"Generados {len(D)} diagramas individuales y {len(CLASS)} mapas de clase.")
if __name__=="__main__":main()
