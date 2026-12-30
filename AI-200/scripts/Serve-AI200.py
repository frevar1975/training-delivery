"""Serve the AI-200 portal strictly on loopback; private SC-500 profiles are read only."""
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
        if path=="/__ai200/profiles":
            if self.headers.get("Origin") not in (None,f"http://127.0.0.1:{self.server.server_port}"):
                self.send_error(403);return
            b=json.dumps(summary(),ensure_ascii=False).encode("utf-8")
            self.send_response(200);self.send_header("Content-Type","application/json; charset=utf-8");self.send_header("Cache-Control","no-store");self.send_header("Content-Length",str(len(b)));self.end_headers();self.wfile.write(b);return
        super().do_GET()
    def list_directory(self,path):
        self.send_error(403,"Directory listing disabled")
        return None

if __name__=="__main__":
    ap=argparse.ArgumentParser();ap.add_argument("--port",type=int,default=8520);ap.add_argument("--no-browser",action="store_true");args=ap.parse_args()
    with ThreadingHTTPServer(("127.0.0.1",args.port),Handler) as server:
        url=f"http://127.0.0.1:{args.port}/index.html"
        print("AI-200 · "+url,flush=True)
        if not args.no_browser:webbrowser.open(url)
        try: server.serve_forever()
        except KeyboardInterrupt: pass
