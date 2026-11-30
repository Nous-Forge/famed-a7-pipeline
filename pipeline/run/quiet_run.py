"""Run any command with the Windows crash box off (0x8003); children (Codex, Godot) inherit it. Owner 17:32 way 1."""
import ctypes, subprocess, sys
ctypes.windll.kernel32.SetErrorMode(0x8003)
sys.exit(subprocess.run(sys.argv[1:]).returncode)
