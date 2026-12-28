#!/usr/bin/env python3
"""Panel local de arranque de ECHOES OF DAWN."""
import json
import errno
from http.client import HTTPConnection
import subprocess
import sys
import re
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from tempfile import NamedTemporaryFile

ROOT = Path(__file__).resolve().parent
CONFIG = ROOT / ".lemon" / "dev_options.json"
STARTUP = {"skip_intro": False, "skip_menu": False}
ENVIRONMENT = {**STARTUP, "pause_time": False, "time": "06:00", "pause_weather": False, "weather": "0"}
LEGACY = {**ENVIRONMENT, "max_souls": False, "max_life": False, "max_potions": False}
PREVIOUS = {**LEGACY, "all_creatures": False}
DEFAULT = {**PREVIOUS, "infinite_roll": False}
HOST = "127.0.0.1"
PORT = 47838
ADDRESS = f"{HOST}:{PORT}"


def validate(data):
    if not isinstance(data, dict):
        raise ValueError
    if data.keys() in (STARTUP.keys(), ENVIRONMENT.keys(), LEGACY.keys(), PREVIOUS.keys()):
        data = {**DEFAULT, **data}
    if data.keys() != DEFAULT.keys() or any(
        type(data[k]) is not type(v) for k, v in DEFAULT.items()
    ):
        raise ValueError
    if not re.fullmatch(r"(?:[01][0-9]|2[0-3]):[0-5][0-9]", data["time"]) or not re.fullmatch("[0-7]", data["weather"]):
        raise ValueError
    return data


class Panel(BaseHTTPRequestHandler):
    def log_message(self, fmt, *args):
        # pythonw se ejecuta sin consola en Windows.
        if sys.stderr is not None:
            super().log_message(fmt, *args)

    def panel_origin(self):
        origin = self.headers.get("Origin", "")
        return origin in ("null", "file://", "tauri://localhost", "asset://localhost",
                          "http://tauri.localhost", "https://tauri.localhost",
                          "http://asset.localhost", "https://asset.localhost") or re.fullmatch(
            r"https?://(?:127\.0\.0\.1|localhost)(?::[0-9]+)?", origin)

    def end_headers(self):
        if self.path == "/options" and self.panel_origin():
            self.send_header("Access-Control-Allow-Origin", self.headers["Origin"])
            self.send_header("Vary", "Origin")
        super().end_headers()

    def do_OPTIONS(self):
        if self.path != "/options" or self.headers.get("Host") != ADDRESS or not self.panel_origin():
            return self.send_error(403)
        self.send_response(204)
        self.send_header("Access-Control-Allow-Methods", "GET, POST")
        self.send_header("Access-Control-Allow-Headers", "Content-Type, X-Echoes-Of-Dawn-Panel")
        if self.headers.get("Access-Control-Request-Private-Network") == "true":
            self.send_header("Access-Control-Allow-Private-Network", "true")
        self.end_headers()

    def reply(self, body, kind="application/json"):
        self.send_response(200)
        self.send_header("Content-Type", kind + "; charset=utf-8")
        self.send_header("Cache-Control", "no-store")
        if sys.platform == "win32" and self.path == "/dev_options.html":
            self.send_header("Content-Security-Policy", "frame-ancestors 'self' http://tauri.localhost https://tauri.localhost http://asset.localhost https://asset.localhost")
        elif self.path != "/bridge":
            self.send_header("X-Frame-Options", "DENY")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def do_GET(self):
        if self.headers.get("Host") != ADDRESS:
            return self.send_error(403)
        if self.path in ("/", "/dev_options.html"):
            return self.reply((ROOT / "dev_options.html").read_bytes(), "text/html")
        if self.path == "/bridge":
            return self.reply(b"""<!doctype html><script>
            window.onmessage = async event => {
              if (event.source !== parent || !event.ports[0]) return
              const {key, body} = event.data
              const port = event.ports[0]
              try {
                const result = await fetch('/options', body ? {
                  method:'POST', headers:{'Content-Type':'application/json','X-Echoes-Of-Dawn-Panel':key}, body
                } : {})
                port.postMessage(result.ok ? await result.json() : null)
              } catch { port.postMessage(null) }
            }
            </script>""", "text/html")
        if self.path != "/options":
            return self.send_error(404)
        try:
            data = validate(json.loads(CONFIG.read_bytes())) if CONFIG.exists() else DEFAULT
            self.reply(json.dumps(data).encode())
        except (ValueError, OSError):
            self.send_error(500)

    def do_POST(self):
        if (self.path != "/options" or self.headers.get("Host") != ADDRESS
                or not self.panel_origin()
                or self.headers.get("X-Echoes-Of-Dawn-Panel") != "c63287df7d4a2dcc6382a8a45178c882"
                or self.headers.get("Content-Type") != "application/json"):
            return self.send_error(403)
        try:
            length = int(self.headers.get("Content-Length", "0"))
            if not 0 < length <= 256:
                return self.send_error(400)
            body = json.loads(self.rfile.read(length))
            if isinstance(body, dict) and body.keys() in (STARTUP.keys(), ENVIRONMENT.keys(), LEGACY.keys(), PREVIOUS.keys()) and CONFIG.exists():
                body = {**validate(json.loads(CONFIG.read_bytes())), **body}
            data = validate(body)
            CONFIG.parent.mkdir(exist_ok=True)
            with NamedTemporaryFile(dir=CONFIG.parent, delete=False) as temp:
                temp.write(json.dumps(data).encode())
            Path(temp.name).replace(CONFIG)
            self.reply(json.dumps(data).encode())
        except ValueError:
            self.send_error(400)
        except OSError:
            self.send_error(500)


if __name__ == "__main__":
    if "--auto" in sys.argv:
        subprocess.Popen([sys.executable, str(Path(__file__).resolve()), "--background"],
                         stdin=subprocess.DEVNULL, stdout=subprocess.DEVNULL,
                         stderr=subprocess.DEVNULL, start_new_session=True)
        sys.exit()
    # En Windows SO_REUSEADDR permite que dos paneles escuchen en el mismo puerto.
    if sys.platform == "win32":
        ThreadingHTTPServer.allow_reuse_address = False
    # Las versiones anteriores pueden seguir abiertas durante la recarga del editor.
    for port in range(PORT, PORT + 4):
        ADDRESS = f"{HOST}:{port}"
        try:
            server = ThreadingHTTPServer((HOST, port), Panel)
            break
        except OSError as error:
            if error.errno != errno.EADDRINUSE and getattr(error, "winerror", None) != 10048:
                raise
        client = HTTPConnection(HOST, port, timeout=2)
        try:
            origin = "http://asset.localhost"
            client.request("GET", "/options", headers={"Origin": origin})
            response = client.getresponse()
            if sys.platform == "win32" and response.getheader("Access-Control-Allow-Origin") != origin:
                continue
            if response.status == 200 and "infinite_roll" in json.loads(response.read(1024)):
                sys.exit(0)
        except (OSError, ValueError):
            continue
        finally:
            client.close()
    else:
        sys.exit("No hay un puerto disponible para el panel.")
    with server:
        print(f"ECHOES OF DAWN · Abre http://{ADDRESS} en Web. Ctrl+C para cerrar.")
        try:
            server.serve_forever()
        except KeyboardInterrupt:
            pass
