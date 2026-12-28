"""Serve the course on loopback; expose only masked local profile summaries."""
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
import json
import os
import re
import webbrowser
from urllib.parse import urlsplit

ROOT = Path(__file__).resolve().parent.parent
PRIVATE_DIR = Path(os.environ.get("LOCALAPPDATA") or Path.home() / ".config") / "SC500-Peru"
PROFILE_FILE = PRIVATE_DIR / "profiles.json"
HOST = "127.0.0.1:8500"
SERVER_VERSION = 3
GUID = re.compile(r"^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$", re.I)

def masked(value):
    if isinstance(value, str) and GUID.fullmatch(value) and value != "00000000-0000-0000-0000-000000000000":
        return value[:4] + "****-****-****-****-********" + value[-4:]
    return "Sin configurar"

def summary():
    try:
        data = json.loads(PROFILE_FILE.read_text(encoding="utf-8-sig"))
        if data.get("schemaVersion") != 1:
            raise ValueError("schema")
        tenants = data["tenants"]
        result = {}
        for key, label in (("copilot", "TENANT COPILOT MCT"), ("antiguo", "TENANT ANTIGUO (AB-650)")):
            p = tenants[key]
            tenant = masked(p.get("tenantId"))
            if tenant == "Sin configurar" or not p.get("admin"):
                raise ValueError("incomplete profile")
            result[key] = {
                "label": label, "maskedId": tenant, "domain": p.get("domain", ""),
                "admin": p.get("admin", ""), "testUser": p.get("testUser", ""),
                "comparisonUser": p.get("comparisonUser", ""),
            }
        if tenants["copilot"]["tenantId"].lower() == tenants["antiguo"]["tenantId"].lower():
            raise ValueError("duplicate tenant")
        azure = data.get("azure")
        a = {"configured": False, "label": "TENANT AZURE", "reason": "missing"}
        if azure and masked(azure.get("tenantId")) != "Sin configurar" and masked(azure.get("subscriptionId")) != "Sin configurar":
            same_as = next((k for k in result if tenants[k]["tenantId"].lower() == azure["tenantId"].lower()), None)
            domain = (azure.get("domain") or "").lower()
            test_user = (azure.get("testUser") or "").lower()
            identity_domains = [(p.get("domain") or "").lower() for p in tenants.values() if isinstance(p, dict)]
            conflict = same_as or any(d and (domain == d or test_user.endswith("@" + d)) for d in identity_domains)
            if conflict:
                a = {"configured": False, "label": "TENANT AZURE", "reason": "conflict"}
            else:
                a = {"configured": True, "label": "TENANT AZURE", "maskedId": masked(azure["tenantId"]),
                     "maskedSubscriptionId": masked(azure["subscriptionId"]),
                     "admin": azure.get("admin", ""), "testUser": azure.get("testUser", ""),
                     "domain": azure.get("domain", ""), "location": azure.get("location", "eastus2"),
                     "sameAs": None}
        return {"available": True, "tenants": result, "azure": a}
    except FileNotFoundError:
        return {"available": False, "reason": "missing"}
    except PermissionError:
        return {"available": False, "reason": "unreadable"}
    except (ValueError, TypeError, KeyError, AttributeError, OSError):
        return {"available": False, "reason": "invalid"}

class Handler(SimpleHTTPRequestHandler):
    def __init__(self, *args, **kwargs):
        super().__init__(*args, directory=str(ROOT), **kwargs)

    def do_GET(self):
        if self.headers.get("Host") != HOST:
            self.send_error(403, "Loopback only")
            return
        if urlsplit(self.path).path in ("/__sc500/profiles", "/__sc500/status"):
            origin = self.headers.get("Origin")
            if origin and origin != "http://" + HOST:
                self.send_error(403, "Same origin only")
                return
            data = summary()
            if urlsplit(self.path).path == "/__sc500/status":
                data = {"service": "SC500", "serverVersion": SERVER_VERSION,
                        "profileFileExists": PROFILE_FILE.is_file(),
                        "profileStatus": "ok" if data.get("available") else data.get("reason", "unknown")}
            payload = json.dumps(data, ensure_ascii=False).encode("utf-8")
            self.send_response(200)
            self.send_header("Content-Type", "application/json; charset=utf-8")
            self.send_header("Cache-Control", "no-store")
            self.send_header("Content-Length", str(len(payload)))
            self.send_header("X-Content-Type-Options", "nosniff")
            self.end_headers()
            self.wfile.write(payload)
            return
        super().do_GET()

if __name__ == "__main__":
    try:
        with ThreadingHTTPServer(("127.0.0.1", 8500), Handler) as server:
            url = f"http://127.0.0.1:{server.server_port}/index.html"
            state = summary()
            print(f"SC-500 (servidor v{SERVER_VERSION}): {url}\nArchivo privado: {PROFILE_FILE}\nPerfiles: {'OK' if state.get('available') else state.get('reason', 'unknown')}\nCtrl+C para cerrar.", flush=True)
            webbrowser.open(url)
            try:
                server.serve_forever()
            except KeyboardInterrupt:
                pass
    except OSError as exc:
        if getattr(exc, "winerror", None) == 10048 or getattr(exc, "errno", None) in (48, 98, 10048):
            print("[ERROR] Puerto 8500 ocupado. Puede estar activo el servidor anterior. "
                  "Ejecuta Restart-SC500Server.ps1 desde PowerShell, o cierra con Ctrl+C la consola anterior. "
                  "No cambies de puerto para conservar el progreso del navegador.", flush=True)
        else:
            print(f"[ERROR] No se pudo iniciar el servidor local: {exc}", flush=True)
        raise SystemExit(1)
