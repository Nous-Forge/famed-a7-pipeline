"""Run Godot with no Windows crash box (owner 17:32 "go way 1"). Per process only; no registry.
Usage: python godot_quiet.py [GODOT_ARGS...]   (or: python godot_quiet.py --exe PATH ARGS...)
Sets SEM_FAILCRITICALERRORS|SEM_NOGPFAULTERRORBOX|SEM_NOOPENFILEERRORBOX (0x8003); children inherit it.
Adds --log-file to a writable path when none is given. Passes the exit code on; a crash prints GODOT_CRASH."""
import ctypes, os, subprocess, sys, time
ctypes.windll.kernel32.SetErrorMode(0x8003)
args = sys.argv[1:]
exe = r"C:/Tools/godot/4.5.1/4.5.1-retained/bin/Godot_v4.5.1-stable_win64_console.exe"
if args[:1] == ["--exe"]: exe, args = args[1], args[2:]
if "--log-file" not in args:
    d = None
    for c in (os.path.join(os.getcwd(), ".godot-logs"), os.path.join(os.path.dirname(os.path.abspath(__file__)), "godot-logs")):
        try:
            os.makedirs(c, exist_ok=True); open(os.path.join(c, ".w"), "a").close(); d = c; break
        except OSError: pass
    args = ["--log-file", os.path.join(d, "godot-%d-%d.log" % (time.time(), os.getpid()))] + args
rc = subprocess.run([exe] + args).returncode
if rc < 0 or rc >= 0xC0000000 or rc == 3221225477:
    print("GODOT_CRASH exit %d (0x%X)" % (rc, rc & 0xFFFFFFFF), file=sys.stderr)
sys.exit(rc)
