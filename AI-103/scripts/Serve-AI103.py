"""Serve the AI-103 portal strictly on loopback; private SC-500 profiles are read only."""
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
import argparse, json, os, re, webbrowser
from urllib.parse import urlsplit

ROOT = Path(__file__).resolve().parent.parent
PROFILE_FILE = Path(os.environ.get("LOCALAPPDATA") or Path.home()/".config")/"SC500-Peru"/"profiles.json"
GUID = re.compile(r"^[0-9a-f]{8}-(?:[0-9a-f]{4}-){3}[0-9a-f]{12}$", re.I)
def mask(s):
    return s[:4]+"…"+s[-4:] if isinstance(s,str) and GUID.fullmatch(s) and s!="00000000-0000-0000-0000-000000000000" else None

def summary():
    result={k:{"configured":False} for k in ("azure","copilot","antiguo")}
    try:
        data=json.loads(PROFILE_FILE.read_text(encoding="utf-8-sig"))
        if data.get("schemaVersion")!=1: return {"profiles":result}
        src={k:data.get("tenants",{}).get(k) or {} for k in ("copilot","antiguo")}
        src["azure"]=data.get("azure") or {}
        for key,p in src.items():
            tid=p.get("tenantId")
            if not mask(tid) or any(str(tid).lower()==str(q.get("tenantId")).lower() for k,q in src.items() if k!=key): continue
            if key=="azure" and not mask(p.get("subscriptionId")): continue
            if key!="azure" and not p.get("admin"): continue
            if key=="azure" and any(str(p.get("domain","")).lower() and str(p.get("domain","")).lower()==str(q.get("domain","")).lower() for k,q in src.items() if k!="azure"): continue
            result[key]={"configured":True,"maskedId":mask(tid)}
            if key=="azure":
                result[key]["maskedSubscriptionId"]=mask(p.get("subscriptionId"))
                region=p.get("location")
                if isinstance(region,str) and re.fullmatch(r"[a-z0-9-]{2,40}",region):result[key]["region"]=region
    except (OSError,ValueError,TypeError,AttributeError): pass
    return {"profiles":result}

class Handler(SimpleHTTPRequestHandler):
    def __init__(self,*args,**kwargs): super().__init__(*args,directory=str(ROOT),**kwargs)
    def end_headers(self):
        self.send_header("X-Content-Type-Options","nosniff")
        self.send_header("Referrer-Policy","no-referrer")
        super().end_headers()
    def do_GET(self):
        if self.headers.get("Host")!=f"127.0.0.1:{self.server.server_port}":
            self.send_error(403);return
        path=urlsplit(self.path).path
        if path=="/__ai103/profiles":
            if self.headers.get("Origin") not in (None,f"http://127.0.0.1:{self.server.server_port}"):
                self.send_error(403);return
            b=json.dumps(summary(),ensure_ascii=False).encode("utf-8")
            self.send_response(200);self.send_header("Content-Type","application/json; charset=utf-8");self.send_header("Cache-Control","no-store");self.send_header("Content-Length",str(len(b)));self.end_headers();self.wfile.write(b);return
        if path == "/favicon.ico":
            self.send_response(204); self.end_headers(); return
        if not self.public_path(path):
            self.send_error(404);return
        super().do_GET()
    def public_path(self,path):
        fixed={"/","/index.html","/arquitecturas.html","/README.md","/PLAN-DOCENTE.md","/VALIDACION.md",
               "/Initialize-AI103Environment.ps1","/Test-AI103Environment.ps1","/Test-AI103Project.ps1","/Start-AI103.cmd",
               "/assets/course.css","/assets/course.js","/data/labs.json","/config/PERFILES.md","/config/requirements.txt",
               "/scripts/AI103.Common.ps1","/scripts/Serve-AI103.py","/scripts/Validate-AI103.py"}
        if path not in fixed and not re.fullmatch(r"/(?:demos/demo-(?:0[0-9]|1[0-8])\.html|arquitecturas/(?:demo-(?:0[0-9]|1[0-8])|clase-0[1-4])\.svg)",path):
            return False
        try:
            target=(ROOT / ("index.html" if path=="/" else path.lstrip("/"))).resolve(strict=True)
            target.relative_to(ROOT)
            return target.is_file()
        except (OSError,ValueError): return False
    def do_HEAD(self):
        if self.headers.get("Host")!=f"127.0.0.1:{self.server.server_port}" or not self.public_path(urlsplit(self.path).path):
            self.send_error(404);return
        super().do_HEAD()
    def list_directory(self,path):
        self.send_error(403,"Directory listing disabled")
        return None

if __name__=="__main__":
    ap=argparse.ArgumentParser();ap.add_argument("--port",type=int,default=8513);ap.add_argument("--no-browser",action="store_true");args=ap.parse_args()
    with ThreadingHTTPServer(("127.0.0.1",args.port),Handler) as server:
        url=f"http://127.0.0.1:{args.port}/index.html"
        print("AI-103 · "+url,flush=True)
        if not args.no_browser:webbrowser.open(url)
        try: server.serve_forever()
        except KeyboardInterrupt: pass
