#!/usr/bin/env python3
"""Candidate replacement for inbox-watch.sh. Not enabled by this file existing.

Run only after an authorized transition stops the Bash watcher for the same role.
Polling is local: no model, network, API or chat-delivery call.
Print one NEW INBOX FILE line and exit; the supervising app handles completion.
Use --once for a single check (exit 3 means no new file). Tests keep all fixtures.
"""
import argparse
import errno
import json
import os
from pathlib import Path
import re
import subprocess
import sys
import tempfile
import time

CODEX_ROLES = {"codex", "codex-director", "codex-pc-cleaner",
               "studio-help-spawner", "codex-auditor", "runner"}
LEDGER = "_handled-ledger.txt"


def role_name(value):
    if not value:
        raise ValueError("NO ROLE GIVEN: use your own Claude mailbox role")
    if not re.fullmatch(r"[A-Za-z0-9_-]+", value):
        raise ValueError("BAD ROLE: use one mailbox folder name")
    if value in CODEX_ROLES:
        raise ValueError("CODEX INBOX: this checker is for Claude roles only")
    return value


def posix_checksum(data):
    """POSIX cksum CRC, including byte length, matching the Bash lock name."""
    crc = 0
    for byte in data:
        crc ^= byte << 24
        for _ in range(8):
            crc = ((crc << 1) ^ (0x04C11DB7 if crc & 0x80000000 else 0)) & 0xFFFFFFFF
    length = len(data)
    while length:
        crc ^= (length & 255) << 24
        for _ in range(8):
            crc = ((crc << 1) ^ (0x04C11DB7 if crc & 0x80000000 else 0)) & 0xFFFFFFFF
        length >>= 8
    return (~crc) & 0xFFFFFFFF


def bash_root_name(root):
    name = root.resolve().as_posix()
    if re.match(r"^[A-Za-z]:/", name):
        name = "/" + name[0].lower() + name[2:]
    return name


class AlreadyRunning(Exception):
    pass


# Manager GO 2026-11-11 14:36 PT (Piero's voice; trust lever Full auto): a marker whose PID is not an
# inbox-watch process for that role is stale (web-designer marker 67716 was smartscreen.exe). No kill, no
# manual lock reset: the checker reads the process list only. Proof chain: this process already holds the
# OS lock, so no Python copy for this role and root is alive (Python copies of other roots, such as [Mars],
# use another lock file and do not block). Still blocking: the marker PID itself as a live inbox-watch
# process for the role, or any live obsolete Bash copy for the role (it takes no OS lock; MSYS PIDs differ).
SPLIT = re.compile(r"""[\s"'\\;&|()<>]+""")


def watcher_matches(cmdline, role, kinds=("py", "sh")):
    """True when a command line runs inbox-watch.<kind> for this exact role."""
    tokens = [t for t in SPLIT.split(cmdline or "") if t]
    script = re.compile(r"inbox-watch\.(" + "|".join(kinds) + r")$")
    return any(script.search(t) for t in tokens) and role in tokens


def list_processes():
    """Return [(pid, cmdline)] of live processes whose command line names inbox-watch; None if unreadable.

    Read only. Windows: one PowerShell CIM query (the pattern is split so the query never matches itself).
    """
    try:
        if os.name == "nt":
            query = ("$p='inbox-'+'watch'; Get-CimInstance Win32_Process | "
                     "Where-Object { $_.CommandLine -like ('*'+$p+'*') } | "
                     "Select-Object ProcessId,CommandLine | ConvertTo-Json -Compress")
            done = subprocess.run(["powershell", "-NoProfile", "-NonInteractive", "-Command", query],
                                  capture_output=True, text=True, timeout=30)
            if done.returncode != 0:
                return None
            text = done.stdout.strip()
            rows = json.loads(text) if text else []
            rows = [rows] if isinstance(rows, dict) else rows
            return [(int(r["ProcessId"]), r.get("CommandLine") or "") for r in rows]
        done = subprocess.run(["ps", "-eo", "pid=,args="], capture_output=True, text=True, timeout=30)
        if done.returncode != 0:
            return None
        out = []
        for line in done.stdout.splitlines():
            pid, _, args = line.strip().partition(" ")
            if pid.isdecimal() and "inbox-watch" in args:
                out.append((int(pid), args))
        return out
    except (OSError, ValueError, KeyError, TypeError, subprocess.TimeoutExpired):
        return None


def live_blockers(role, marker_pid, lister=list_processes):
    """PIDs that keep a marker alive (marker PID as a watcher, or a Bash copy); None if the list is unreadable."""
    rows = lister()
    if rows is None:
        return None
    return [pid for pid, cmd in rows if pid != os.getpid() and (
        (pid == marker_pid and watcher_matches(cmd, role)) or watcher_matches(cmd, role, ("sh",)))]


class RoleLock:
    """OS lock for Python copies. A nonempty PID marker blocks the start, except a stale one.

    Stale (2026-11-11): this process holds the OS lock (so no Python copy holds it), the role is known, the
    process list is readable, the marker PID is not a live inbox-watch for the role, and no Bash copy runs. Then the stale PID is
    reported and replaced. Unreadable list, unknown role or a live copy: refuse and preserve the marker.
    """
    def __init__(self, path, role=None, lister=list_processes):
        self.path, self.file, self.locked, self.owns_marker = path, None, False, False
        self.role, self.lister, self.stale_marker = role, lister, None

    def __enter__(self):
        self.path.parent.mkdir(parents=True, exist_ok=True)
        self.file = self.path.open("a+b")
        try:
            self.file.seek(0)
            if os.name == "nt":
                import msvcrt
                msvcrt.locking(self.file.fileno(), msvcrt.LK_NBLCK, 1)
            else:
                import fcntl
                fcntl.flock(self.file.fileno(), fcntl.LOCK_EX | fcntl.LOCK_NB)
            self.locked = True
            self.file.seek(0)
            marker_bytes = self.file.read()
            marker = marker_bytes.decode("ascii").strip()
            if marker_bytes:  # Only zero bytes mean empty; preserve whitespace too.
                if not marker.isdecimal():
                    raise ValueError("Unknown lock marker preserved; no takeover")
                # Bash stores an MSYS PID, which is not a Windows process ID, so the check below looks for
                # ANY live inbox-watch copy for the role by command line, not for the marker PID alone.
                live = live_blockers(self.role, int(marker), self.lister) if self.role else None
                if live is None or live:
                    why = ("live inbox-watch PID(s) " + ", ".join(map(str, live))) if live else "stop unverified"
                    raise AlreadyRunning("WATCHER ALREADY RUNNING OR STOP UNVERIFIED: "
                                         "existing PID marker " + marker + " (" + why + "); marker preserved")
                self.stale_marker = marker
                print("STALE MARKER " + marker + ": no live inbox-watch process for " + self.role
                      + "; replaced (no kill)", file=sys.stderr, flush=True)
            self.file.seek(0)
            self.file.truncate()
            self.file.write(str(os.getpid()).encode("ascii"))
            self.file.flush()
            self.owns_marker = True
            return self
        except OSError as error:
            self.__exit__(None, None, None)
            if error.errno in {errno.EACCES, errno.EAGAIN, errno.EDEADLK}:
                raise AlreadyRunning("WATCHER ALREADY RUNNING: role lock held") from error
            raise
        except BaseException:
            self.__exit__(None, None, None)
            raise

    def __exit__(self, *_):
        if self.file is None:
            return
        try:
            if self.owns_marker:
                self.file.seek(0)
                self.file.truncate()  # release only our temporary PID marker; keep file
                self.file.flush()
            if self.locked:
                self.file.seek(0)
                if os.name == "nt":
                    import msvcrt
                    msvcrt.locking(self.file.fileno(), msvcrt.LK_UNLCK, 1)
                else:
                    import fcntl
                    fcntl.flock(self.file.fileno(), fcntl.LOCK_UN)
        finally:
            self.file.close()
            self.file = None


def switch_off(switch_dir):
    path = switch_dir / "lead-inbox.json"
    try:
        return json.loads(path.read_text(encoding="utf-8-sig")).get("enabled") is False
    except (OSError, ValueError, AttributeError):
        return False  # matches current Bash policy: missing/unreadable means on


def first_unread(inbox):
    ledger = inbox / LEDGER
    with ledger.open("a", encoding="utf-8"):
        pass  # create missing ledger without changing existing contents
    handled = ledger.read_text(encoding="utf-8-sig")
    for path in sorted(inbox.iterdir(), key=lambda item: item.name):
        if path.name.startswith(".") or path.name == LEDGER or not path.is_file():
            continue
        if path.name not in handled:  # retain the existing ledger's substring convention
            return path.name
    return None


def refresh_feed(root, role):
    if role == "lead-designer":
        try:
            subprocess.run(["node", str(root / "tools/lead-feed/write-lead-feed.mjs")],
                           cwd=root, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL,
                           check=False, timeout=30)
        except (OSError, subprocess.TimeoutExpired):
            pass  # optional feed failure does not hide an inbox message


def role_inbox(root, role):
    """Pin the resolved inbox to this exact role, not another mailbox."""
    mailboxes = (root / "docs/studio/mailboxes").resolve()
    inbox = root / "docs/studio/mailboxes" / role / "inbox"
    if not inbox.is_dir():
        raise ValueError("NO INBOX FOLDER: " + str(inbox))
    resolved = inbox.resolve()
    if resolved != mailboxes / role / "inbox":
        raise ValueError("INBOX ALIAS OUTSIDE REQUESTED ROLE: " + str(inbox))
    return resolved


def watch(root, role, lock_dir, switch_dir, interval=30, max_checks=None):  # Piero 2026-11-08 00:45 PT: 30 s is the default
    inbox = role_inbox(root, role)
    signature = posix_checksum(bash_root_name(root).encode("utf-8"))
    lock = lock_dir / f"khirho-claude-inbox-watch-{role}-{signature}.lock"
    with RoleLock(lock, role=role):
        checks = 0
        while True:
            checks += 1
            if not switch_off(switch_dir):
                refresh_feed(root, role)
                name = first_unread(inbox)
                if name:
                    refresh_feed(root, role)
                    print("NEW INBOX FILE: " + name, flush=True)
                    return 0
            if max_checks is not None and checks >= max_checks:
                return 3  # bounded check finished; no unread message
            time.sleep(interval)


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("role", nargs="?", default=os.getenv("KHIRHO_INBOX_ROLE"))
    parser.add_argument("--root", type=Path, default=Path(__file__).resolve().parents[1])
    parser.add_argument("--lock-dir", type=Path, default=Path(os.getenv("TEMP") or tempfile.gettempdir()))
    parser.add_argument("--switch-dir", type=Path)
    parser.add_argument("--interval", type=float, default=os.getenv("WATCH_SLEEP", "30"))
    parser.add_argument("--once", action="store_true")
    parser.add_argument("--max-checks", type=int, help="Finite checks for isolated tests")
    args = parser.parse_args(argv)
    try:
        role = role_name(args.role)
        if args.interval <= 0 or args.interval == float("inf") or args.interval != args.interval:
            raise ValueError("Interval must be a finite positive number")
        if args.max_checks is not None and args.max_checks < 1:
            raise ValueError("max-checks must be at least 1")
        root = args.root.resolve()
        switch_dir = args.switch_dir or Path(os.getenv("SWITCH_DIR") or root / "docs/studio/watchdog/switches")
        return watch(root, role, args.lock_dir, switch_dir, args.interval,
                     1 if args.once else args.max_checks)
    except AlreadyRunning as error:
        print(error, flush=True)
        return 0
    except (OSError, ValueError) as error:
        print(str(error), file=sys.stderr)
        return 2


if __name__ == "__main__":
    raise SystemExit(main())
