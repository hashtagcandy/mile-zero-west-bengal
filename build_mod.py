"""Build in a development checkout. Never modify the game or live mods."""
import importlib
import os
from pathlib import Path
import shutil
import subprocess
import sys
import zipfile

from lupa.luajit21 import LuaRuntime
from patch03 import digest

BASE = "75b93f136b580e633faa65f74e814cffd376696cbfc3e72b9b4b3cab4a7d2eed"
ART = ["mz_bengal.zip", "mz_environment04.zip", "mz_architecture05.zip",
       "mz_jadavpur06.zip", "mz_forecourt07.zip"]
ROOT = Path(__file__).resolve().parent


def run(script):
    subprocess.run([sys.executable, "-X", "utf8", script], check=True)


def compile_changes(original):
    import wb
    import patch02
    world = patch02.patched(original.read(patch02.key).decode())
    generator = wb.patch()
    for version in range(3, 14):
        patch = importlib.import_module(f"patch{version:02}")
        generator = patch.patched(generator)
        if hasattr(patch, "launch"):
            world = patch.launch(world)
        if hasattr(patch, "art"):
            patch.art()
    run("compose11.py")
    changes = {wb.key: generator.encode(), patch02.key: world.encode(),
               "lua/ge/extensions/e2r/mzmotion.lua": Path("motion11.lua").read_text().encode()}
    for code in changes.values():
        LuaRuntime().compile(code)
    return changes


def build():
    if not __debug__:
        raise RuntimeError("Run with assertions enabled")
    os.chdir(ROOT)
    base = Path("original.zip")
    if not base.is_file() or digest(base) != BASE:
        sys.exit("Missing or unsupported original.zip. See README.md before building.")
    target = Path("dist")
    target.mkdir(exist_ok=True)
    inspect = Path("inspect")
    inspect.mkdir(exist_ok=True)
    with zipfile.ZipFile(base) as original:
        for name in original.namelist():
            if name.startswith("lua/ge/extensions/e2r/") and name.endswith(".lua"):
                (inspect / Path(name).name).write_bytes(original.read(name))
        for art in ("art03.ps1", "art04.ps1", "art06.ps1"):
            subprocess.run(["pwsh", "-NoProfile", "-File", art], check=True)
        changes = compile_changes(original)
        if not Path("city11.json").is_file() or "--refresh" in sys.argv:
            run("extract11.py")
            run("buildcity11.py")
        changes["art/milezero11/city.json"] = Path("city11.json").read_bytes()
        tmp = target / "planet.tmp"
        with zipfile.ZipFile(tmp, "w", zipfile.ZIP_DEFLATED, compresslevel=1) as out:
            for entry in original.infolist():
                if entry.filename in changes:
                    continue
                with original.open(entry) as src, out.open(entry.filename, "w") as dst:
                    shutil.copyfileobj(src, dst, 1024 * 1024)
            for name, content in changes.items():
                out.writestr(name, content)
        with zipfile.ZipFile(tmp) as check:
            assert not check.testzip()
            assert len(check.namelist()) == len(set(original.namelist()) | set(changes))
            for k, data in changes.items():
                assert check.read(k) == data
        for asset in ART:
            shutil.copyfile(asset, target / asset)
        tmp.replace(target / "earthng_planet.zip")
    print("Local build ready in dist. Live game unchanged.")


if __name__ == "__main__":
    build()
