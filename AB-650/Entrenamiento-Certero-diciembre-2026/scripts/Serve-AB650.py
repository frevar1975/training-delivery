#!/usr/bin/env python3
"""AB-650 local, read-only course viewer. Reads the existing private SC-500 profile file; never writes or executes commands."""
import argparse
import http.server
import json
import os
import re
from pathlib import Path
from urllib.parse import urlsplit
import webbrowser

ROOT = Path(__file__).resolve().parent.parent

# Reuse the existing Windows-user configuration, outside both Git repositories.
PROFILE_FILE = Path(os.environ.get("LOCALAPPDATA") or Path.home() / ".config") / "SC500-Peru" / "profiles.json"
GUID = re.compile(r"^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$", re.I)
DOMAIN = re.compile(r"^[a-z0-9][a-z0-9-]{0,62}\.onmicrosoft\.com$", re.I)
ALIAS = re.compile(r"^[a-z0-9][a-z0-9._-]{0,63}$", re.I)

def valid_guid(value):
    return isinstance(value, str) and bool(GUID.fullmatch(value)) and value != "00000000-0000-0000-0000-000000000000"

def masked(value):
    return value[:4] + "****-****-****-****-********" + value[-4:]

def profiles_summary(profile_file=None):
    """Return minimal, validated metadata to the loopback UI, never raw GUIDs or secrets."""
    try:
        data = json.loads((profile_file or PROFILE_FILE).read_text(encoding="utf-8-sig"))
        if data.get("schemaVersion") != 1:
            raise ValueError("schema")
        tenants = data["tenants"]
        profiles = {}
        used_ids, used_domains = set(), set()
        for key in ("antiguo", "copilot"):
            profile = tenants[key]
            tid, domain, admin = profile["tenantId"], profile["domain"], profile["admin"]
            if not valid_guid(tid) or not isinstance(domain, str) or not DOMAIN.fullmatch(domain):
                raise ValueError("invalid directory")
            domain = domain.lower()
            alias, sep, suffix = admin.strip().partition("@")
            if not sep or suffix.lower() != domain or not ALIAS.fullmatch(alias):
                raise ValueError("admin does not match domain")
            if tid.lower() in used_ids or domain in used_domains:
                raise ValueError("duplicate directories")
            used_ids.add(tid.lower())
            used_domains.add(domain)
            profiles[key] = {"domain": domain, "adminAlias": alias, "maskedId": masked(tid)}
        azure = data.get("azure") or {}
        az_id, sub_id = azure.get("tenantId"), azure.get("subscriptionId")
        az_domain = str(azure.get("domain") or "").lower()
        az_test = str(azure.get("testUser") or "").lower()
        conflict = (valid_guid(az_id) and az_id.lower() in used_ids) or az_domain in used_domains or any(az_test.endswith("@" + d) for d in used_domains)
        a = {"configured": False, "reason": "conflict" if conflict else "missing"}
        if not conflict and valid_guid(az_id) and valid_guid(sub_id):
            a = {"configured": True, "domain": az_domain if DOMAIN.fullmatch(az_domain) else "",
                 "maskedId": masked(az_id), "maskedSubscriptionId": masked(sub_id)}
        return {"available": True, "tenants": profiles, "azure": a}
    except FileNotFoundError:
        return {"available": False, "reason": "missing"}
    except PermissionError:
        return {"available": False, "reason": "unreadable"}
    except (ValueError, TypeError, KeyError, AttributeError, OSError):
        return {"available": False, "reason": "invalid"}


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
        if path == "/__ab650/profiles":
            if not self._same_origin():
                return self._json(403,{"ok":False,"error":"Origen no autorizado"})
            return self._json(200, profiles_summary())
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
    except OSError as exc:
        print("[ERROR] No se pudo abrir el puerto:", args.port, "-", exc, flush=True)
        print("Cierra la consola anterior con Ctrl+C y vuelve a ejecutar Start-AB650.cmd. No se cambia el puerto automaticamente.", flush=True)
        raise SystemExit(1)
    url = server.origin + "/index.html"
    print("\nAB-650 | Visor local:",url,flush=True)
    print("Copia bloques con el boton y pegalo en PowerShell. No se ejecuta desde el navegador.",flush=True)
    print("Archivo privado compartido:", PROFILE_FILE, "| Estado:", "OK" if profiles_summary().get("available") else "Pendiente", flush=True)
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
