"""Serve only this course on loopback; no cloud commands."""
from functools import partial
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
import webbrowser
root = Path(__file__).resolve().parent.parent
Handler = partial(SimpleHTTPRequestHandler, directory=str(root))
with ThreadingHTTPServer(("127.0.0.1", 8500), Handler) as server:
    url = f"http://127.0.0.1:{server.server_port}/index.html"
    print(f"SC-500: {url}\nCtrl+C para cerrar.", flush=True)
    webbrowser.open(url)
    try:
        server.serve_forever()
    except KeyboardInterrupt:
        pass
