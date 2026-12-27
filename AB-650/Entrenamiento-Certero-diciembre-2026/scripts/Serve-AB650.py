#!/usr/bin/env python3
"""AB-650 local course viewer. The clipboard bridge accepts text only, never code execution."""
import argparse
import ctypes
from ctypes import wintypes
import hmac
import http.server
import json
import os
from pathlib import Path
import secrets
import sys
import threading
import time
from urllib.parse import urlsplit
import webbrowser

ROOT = Path(__file__).resolve().parent.parent
MAX_REQUEST = 2 * 1024 * 1024
CLIP_LOCK = threading.Lock()

def set_windows_clipboard(text):
    """Write CF_UNICODETEXT to this Windows desktop session, with native success checking."""
    if sys.platform != "win32":
        raise RuntimeError("El portapapeles nativo requiere Windows.")
    user32 = ctypes.WinDLL("user32", use_last_error=True)
    kernel32 = ctypes.WinDLL("kernel32", use_last_error=True)
    h = wintypes.HANDLE
    user32.CreateWindowExW.argtypes = [wintypes.DWORD,wintypes.LPCWSTR,wintypes.LPCWSTR,wintypes.DWORD,
        ctypes.c_int,ctypes.c_int,ctypes.c_int,ctypes.c_int,wintypes.HWND,h,h,ctypes.c_void_p]
    user32.CreateWindowExW.restype = wintypes.HWND
    user32.DestroyWindow.argtypes = [wintypes.HWND]
    user32.DestroyWindow.restype = wintypes.BOOL
    user32.OpenClipboard.argtypes = [wintypes.HWND]
    user32.OpenClipboard.restype = wintypes.BOOL
    user32.EmptyClipboard.argtypes = []
    user32.EmptyClipboard.restype = wintypes.BOOL
    user32.SetClipboardData.argtypes = [wintypes.UINT,h]
    user32.SetClipboardData.restype = h
    user32.CloseClipboard.argtypes = []
    user32.CloseClipboard.restype = wintypes.BOOL
    kernel32.GlobalAlloc.argtypes = [wintypes.UINT,ctypes.c_size_t]
    kernel32.GlobalAlloc.restype = h
    kernel32.GlobalLock.argtypes = [h]
    kernel32.GlobalLock.restype = ctypes.c_void_p
    kernel32.GlobalUnlock.argtypes = [h]
    kernel32.GlobalUnlock.restype = wintypes.BOOL
    kernel32.GlobalFree.argtypes = [h]
    kernel32.GlobalFree.restype = h
    # CF_UNICODETEXT uses CRLF and a terminating UTF-16 NUL.
    data = (text.replace("\r\n","\n").replace("\r","\n").replace("\n","\r\n")+"\0").encode("utf-16-le")
    with CLIP_LOCK:
        hwnd = user32.CreateWindowExW(0,"STATIC","AB650 Clipboard",0,0,0,0,0,None,None,None,None)
        if not hwnd:
            raise ctypes.WinError(ctypes.get_last_error())
        memory = None
        opened = False
        try:
            memory = kernel32.GlobalAlloc(0x0002,len(data)) # GMEM_MOVEABLE
            if not memory:
                raise ctypes.WinError(ctypes.get_last_error())
            ptr = kernel32.GlobalLock(memory)
            if not ptr:
                raise ctypes.WinError(ctypes.get_last_error())
            try:
                ctypes.memmove(ptr,data,len(data))
            finally:
                kernel32.GlobalUnlock(memory)
            for _ in range(20):
                if user32.OpenClipboard(hwnd):
                    opened = True
                    break
                time.sleep(0.05)
            if not opened:
                raise RuntimeError("El portapapeles esta ocupado por otra aplicacion. Reintenta.")
            if not user32.EmptyClipboard():
                raise ctypes.WinError(ctypes.get_last_error())
            if not user32.SetClipboardData(13,memory): # CF_UNICODETEXT
                raise ctypes.WinError(ctypes.get_last_error())
            memory = None  # Windows now owns the movable memory.
        finally:
            if opened:
                user32.CloseClipboard()
            if memory:
                kernel32.GlobalFree(memory)
            user32.DestroyWindow(hwnd)

class CourseServer(http.server.ThreadingHTTPServer):
    daemon_threads = True
    def __init__(self, address, root=ROOT, setter=set_windows_clipboard, native=None):
        self.root = Path(root).resolve()
        self.setter = setter
        self.native = sys.platform == "win32" if native is None else native
        self.token = secrets.token_urlsafe(32)
        super().__init__(address, CourseHandler)
        self.origin = f"http://127.0.0.1:{self.server_port}"
        self.host = f"127.0.0.1:{self.server_port}"

class CourseHandler(http.server.SimpleHTTPRequestHandler):
    def __init__(self, *args, **kwargs):
        server = args[2]
        super().__init__(*args, directory=str(server.root), **kwargs)
    def log_message(self, fmt, *args):
        # No clipboard text or token is included in access logs.
        if self.path.startswith("/__ab650/"):
            return
        super().log_message(fmt, *args)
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
    def _same_origin(self, require_origin=False):
        origin = self.headers.get("Origin")
        fetch_site = self.headers.get("Sec-Fetch-Site")
        return (self._host_ok() and
                (origin == self.server.origin if require_origin else origin in (None,self.server.origin)) and
                fetch_site in (None,"same-origin","none"))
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
            return self._json(200,{"bridge":"AB650-v1","native":self.server.native,"token":self.server.token,"root":str(self.server.root)})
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
        if urlsplit(self.path).path != "/__ab650/clipboard":
            return self._json(404,{"ok":False})
        if not self._same_origin(require_origin=True):
            return self._json(403,{"ok":False,"error":"Origen no autorizado"})
        if not hmac.compare_digest(self.headers.get("X-AB650-Token",""),self.server.token):
            return self._json(403,{"ok":False,"error":"Token no autorizado"})
        if self.headers.get("Content-Type","").split(";")[0].strip().lower() != "application/json":
            return self._json(415,{"ok":False})
        try:
            length = int(self.headers.get("Content-Length",""))
        except ValueError:
            return self._json(411,{"ok":False})
        if length <= 0 or length > MAX_REQUEST:
            return self._json(413,{"ok":False})
        try:
            payload = json.loads(self.rfile.read(length))
            text = payload.get("text")
            if not isinstance(text,str) or not text.strip() or "\0" in text:
                raise ValueError()
        except (ValueError,AttributeError,UnicodeError):
            return self._json(400,{"ok":False,"error":"Texto invalido"})
        if not self.server.native:
            return self._json(503,{"ok":False,"error":"Portapapeles nativo disponible solo en Windows"})
        try:
            self.server.setter(text)
        except Exception as error:
            print("[AVISO] No se pudo escribir el portapapeles de Windows:", type(error).__name__, flush=True)
            return self._json(503,{"ok":False,"error":"Windows no confirmo la escritura. Reintenta o descarga el bloque."})
        return self._json(200,{"ok":True,"mode":"windows"})

def main():
    parser = argparse.ArgumentParser(description="Visor AB-650 local, sin acceso desde la red.")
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
    print("\nAB-650 | Visor local:",url,flush=True)
    print("Portapapeles nativo de Windows:", "ACTIVO" if server.native else "NO DISPONIBLE",flush=True)
    print("Deja esta ventana abierta. Ctrl+C para detener el visor. No se ejecutan scripts desde el navegador.",flush=True)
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
