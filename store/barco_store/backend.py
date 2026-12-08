"""Acceso a Flatpak para Barco Store.

Toda la lógica que toca el sistema vive aquí. La interfaz web solo habla con
estas funciones a través del servidor local. Las operaciones que modifican el
sistema se ejecutan en segundo plano y se pueden seguir desde la interfaz.
"""

from __future__ import annotations

import os
import platform
import re
import shutil
import socket
import subprocess
import threading
import time
import uuid
from dataclasses import dataclass, field
from typing import Callable, Dict, List, Optional

from .catalog import APPS, CATEGORIES, app_by_id

FLATHUB_REPO = "https://flathub.org/repo/flathub.flatpakrepo"
FLATHUB_NAME = "flathub"
ICON_URL = "https://dl.flathub.org/media/icons/128x128/{app_id}.png"

APP_ID_RE = re.compile(r"^[A-Za-z0-9][A-Za-z0-9_.-]{2,254}$")
ANSI_RE = re.compile(r"\x1b\[[0-9;?]*[ -/]*[@-~]")

_FLATPAK = shutil.which("flatpak")


class StoreError(RuntimeError):
    """Error que se puede mostrar tal cual al usuario."""


@dataclass
class Job:
    """Una operación larga de Flatpak observable desde la web."""

    kind: str
    app_id: str = ""
    id: str = field(default_factory=lambda: uuid.uuid4().hex[:12])
    status: str = "queued"
    log: List[str] = field(default_factory=list)
    error: str = ""
    created: float = field(default_factory=time.time)
    finished: float = 0.0

    def add(self, line: str) -> None:
        clean = ANSI_RE.sub("", line).replace("\r", "").strip()
        if not clean:
            return
        # Las barras de progreso de Flatpak generan muchas líneas repetidas.
        if self.log and self.log[-1] == clean:
            return
        self.log.append(clean)
        if len(self.log) > 500:
            del self.log[: len(self.log) - 500]

    def snapshot(self) -> dict:
        return {
            "id": self.id,
            "kind": self.kind,
            "app_id": self.app_id,
            "status": self.status,
            "error": self.error,
            "log": self.log[-160:],
            "created": self.created,
            "finished": self.finished,
        }


class JobManager:
    """Cola mínima de trabajos en hilos daemon."""

    def __init__(self) -> None:
        self._jobs: Dict[str, Job] = {}
        self._lock = threading.Lock()

    def submit(self, kind: str, app_id: str, action: Callable[[Job], None]) -> Job:
        job = Job(kind=kind, app_id=app_id)
        with self._lock:
            self._prune_locked()
            self._jobs[job.id] = job
        thread = threading.Thread(
            target=self._run,
            args=(job, action),
            name="barco-store-%s" % job.id,
            daemon=True,
        )
        thread.start()
        return job

    def get(self, job_id: str) -> Optional[Job]:
        with self._lock:
            return self._jobs.get(job_id)

    def _run(self, job: Job, action: Callable[[Job], None]) -> None:
        job.status = "running"
        try:
            action(job)
        except StoreError as exc:
            job.status = "error"
            job.error = str(exc)
            job.add("ERROR: %s" % exc)
        except Exception as exc:  # pragma: no cover - defensa ante fallos raros
            job.status = "error"
            job.error = "Fallo inesperado: %s" % exc
            job.add("ERROR: %s" % exc)
        else:
            job.status = "done"
            job.add("Operación completada.")
        finally:
            job.finished = time.time()

    def _prune_locked(self) -> None:
        old = sorted(
            (j for j in self._jobs.values() if j.status in ("done", "error")),
            key=lambda j: j.finished,
        )
        for job in old[: max(0, len(old) - 40)]:
            self._jobs.pop(job.id, None)


JOBS = JobManager()


def flatpak_available() -> bool:
    return bool(_FLATPAK)


def _base_env() -> dict:
    env = os.environ.copy()
    # Mensajes estables y sin secuencias de color para el registro de la web.
    env.setdefault("LC_ALL", "C.UTF-8")
    env.setdefault("LANG", "C.UTF-8")
    env.setdefault("NO_COLOR", "1")
    return env


def _flatpak(args: List[str], timeout: int = 120, check: bool = True) -> str:
    if not _FLATPAK:
        raise StoreError(
            "Flatpak no está instalado. Instálalo con «sudo pacman -S flatpak»."
        )
    try:
        proc = subprocess.run(
            [_FLATPAK, *args],
            text=True,
            capture_output=True,
            timeout=timeout,
            env=_base_env(),
        )
    except FileNotFoundError:
        raise StoreError("No se encontró el ejecutable de Flatpak.")
    except subprocess.TimeoutExpired:
        raise StoreError("Flatpak tardó demasiado en responder.")

    output = (proc.stdout or "") + (proc.stderr or "")
    if check and proc.returncode != 0:
        raise StoreError(_short_error(output))
    return output


def _short_error(output: str) -> str:
    lines = [ANSI_RE.sub("", line).strip() for line in output.splitlines()]
    lines = [line for line in lines if line]
    if not lines:
        return "Flatpak devolvió un error sin detalles."
    # Las últimas líneas suelen contener la causa real.
    return " ".join(lines[-4:])


def _stream(args: List[str], job: Job) -> None:
    """Ejecuta Flatpak mostrando su salida en el trabajo."""
    if not _FLATPAK:
        raise StoreError(
            "Flatpak no está instalado. Instálalo con «sudo pacman -S flatpak»."
        )
    job.add("$ flatpak " + " ".join(args))
    try:
        proc = subprocess.Popen(
            [_FLATPAK, *args],
            stdout=subprocess.PIPE,
            stderr=subprocess.STDOUT,
            text=True,
            bufsize=1,
            env=_base_env(),
            start_new_session=True,
        )
    except FileNotFoundError:
        raise StoreError("No se encontró el ejecutable de Flatpak.")

    assert proc.stdout is not None
    try:
        for raw in proc.stdout:
            for part in raw.replace("\r", "\n").split("\n"):
                job.add(part)
    finally:
        proc.stdout.close()

    code = proc.wait()
    if code != 0:
        tail = job.log[-4:] if job.log else []
        detail = " ".join(tail) if tail else "sin detalles"
        raise StoreError("Flatpak terminó con error (%d): %s" % (code, detail))


def installed_apps() -> Dict[str, dict]:
    """Aplicaciones Flatpak instaladas, indexadas por identificador."""
    if not _FLATPAK:
        return {}
    try:
        output = _flatpak(
            [
                "list",
                "--app",
                "--columns=application,name,branch,origin,version,installation",
            ],
            timeout=30,
            check=False,
        )
    except StoreError:
        return {}

    apps: Dict[str, dict] = {}
    for line in output.splitlines():
        parts = line.split("\t")
        if len(parts) < 6:
            continue
        app_id, name, branch, origin, version, installation = parts[:6]
        if not APP_ID_RE.match(app_id):
            continue
        apps[app_id] = {
            "id": app_id,
            "name": name or app_id,
            "branch": branch,
            "origin": origin,
            "version": version,
            "installation": installation or "system",
        }
    return apps


def system_remotes() -> Dict[str, str]:
    if not _FLATPAK:
        return {}
    try:
        output = _flatpak(
            ["remotes", "--system", "--columns=name,url"], timeout=30, check=False
        )
    except StoreError:
        return {}
    remotes: Dict[str, str] = {}
    for line in output.splitlines():
        parts = line.split("\t")
        if len(parts) >= 2 and parts[0]:
            remotes[parts[0]] = parts[1]
    return remotes


def flatpak_version() -> str:
    if not _FLATPAK:
        return ""
    try:
        return _flatpak(["--version"], timeout=15, check=False).strip()
    except StoreError:
        return ""


def _ensure_flathub(job: Job) -> None:
    if FLATHUB_NAME not in system_remotes():
        job.add("Añadiendo el repositorio Flathub al sistema…")
        _stream(
            [
                "remote-add",
                "--if-not-exists",
                "--system",
                FLATHUB_NAME,
                FLATHUB_REPO,
            ],
            job,
        )


def _installation(app: dict) -> str:
    value = (app.get("installation") or "system").lower()
    return "user" if value == "user" else "system"


def install_app(app_id: str, job: Job) -> None:
    app = app_by_id(app_id)
    if not app:
        raise StoreError("Esa aplicación no está en el catálogo de Barco Store.")
    if app.get("bundled"):
        raise StoreError("Esa aplicación ya forma parte de la base de BarcoOS.")
    if app_id in installed_apps():
        job.add("%s ya está instalada." % app["name"])
        return

    _ensure_flathub(job)
    job.add("Instalando %s. Si el sistema lo pide, autoriza la operación." % app["name"])
    _stream(["install", "--system", "--assumeyes", FLATHUB_NAME, app_id], job)
    job.add("%s se instaló correctamente." % app["name"])


def remove_app(app_id: str, job: Job) -> None:
    installed = installed_apps()
    if app_id not in installed:
        raise StoreError("Esa aplicación no está instalada.")
    installation = _installation(installed[app_id])
    name = installed[app_id].get("name") or app_id
    job.add("Desinstalando %s del sistema…" % name)
    _stream(["uninstall", "--%s" % installation, "--assumeyes", app_id], job)
    job.add("%s se desinstaló correctamente." % name)


def update_all(job: Job) -> None:
    job.add("Actualizando aplicaciones y runtimes Flatpak del sistema…")
    _stream(["update", "--system", "--assumeyes"], job)
    installed = installed_apps()
    if any(_installation(app) == "user" for app in installed.values()):
        job.add("Actualizando la instalación Flatpak del usuario…")
        _stream(["update", "--user", "--assumeyes"], job)
    job.add("Las actualizaciones terminaron.")


def launch_app(app_id: str) -> None:
    if not APP_ID_RE.match(app_id):
        raise StoreError("Identificador de aplicación no válido.")
    installed = installed_apps()
    if app_id not in installed:
        raise StoreError("Esa aplicación no está instalada.")
    if not _FLATPAK:
        raise StoreError("Flatpak no está instalado.")
    try:
        subprocess.Popen(
            [_FLATPAK, "run", app_id],
            stdin=subprocess.DEVNULL,
            stdout=subprocess.DEVNULL,
            stderr=subprocess.DEVNULL,
            start_new_session=True,
            close_fds=True,
            env=_base_env(),
        )
    except OSError as exc:
        raise StoreError("No se pudo abrir la aplicación: %s" % exc)


def catalog_for_web() -> List[dict]:
    entries: List[dict] = []
    for app in APPS:
        entry = dict(app)
        entry["category_name"] = next(
            (c["name"] for c in CATEGORIES if c["id"] == app["category"]), "Otras"
        )
        entry["icon_url"] = ICON_URL.format(app_id=app["id"])
        entries.append(entry)
    return entries


def _os_release() -> Dict[str, str]:
    data: Dict[str, str] = {}
    try:
        with open("/etc/os-release", encoding="utf-8") as handle:
            for line in handle:
                line = line.strip()
                if not line or line.startswith("#") or "=" not in line:
                    continue
                key, value = line.split("=", 1)
                data[key] = value.strip().strip('"')
    except OSError:
        pass
    return data


def _uptime_seconds() -> float:
    try:
        with open("/proc/uptime", encoding="utf-8") as handle:
            return float(handle.read().split()[0])
    except (OSError, ValueError, IndexError):
        return 0.0


def _cpu_model() -> str:
    try:
        with open("/proc/cpuinfo", encoding="utf-8") as handle:
            for line in handle:
                if line.lower().startswith("model name"):
                    return line.split(":", 1)[1].strip()
    except OSError:
        pass
    return platform.machine()


def system_info() -> dict:
    """Datos de solo lectura del equipo para el centro del sistema."""
    release = _os_release()
    disk_total = 0
    disk_free = 0
    try:
        usage = shutil.disk_usage("/")
        disk_total, disk_free = usage.total, usage.free
    except OSError:
        pass
    try:
        hostname = socket.gethostname()
    except OSError:
        hostname = ""
    return {
        "os_name": release.get("NAME", "BarcoOS"),
        "os_version": release.get("VERSION") or release.get("PRETTY_NAME", ""),
        "kernel": platform.release(),
        "hostname": hostname,
        "cpu": _cpu_model(),
        "uptime": int(_uptime_seconds()),
        "disk_total": disk_total,
        "disk_free": disk_free,
    }


def store_state() -> dict:
    installed = installed_apps()
    catalog_ids = {app["id"] for app in APPS}
    extras = [
        {
            "id": app_id,
            "name": info.get("name") or app_id,
            "version": info.get("version") or "",
            "origin": info.get("origin") or "",
            "installation": info.get("installation") or "system",
        }
        for app_id, info in sorted(installed.items())
        if app_id not in catalog_ids
    ]
    remotes = system_remotes()
    return {
        "catalog": catalog_for_web(),
        "categories": CATEGORIES,
        "installed": installed,
        "extras": extras,
        "system": system_info(),
        "flatpak": flatpak_available(),
        "flatpak_version": flatpak_version(),
        "remotes": remotes,
        "flathub": FLATHUB_NAME in remotes,
        "store_version": "1.0",
    }
