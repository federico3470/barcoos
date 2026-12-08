"""Servidor web local de Barco Store.

La interfaz es una página estática servida desde este mismo proceso. Solo
escucha en 127.0.0.1 y exige un token aleatorio en las peticiones que modifican
el sistema, de modo que otras páginas abiertas en el navegador no puedan
instalar o desinstalar aplicaciones a tus espaldas.
"""

from __future__ import annotations

import hmac
import json
import mimetypes
import secrets
from http import HTTPStatus
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from urllib.parse import unquote, urlparse

from . import backend

WEB_DIR = Path(__file__).resolve().parent / "web"
TOKEN = secrets.token_urlsafe(32)
MAX_BODY = 16 * 1024
_ALLOWED_STATIC = {".css", ".js", ".svg", ".png", ".woff2", ".ico"}


def _security_headers() -> dict:
    return {
        "X-Content-Type-Options": "nosniff",
        "X-Frame-Options": "DENY",
        "Referrer-Policy": "no-referrer",
        "Permissions-Policy": "geolocation=(), camera=(), microphone=(), payment=(), usb=()",
        "Content-Security-Policy": (
            "default-src 'self'; "
            "img-src 'self' https://dl.flathub.org data:; "
            "style-src 'self' 'unsafe-inline'; "
            "script-src 'self'; "
            "connect-src 'self'; "
            "base-uri 'none'; "
            "form-action 'none'; "
            "frame-ancestors 'none'"
        ),
    }


class StoreHandler(BaseHTTPRequestHandler):
    server_version = "BarcoStore/1.0"
    protocol_version = "HTTP/1.1"

    # --- utilidades de respuesta -----------------------------------------
    def log_message(self, fmt: str, *args) -> None:  # silencio en la consola
        pass

    def _send(
        self,
        status: int,
        body: bytes,
        content_type: str,
        extra_headers: dict | None = None,
    ) -> None:
        self.send_response(status)
        self.send_header("Content-Type", content_type)
        self.send_header("Content-Length", str(len(body)))
        for key, value in _security_headers().items():
            self.send_header(key, value)
        for key, value in (extra_headers or {}).items():
            self.send_header(key, value)
        self.end_headers()
        if self.command != "HEAD":
            self.wfile.write(body)

    def _json(self, payload: dict, status: int = HTTPStatus.OK) -> None:
        body = json.dumps(payload, ensure_ascii=False).encode("utf-8")
        self._send(
            status,
            body,
            "application/json; charset=utf-8",
            {"Cache-Control": "no-store"},
        )

    def _error(self, status: int, message: str) -> None:
        self._json({"error": message}, status)

    def _token_ok(self) -> bool:
        supplied = self.headers.get("X-Barco-Token", "")
        return bool(supplied) and hmac.compare_digest(supplied, TOKEN)

    def _origin_ok(self) -> bool:
        origin = self.headers.get("Origin")
        if not origin:
            return True
        port = self.server.server_address[1]
        allowed = {
            "http://127.0.0.1:%d" % port,
            "http://localhost:%d" % port,
        }
        return origin in allowed

    def _read_json(self) -> dict:
        try:
            length = int(self.headers.get("Content-Length", "0"))
        except ValueError:
            raise ValueError("Longitud de petición no válida.")
        if length <= 0 or length > MAX_BODY:
            raise ValueError("Petición vacía o demasiado grande.")
        if "application/json" not in self.headers.get("Content-Type", ""):
            raise ValueError("Se esperaba contenido JSON.")
        raw = self.rfile.read(length)
        try:
            data = json.loads(raw.decode("utf-8"))
        except (UnicodeDecodeError, json.JSONDecodeError):
            raise ValueError("JSON no válido.")
        if not isinstance(data, dict):
            raise ValueError("La petición debe ser un objeto JSON.")
        return data

    def _serve_file(self, path: Path) -> None:
        try:
            data = path.read_bytes()
        except OSError:
            self._error(HTTPStatus.NOT_FOUND, "Archivo no encontrado.")
            return
        ctype = mimetypes.guess_type(str(path))[0] or "application/octet-stream"
        if ctype.startswith("text/") or ctype in ("application/javascript", "image/svg+xml"):
            ctype += "; charset=utf-8"
        self._send(
            HTTPStatus.OK,
            data,
            ctype,
            {"Cache-Control": "public, max-age=3600"},
        )

    # --- GET ---------------------------------------------------------------
    def do_GET(self) -> None:
        parsed = urlparse(self.path)
        path = parsed.path

        if path in ("/", "/index.html"):
            try:
                html = (WEB_DIR / "index.html").read_text(encoding="utf-8")
            except OSError:
                self._error(HTTPStatus.INTERNAL_SERVER_ERROR, "Falta la interfaz web.")
                return
            body = html.replace("__BARCO_TOKEN__", TOKEN).encode("utf-8")
            self._send(
                HTTPStatus.OK,
                body,
                "text/html; charset=utf-8",
                {"Cache-Control": "no-store"},
            )
            return

        if path == "/api/state":
            try:
                self._json(backend.store_state())
            except backend.StoreError as exc:
                self._error(HTTPStatus.SERVICE_UNAVAILABLE, str(exc))
            except Exception as exc:  # pragma: no cover
                self._error(
                    HTTPStatus.INTERNAL_SERVER_ERROR,
                    "No se pudo leer el estado de Flatpak: %s" % exc,
                )
            return

        if path.startswith("/api/jobs/"):
            if not self._token_ok():
                self._error(HTTPStatus.FORBIDDEN, "Petición no autorizada.")
                return
            job_id = path[len("/api/jobs/") :]
            job = backend.JOBS.get(job_id)
            if not job:
                self._error(HTTPStatus.NOT_FOUND, "Trabajo no encontrado.")
                return
            self._json({"job": job.snapshot()})
            return

        if path.startswith("/static/"):
            name = unquote(path[len("/static/") :])
            if (
                not name
                or "/" in name
                or "\\" in name
                or name.startswith(".")
                or Path(name).suffix.lower() not in _ALLOWED_STATIC
            ):
                self._error(HTTPStatus.NOT_FOUND, "Recurso no encontrado.")
                return
            candidate = (WEB_DIR / name).resolve()
            if candidate.parent != WEB_DIR.resolve() or not candidate.is_file():
                self._error(HTTPStatus.NOT_FOUND, "Recurso no encontrado.")
                return
            self._serve_file(candidate)
            return

        self._error(HTTPStatus.NOT_FOUND, "Página no encontrada.")

    # --- POST --------------------------------------------------------------
    def do_POST(self) -> None:
        if not self._token_ok() or not self._origin_ok():
            self._error(HTTPStatus.FORBIDDEN, "Petición no autorizada.")
            return

        parsed = urlparse(self.path)
        path = parsed.path
        try:
            data = self._read_json()
        except ValueError as exc:
            self._error(HTTPStatus.BAD_REQUEST, str(exc))
            return

        app_id = data.get("app_id", "")
        if not isinstance(app_id, str):
            self._error(HTTPStatus.BAD_REQUEST, "Identificador no válido.")
            return

        try:
            if path == "/api/install":
                job = backend.JOBS.submit(
                    "install", app_id, lambda j: backend.install_app(app_id, j)
                )
                self._json({"job": job.snapshot()}, HTTPStatus.ACCEPTED)
                return

            if path == "/api/remove":
                if not app_id:
                    self._error(HTTPStatus.BAD_REQUEST, "Falta la aplicación.")
                    return
                job = backend.JOBS.submit(
                    "remove", app_id, lambda j: backend.remove_app(app_id, j)
                )
                self._json({"job": job.snapshot()}, HTTPStatus.ACCEPTED)
                return

            if path == "/api/update":
                job = backend.JOBS.submit("update", "", backend.update_all)
                self._json({"job": job.snapshot()}, HTTPStatus.ACCEPTED)
                return

            if path == "/api/launch":
                backend.launch_app(app_id)
                self._json({"ok": True})
                return
        except backend.StoreError as exc:
            self._error(HTTPStatus.BAD_REQUEST, str(exc))
            return
        except Exception as exc:  # pragma: no cover
            self._error(
                HTTPStatus.INTERNAL_SERVER_ERROR,
                "Fallo inesperado del servidor: %s" % exc,
            )
            return

        self._error(HTTPStatus.NOT_FOUND, "Acción no encontrada.")


def create_server(port: int = 0) -> tuple[ThreadingHTTPServer, int]:
    if not WEB_DIR.is_dir():
        raise RuntimeError("No se encuentra la carpeta web de Barco Store.")
    httpd = ThreadingHTTPServer(("127.0.0.1", int(port)), StoreHandler)
    httpd.daemon_threads = True
    return httpd, httpd.server_address[1]


def main(port: int = 0, open_browser: bool = True) -> int:
    import threading
    import webbrowser

    httpd, real_port = create_server(port)
    url = "http://127.0.0.1:%d/" % real_port
    print("Barco Store disponible en %s" % url)
    print("Pulsa Ctrl+C para cerrar la tienda.")
    if open_browser:
        threading.Timer(0.5, lambda: webbrowser.open(url)).start()
    try:
        httpd.serve_forever(poll_interval=0.5)
    except KeyboardInterrupt:
        print("\nCerrando Barco Store.")
    finally:
        httpd.server_close()
    return 0
