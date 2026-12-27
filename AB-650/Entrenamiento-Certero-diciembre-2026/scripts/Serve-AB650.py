#!/usr/bin/env python3
"""AB-650 local, read-only course viewer. Manual selection; no clipboard or execution endpoints."""
import argparse
import http.server
import json
from pathlib import Path
from urllib.parse import urlsplit
import webbrowser

ROOT = Path(__file__).resolve().parent.parent

class CourseServer(http.server.ThreadingHTTPServer):
    daemon_threads = True
    def __init__(self, address, root=ROOT):
        self.root = Path(root).resolve()
        super().__init__(address, CourseHandler)
        self.origin = f"http://127.0.0.1:{self.server_port}"
        self.host = f"127.0.0.1:{self.server_port}"

class CourseHandler(http.server.SimpleHTTPRequestHandler):
    def __init__(self, *args, **kwargs):
        server = args[2]
        super().__init__(*args, directory=str(server.root), **kwargs)
    def end_headers(self):
        self.send_header("Cache-Control", "no-store")
        self.send_header("X-Content-Type-Options", "nosniff")
        self.send_header("Referrer-Policy", "no-referrer")
        super().end_headers()
    def _json(self, code, obj):
        raw = json.dumps(obj, ensure_ascii=True).encode("utf-8")
        self.send_response(code)
        self.send_header("Content-Type","application/json; charset=utf-8")
        self.send_header("Content-Length", str(len(raw)))
        self.end_headers()
        if self.command != "HEAD":
            self.wfile.write(raw)
    def _host_ok(self):
        return self.headers.get("Host") == self.server.host
    def _same_origin(self):
        return (self._host_ok() and self.headers.get("Origin") in (None,self.server.origin)
                and self.headers.get("Sec-Fetch-Site") in (None,"same-origin","none"))
    def list_directory(self, path):
        self.send_error(403, "Directory listing disabled")
        return None
    def _static_ok(self):
        try:
            path = Path(self.translate_path(self.path)).resolve()
            rel = path.relative_to(self.server.root)
            return not any(part.startswith(".") for part in rel.parts)
        except (ValueError,OSError):
            return False
    def do_GET(self):
        path = urlsplit(self.path).path
        if not self._host_ok():
            return self._json(403,{"ok":False,"error":"Host no autorizado"})
        if path == "/__ab650/info":
            if not self._same_origin():
                return self._json(403,{"ok":False,"error":"Origen no autorizado"})
            return self._json(200,{"bridge":"AB650-manual-v1","root":str(self.server.root)})
        if path.startswith("/__ab650/"):
            return self._json(404,{"ok":False})
        if not self._static_ok():
            return self.send_error(403)
        return super().do_GET()
    def do_HEAD(self):
        if not self._host_ok() or not self._static_ok() or self.path.startswith("/__ab650/"):
            return self.send_error(403)
        return super().do_HEAD()
    def do_POST(self):
        return self._json(405,{"ok":False,"error":"Visor de solo lectura"})

def main():
    parser = argparse.ArgumentParser(description="Visor AB-650 local, solo lectura.")
    parser.add_argument("--port",type=int,default=8765)
    parser.add_argument("--no-browser",action="store_true")
    args = parser.parse_args()
    try:
        server = CourseServer(("127.0.0.1",args.port))
    except OSError:
        if args.port == 0:
            raise
        server = CourseServer(("127.0.0.1",0))
    url = server.origin + "/index.html"
    print("\nAB-650 | Modo manual:",url,flush=True)
    print("Selecciona el codigo con el mouse o usa Ver bloque completo. Ctrl+C y Ctrl+V manuales.",flush=True)
    print("Deja esta ventana abierta. Ctrl+C para detener el visor.",flush=True)
    if not args.no_browser:
        try:
            webbrowser.open(url)
        except Exception:
            print("Abre la URL anterior en Chrome o Edge.",flush=True)
    try:
        server.serve_forever()
    except KeyboardInterrupt:
        print("\nVisor detenido.",flush=True)
    finally:
        server.server_close()

if __name__ == "__main__":
    main()
