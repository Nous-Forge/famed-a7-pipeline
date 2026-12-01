"""G31 / PIE-314: package the committed game for another Windows computer (the submission ZIP).

Use: python package_pc.py [name]   (default name: godot-v8-<YYYYMMDD-HHMM>)
Makes <builds>/<name>/ (FAMED.exe, FAMED_console.exe, FAMED.pck, play.bat, README.md, BUILD.txt)
(folder only, no zip). Then the install test: copy the folder to a new temp folder (not the dev folder), check the
pack holds every res:// file the game names, start the unzipped FAMED_console.exe headless, check the log.

Settings (environment variables, all optional; see README.md "Environment variables"):
  FAMED_GODOT   path of Godot_v4.5-stable_win64.exe (the console exe must sit next to it)
                default: C:/tools/godot/Godot_v4.5-stable_win64.exe
  FAMED_BUILDS  output folder. Default: <repository>/builds/pc (git-ignored)
"""
import configparser
import hashlib
import io
import os
import re
import shutil
import struct
import subprocess
import sys
import tarfile
import tempfile
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]          # the repository (worktree) root
BUILDS = Path(os.environ.get("FAMED_BUILDS") or ROOT / "builds/pc")
RUNTIME = Path(os.environ.get("FAMED_GODOT") or "C:/tools/godot/Godot_v4.5-stable_win64.exe")
ENGINE = RUNTIME.with_name(RUNTIME.stem + "_console.exe")   # official console wrapper, same folder
VERSION = "4.5.stable.official"
PLAY_BAT = '@echo off\r\ncd /d "%~dp0"\r\nstart "" "%~dp0FAMED.exe" --main-pack "%~dp0FAMED.pck"\r\n'
FILES = ["BUILD.txt", "FAMED.exe", "FAMED.pck", "FAMED_console.exe", "README.md", "play.bat"]
BAD_LOG = ("SCRIPT ERROR", "Parse Error", "MISSING:", "Failed loading resource", "Cannot open file")
# Check 2: res:// names in game code, scenes and data. Templates (with %) and folders are skipped.
RES = re.compile(r'res://[A-Za-z0-9_./-]+\.(?:tscn|tres|gd|png|ogg|wav|json|csv|cfg|ttf|otf)')


def sha(p):
    return hashlib.sha256(p.read_bytes()).hexdigest()


def godot(args, log, cwd=None, exe=None):
    """Runs the console engine headless. Returns the log text; fails on a bad exit code."""
    p = subprocess.run([str(exe or ENGINE), "--headless", *args], cwd=cwd, capture_output=True, timeout=600)
    text = (p.stdout + p.stderr).decode(errors="replace")
    log.write_text(text)
    if p.returncode:
        sys.exit(f"FAIL {log.name}: exit {p.returncode}")
    return text


def check_engine():
    out = subprocess.run([str(ENGINE), "--version"], capture_output=True, text=True).stdout.strip()
    if not out.startswith(VERSION):
        sys.exit(f"FAIL engine: {ENGINE} reports '{out}', need Godot {VERSION} (README.md)")
    return out


def snapshot(rev, stage):
    """Committed game/godot plus committed owner art (as res://art_web, the export_web.bat way)."""
    data = subprocess.check_output(["git", "archive", rev, "game/godot", "art"], cwd=ROOT)
    with tarfile.open(fileobj=io.BytesIO(data)) as t:
        t.extractall(stage, filter="data")
    project = stage / "game/godot"
    shutil.copytree(stage / "art", project / "art_web", ignore=lambda d, n: [x for x in n if
                    (Path(d) / x).is_file() and not x.endswith(".png")])
    return project


def pck_files(pck):
    """File names inside a Godot 4 .pck (pack format 2 or 3, not encrypted)."""
    with open(pck, "rb") as f:
        if f.read(4) != b"GDPC":
            sys.exit(f"FAIL {pck}: not a Godot pack")
        fmt, _, _, _, flags = struct.unpack("<5I", f.read(20))
        f.read(8)                                    # file base
        if fmt >= 3:
            f.seek(struct.unpack("<Q", f.read(8))[0])  # directory offset
        else:
            f.read(64)                               # 16 reserved
        if flags & 1:
            sys.exit(f"FAIL {pck}: encrypted directory")
        names = []
        for _ in range(struct.unpack("<I", f.read(4))[0]):
            n = struct.unpack("<I", f.read(4))[0]
            names.append(f.read(n).rstrip(b"\0").decode().removeprefix("res://"))
            f.read(8 + 8 + 16 + 4)
        return names


def check_pack(project, names):
    """Check 2: every res:// file the source names is in the pack (raw, .import remap or .remap)."""
    have = set(names)
    need = set()
    for p in project.rglob("*"):
        if p.suffix in (".gd", ".tscn", ".tres", ".godot", ".json", ".cfg") and not {"tests", ".godot"} & set(p.parts):
            need.update(m.removeprefix("res://") for m in RES.findall(p.read_text(errors="replace")))
    editor_only = {"addons/slot_lab/plugin.cfg", "addons/slot_lab/plugin.gd"}   # excluded in export_presets.cfg
    lost = sorted(n for n in need if n not in editor_only and (project / n).exists() and not ({n, n + ".import", n + ".remap"} & have))
    junk = sorted(n for n in names if n.startswith(("tests/", "Godot/", ".godot/editor")) or
                  n.endswith((".log", ".py", ".bat", ".psd", ".kra", ".aseprite", ".blend")))
    return need, lost, junk


def build(rev, out, work):
    project = snapshot(rev, work / "src")
    godot(["--path", str(project), "--import"], work / "import.log")
    out.mkdir(parents=True)
    # Use Godot's resource editor for both PE files, including the console wrapper.
    # The local engine files are custom templates, so Windows export templates and
    # a separate rcedit install are not required. Only the archived preset is edited.
    presets = project / "export_presets.cfg"
    config = configparser.ConfigParser(interpolation=None)
    config.read(presets)
    options = config[next(s + ".options" for s in config.sections()
                          if config[s].get("name") == '"Windows Desktop"')]
    console_out = work / "console"
    console_out.mkdir()
    for template, dest, log in ((RUNTIME, out / "FAMED.exe", "export.log"),
                               (ENGINE, console_out / "FAMED_console.exe", "export-console.log")):
        options["custom_template/release"] = '"' + template.resolve().as_posix() + '"'
        options["debug/export_console_wrapper"] = "0"
        with presets.open("w") as f:
            config.write(f)
        godot(["--path", str(project), "--export-release", "Windows Desktop", str(dest)], work / log)
    shutil.copy2(console_out / "FAMED_console.exe", out / "FAMED_console.exe")
    (out / "play.bat").write_text(PLAY_BAT, newline="")
    shutil.copy2(project / "README.md", out / "README.md")
    (out / "BUILD.txt").write_text(
        f"FAMED Godot v8 ({out.name})\nCommit: {rev}\nEngine: Godot {check_engine()}\n"
        f"FAMED.pck sha256: {sha(out / 'FAMED.pck')}\n")
    return out, project   # owner 11-27 15:03: build = folder only, no zip


def install_test(archive, project, work):
    """Copy the build folder far from the dev folder (no host art fallback) and start the unzipped pack headless."""
    dest = Path(tempfile.mkdtemp(prefix="famed_g31_install_"))
    pkg = dest / archive.name
    shutil.copytree(archive, pkg)   # copy the build folder far from the dev folder
    names = sorted(p.name for p in pkg.iterdir())
    packed = pck_files(pkg / "FAMED.pck")
    need, lost, junk = check_pack(project, packed)
    (work / "pck-files.txt").write_text("\n".join(sorted(packed)) + "\n")
    print(f"pack: {len(packed)} files; {len(need)} res:// names in game code; missing {len(lost)}; junk {len(junk)}")
    for n in lost[:20] + junk[:20]:
        print("  " + n)
    # The README command, run from the unzipped folder.
    text = godot(["--main-pack", "FAMED.pck", "--quit-after", "600"], work / "install-run.log", cwd=pkg,
                 exe=pkg / "FAMED_console.exe")
    bad = [line for line in text.splitlines() if any(b in line for b in BAD_LOG)]
    started = "FAMED" in text or "Godot Engine v4.5" in text
    print(f"install folder: {pkg}\nfiles: {names}")
    print(f"{'PASS' if not bad and started else 'FAIL'} install run, {len(bad)} bad log lines")
    for line in bad[:10]:
        print("  " + line)
    return 0 if not bad and started and not lost and not junk and names == FILES else 1


def main(argv):
    check_engine()
    rev = subprocess.check_output(["git", "rev-parse", "HEAD"], cwd=ROOT, text=True).strip()
    out = BUILDS / (argv[1] if len(argv) > 1 else time.strftime("godot-v8-%Y%m%d-%H%M"))
    if out.exists() or out.with_suffix(".zip").exists():
        sys.exit(f"{out} exists. Give a new name.")
    work = Path(tempfile.mkdtemp(prefix="famed_g31_work_"))
    archive, project = build(rev, out, work)
    print(f"build: {out}, logs: {work}")
    return install_test(archive, project, work)


if __name__ == "__main__":
    sys.exit(main(sys.argv))
