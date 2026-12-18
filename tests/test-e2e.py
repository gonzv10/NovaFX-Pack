#!/usr/bin/env python3
"""Prueba de punta a punta del instalador y el desinstalador con un GitHub falso.

Levanta un servidor local que responde como la API de releases, con zips en los tres
formatos que publican los autores reales, y corre install.ps1 / uninstall.ps1 de verdad
contra una carpeta de OBS falsa.

Uso: python3 tests/test-e2e.py   (necesita pwsh en el PATH o en PWSH=/ruta/pwsh)
"""
import http.server
import io
import json
import os
import shutil
import subprocess
import sys
import tempfile
import threading
import zipfile

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
PWSH = os.environ.get("PWSH") or shutil.which("pwsh") or "/opt/pwsh/pwsh"


def hacer_zip(archivos):
    buf = io.BytesIO()
    with zipfile.ZipFile(buf, "w") as z:
        for nombre in archivos:
            z.writestr(nombre, "contenido de " + nombre)
    return buf.getvalue()


# repo -> (tag, {nombre_asset: bytes})
RELEASES = {
    "exeldro/obs-move-transition": ("3.2.2", {
        "move-transition-3.2.2-macos-universal.pkg": b"x",
        "move-transition-3.2.2-windows-x64.zip": hacer_zip([
            "obs-plugins/64bit/move-transition.dll",
            "data/obs-plugins/move-transition/locale/es-ES.ini",
        ]),
    }),
    "FiniteSingularity/obs-composite-blur": ("v1.6.1", {
        "obs-composite-blur-1.6.1-windows-legacy-x64.zip": hacer_zip(["obs-plugins/64bit/legacy.dll"]),
        "obs-composite-blur-1.6.1-windows-x64.zip": hacer_zip([
            "obs-composite-blur/bin/64bit/obs-composite-blur.dll",
            "obs-composite-blur/data/locale/en-US.ini",
        ]),
    }),
    "phandasm/waveform": ("v1.9.1", {
        "Waveform_v1.9.1_Windows_x86_64.zip": hacer_zip([
            "bin/64bit/waveform.dll",
            "data/locale/en-US.ini",
        ]),
    }),
    "FiniteSingularity/obs-advanced-masks": ("v1.6.1", {
        "obs-advanced-masks-1.6.1-windows-legacy-x64.zip": hacer_zip(["obs-plugins/64bit/legacy.dll"]),
        "obs-advanced-masks-1.6.1-windows-x64.zip": hacer_zip([
            "obs-advanced-masks/obs-advanced-masks.dll",
            "obs-advanced-masks/obs-advanced-masks.pdb",
            "obs-advanced-masks/data/manifest.json",
            "obs-advanced-masks/data/shaders/mask.effect",
        ]),
    }),
    "exeldro/obs-3d-effect": ("0.1.5", {
        "3d-effect-0.1.5-windows-x64-Installer.exe": b"exe",
    }),
}


class Falso(http.server.BaseHTTPRequestHandler):
    def log_message(self, *a):
        pass

    def do_GET(self):
        base = "http://127.0.0.1:%d" % self.server.server_port
        partes = self.path.strip("/").split("/")
        if partes[0] == "repos" and partes[-1] == "latest":
            repo = "/".join(partes[1:3])
            if repo not in RELEASES:
                self.send_response(404); self.end_headers(); return
            tag, assets = RELEASES[repo]
            cuerpo = json.dumps({
                "tag_name": tag,
                "assets": [{"name": n, "size": len(b),
                            "browser_download_url": "%s/dl/%s/%s" % (base, repo, n)}
                           for n, b in assets.items()],
            }).encode()
            self.send_response(200)
            self.send_header("Content-Type", "application/json")
            self.end_headers()
            self.wfile.write(cuerpo)
            return
        if partes[0] == "dl":
            repo, nombre = "/".join(partes[1:3]), partes[3]
            datos = RELEASES[repo][1][nombre]
            self.send_response(200)
            self.send_header("Content-Type", "application/octet-stream")
            self.end_headers()
            self.wfile.write(datos)
            return
        self.send_response(404)
        self.end_headers()


def correr(script, *args, env):
    cmd = [PWSH, "-NoProfile", "-File", os.path.join(RAIZ, "scripts", script), *args]
    r = subprocess.run(cmd, env=env, capture_output=True, text=True, timeout=120)
    salida = r.stdout + r.stderr
    if r.returncode != 0:
        print(salida)
        raise SystemExit("%s terminó con código %d" % (script, r.returncode))
    return salida


def main():
    srv = http.server.ThreadingHTTPServer(("127.0.0.1", 0), Falso)
    threading.Thread(target=srv.serve_forever, daemon=True).start()
    tmp = tempfile.mkdtemp(prefix="novafx-e2e-")
    obs = os.path.join(tmp, "obs-studio")
    pdata = os.path.join(tmp, "ProgramData")
    for d in ("bin/64bit", "obs-plugins/64bit", "data/obs-plugins"):
        os.makedirs(os.path.join(obs, d))
    # Un plugin que el usuario instaló por su cuenta: NovaFX no debe tocarlo.
    ajeno = os.path.join(obs, "obs-plugins/64bit/plugin-del-usuario.dll")
    open(ajeno, "w").write("mio")

    env = dict(os.environ, NOVAFX_API_BASE="http://127.0.0.1:%d" % srv.server_port,
               ProgramData=pdata, NO_COLOR="1")
    fallos = []

    def chequear(cond, nombre):
        print(("  OK    " if cond else "  FALLA ") + nombre)
        if not cond:
            fallos.append(nombre)

    try:
        print("Instalación")
        out = correr("install.ps1", "-Plugins", "move,composite-blur,waveform,3d-effect,advanced-masks",
                     "-SinPreguntas", "-ObsPath", obs, env=env)
        chequear(os.path.isfile(os.path.join(obs, "obs-plugins/64bit/move-transition.dll")),
                 "Move (zip clásico) queda en obs-plugins/64bit")
        chequear(os.path.isfile(os.path.join(obs, "data/obs-plugins/move-transition/locale/es-ES.ini")),
                 "Move copia sus datos")
        chequear(os.path.isfile(os.path.join(pdata, "obs-studio/plugins/obs-composite-blur/bin/64bit/obs-composite-blur.dll")),
                 "Composite Blur (OBS 30+) queda en ProgramData/obs-studio/plugins")
        chequear(not os.path.exists(os.path.join(obs, "obs-plugins/64bit/legacy.dll")),
                 "no instala la versión legacy")
        chequear(os.path.isfile(os.path.join(pdata, "obs-studio/plugins/waveform/bin/64bit/waveform.dll")),
                 "Waveform (zip sin carpeta raíz) usa el id como carpeta")
        chequear(os.path.isfile(os.path.join(pdata, "obs-studio/plugins/obs-advanced-masks/bin/64bit/obs-advanced-masks.dll")),
                 "Advanced Masks (formato OBS 32+) queda convertido a bin/64bit")
        chequear(os.path.isfile(os.path.join(pdata, "obs-studio/plugins/obs-advanced-masks/data/manifest.json")),
                 "Advanced Masks copia data/manifest.json")
        chequear(os.path.isfile(os.path.join(pdata, "NovaFX/instalador.log")), "deja un registro en NovaFX/instalador.log")
        chequear("Sin zip de Windows" in out, "3D Effect sin zip se informa y no rompe el resto")
        registro = json.load(open(os.path.join(pdata, "NovaFX/instalado.json"), encoding="utf-8-sig"))
        chequear(sorted(registro) == ["advanced-masks", "composite-blur", "move", "waveform"], "registro con los 4 instalados")

        print("Avance para el instalador .exe")
        prog = os.path.join(tmp, "progreso.txt")
        correr("install.ps1", "-Plugins", "move,waveform", "-Forzar", "-ObsPath", obs, "-ArchivoProgreso", prog, env=env)
        lineas = open(prog, encoding="ascii").read().split("\n")
        chequear(lineas[0] == "TOTAL 2", "anota el total de plugins")
        chequear("PLUGIN 1 Move" in lineas and "PLUGIN 2 Waveform" in lineas, "anota cada plugin")
        chequear(any(l.startswith("FIN 0") for l in lineas), "anota el final sin errores")

        print("Segunda pasada (ya al día)")
        out = correr("install.ps1", "-Plugins", "move,composite-blur,waveform",
                     "-SinPreguntas", "-ObsPath", obs, env=env)
        chequear(out.count("Al día") >= 3 or out.count("Ya tienes la última versión") >= 3,
                 "no vuelve a descargar lo que está al día")

        print("Actualización")
        RELEASES["phandasm/waveform"] = ("v1.9.2", {
            "Waveform_v1.9.2_Windows_x86_64.zip": hacer_zip(["bin/64bit/waveform.dll"]),
        })
        out = correr("install.ps1", "-Actualizar", "-SinPreguntas", "-ObsPath", obs, env=env)
        registro = json.load(open(os.path.join(pdata, "NovaFX/instalado.json"), encoding="utf-8-sig"))
        chequear(registro["waveform"]["version"] == "v1.9.2", "actualiza Waveform a la versión nueva")
        chequear(not os.path.exists(os.path.join(pdata, "obs-studio/plugins/waveform/data/locale/en-US.ini")),
                 "borra archivos viejos que la versión nueva ya no trae")

        print("Estado para el Centro NovaFX")
        cmd = [PWSH, "-NoProfile", "-File", os.path.join(RAIZ, "scripts", "estado.ps1"),
               "-Plugins", "move,waveform,3d-effect"]
        r = subprocess.run(cmd, env=env, capture_output=True, text=True, timeout=60)
        try:
            estado = {e["id"]: e for e in json.loads(r.stdout)}
        except ValueError:
            print(r.stdout, r.stderr)
            estado = {}
        chequear(set(estado) == {"move", "waveform", "3d-effect"}, "estado.ps1 devuelve solo JSON con los pedidos")
        chequear(estado.get("waveform", {}).get("version") == "v1.9.2", "estado.ps1 trae la última versión")
        chequear(estado.get("3d-effect", {}).get("error") == "sin zip de Windows", "estado.ps1 avisa si no hay zip")

        print("Desinstalación")
        correr("uninstall.ps1", "-Todo", "-SinPreguntas", env=env)
        chequear(not os.path.exists(os.path.join(obs, "obs-plugins/64bit/move-transition.dll")), "quita Move")
        chequear(not os.path.exists(os.path.join(obs, "data/obs-plugins/move-transition")), "quita la carpeta de datos de Move")
        chequear(not os.path.exists(os.path.join(pdata, "obs-studio/plugins/obs-composite-blur")), "quita la carpeta de Composite Blur")
        chequear(not os.path.exists(os.path.join(pdata, "obs-studio/plugins/waveform")), "quita la carpeta de Waveform")
        chequear(not os.path.exists(os.path.join(pdata, "obs-studio/plugins/obs-advanced-masks")), "quita la carpeta de Advanced Masks")
        chequear(os.path.isfile(ajeno), "no toca plugins que no instaló NovaFX")
        chequear(os.path.isdir(os.path.join(obs, "obs-plugins/64bit")) and os.path.isdir(os.path.join(obs, "data/obs-plugins")),
                 "no borra las carpetas propias de OBS")
        chequear(os.path.isdir(os.path.join(pdata, "obs-studio/plugins")), "no borra la carpeta de plugins de OBS")
    finally:
        srv.shutdown()
        shutil.rmtree(tmp, ignore_errors=True)

    print()
    if fallos:
        print("%d prueba(s) fallaron" % len(fallos))
        sys.exit(1)
    print("Todas las pruebas de punta a punta pasaron")


if __name__ == "__main__":
    main()
