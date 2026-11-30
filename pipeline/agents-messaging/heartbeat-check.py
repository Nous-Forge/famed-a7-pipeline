"""Read-only heartbeat check (Manager, owner 2026-11-23 03:27).

Reads docs/studio/heartbeats/ROLE.txt in the main checkout and in every
.claude/worktrees/*/ folder. Uses the newest file time per role.
A file older than 2x its cron period = that chat lost its crons.
Prints one line per role. Exit 1 if any role is STALE. Changes nothing.

Run: python -I -B tools/heartbeat-check.py
"""
import sys
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
# role -> cron period in minutes (Lead Eng ladder 5/10/20: 40 = reading of the page)
PERIOD = {"studio-manager": 30, "studio-runner": 15, "studio-auditor": 22, "lead-eng": 20, "lead-web-d": 60}


def newest(role):
    found = []
    dirs = [ROOT / "docs/studio/heartbeats"] + list(
        (ROOT / ".claude/worktrees").glob("*/docs/studio/heartbeats")
    )
    for d in dirs:
        f = d / (role + ".txt")
        if f.is_file():
            found.append(f)
    return max(found, key=lambda f: f.stat().st_mtime) if found else None


def main():
    now = time.time()
    stale = False
    for role, period in PERIOD.items():
        f = newest(role)
        if f is None:
            print(f"{role}: NO FILE (period {period} min)")
            stale = True
            continue
        age = (now - f.stat().st_mtime) / 60
        state = "OK" if age <= 2 * period else "STALE: send Loop redo (Step 0)"
        stale = stale or state != "OK"
        print(f"{role}: {age:.0f} min old, limit {2 * period} min, {state}")
    return 1 if stale else 0


if __name__ == "__main__":
    sys.exit(main())
