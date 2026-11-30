"""One-line context meter for the reply footer.

Run:  python tools/ctx_footer.py [SESSION_ID]
Reads the newest assistant usage in the chat transcript and prints the
same line as ~/.claude/ctx_statusline.py (limit 193.5k, clear past it).
"""
import glob
import sys as _s
_s.stdout.reconfigure(encoding="utf-8")
import json
import os
import sys

BASE_K, PLAN = 86.0, 10
LIMIT_K = BASE_K + 1.25 * BASE_K / (0.1 * PLAN)


def transcript(sid):
    root = os.path.expanduser("~/.claude/projects")
    pat = f"*{sid}*.jsonl" if sid else "*.jsonl"
    files = glob.glob(os.path.join(root, "*", pat))
    return max(files, key=os.path.getmtime) if files else None


def usage_k(path):
    last, hist = None, []
    with open(path, encoding="utf-8") as f:
        for line in f:
            try:
                u = json.loads(line).get("message", {}).get("usage")
            except Exception:
                continue
            if isinstance(u, dict) and u.get("output_tokens") is not None:
                last = u
                hist.append(sum(u.get(k, 0) or 0 for k in
                                ("input_tokens", "cache_creation_input_tokens",
                                 "cache_read_input_tokens")) / 1000)
    if not last:
        return None, 10.0
    d = [b - a for a, b in zip(hist[-9:], hist[-8:]) if 0 < b - a < 60]
    return hist[-1], max(sum(d) / len(d) if d else 10.0, 8.0)


def span(color, text):
    return f'<span style="color:{color}">{text}</span>'


def main():
    p = transcript(sys.argv[1] if len(sys.argv) > 1 else "")
    ctx, g = usage_k(p) if p else (None, 10.0)
    if ctx is None:
        print("<i>ctx: n/a</i>")
        return
    left = LIMIT_K - ctx
    pct = 100 * ctx / LIMIT_K
    grey = "#b0b0b0"
    if left < 0:
        c, tail = "#b57bff", f"PAST LIMIT by {-left:.0f}k | 0 replies left | CLEAR NOW (CUP CLT)"
    else:
        c = "#4da3ff" if pct < 70 else "#ff5555"
        tail = f"{left:.0f}k left | ~{left / g:.0f} replies left"
    print("<i>" + span(c, f"ctx {ctx:.0f}k / {LIMIT_K:.0f}k ({pct:.0f}%)")
          + span(grey, " | " + tail) + "</i>")


main()
