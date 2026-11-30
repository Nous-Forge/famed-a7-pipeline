"""Paperclip stall sweep (read only). Studio Auditor [Terra].

Prints one line per stall in the Khi-Rho Paperclip company:
  STALE_LOCK  task held by a run that is not running or queued
  NO_RUN      todo/in_progress task with an assignee but no live run
  BLOCKED     task in blocked status
  REVIEW      task in in_review
  NO_OWNER    todo/in_progress task with no assignee
  AGENT_ERR   agent in error status
  BACKLOG_READY backlog task whose blockers are all done (or has none)
Ends with a SUMMARY line. Exit code 0 always. Changes nothing.
"""
import datetime
import json
import urllib.request

BASE = "http://127.0.0.1:3317/api"
COMPANY = "YOUR-COMPANY-ID"
LIVE = {"running", "queued"}
OPEN = {"todo", "in_progress", "in_review", "blocked", "backlog"}


def get(path):
    with urllib.request.urlopen(BASE + path, timeout=20) as f:
        return json.loads(f.read().decode())


def main():
    agents = {a["id"]: a for a in get(f"/companies/{COMPANY}/agents")}
    issues = get(f"/companies/{COMPANY}/issues")
    runs = get(f"/companies/{COMPANY}/heartbeat-runs?limit=200")
    run_by_id = {r["id"]: r for r in runs}
    live_by_agent = {}
    for r in runs:
        if r["status"] in LIVE:
            live_by_agent.setdefault(r["agentId"], []).append(r)
    by_id = {i["id"]: i for i in issues}
    name = lambda aid: agents.get(aid, {}).get("name", "-") if aid else "-"
    out = []

    for a in agents.values():
        if a.get("status") == "error":
            out.append(f"AGENT_ERR {a['name']} {a['id']}")

    now = datetime.datetime.now(datetime.timezone.utc)
    for r in runs:
        if r["status"] == "running" and r.get("startedAt"):
            age = now - datetime.datetime.fromisoformat(r["startedAt"].replace("Z", "+00:00"))
            if age.total_seconds() > 7200:
                out.append(f"LONG_RUN {name(r['agentId'])} run={r['id'][:8]} "
                           f"{int(age.total_seconds() // 3600)}h issue={(r.get('issueId') or '-')[:8]}")

    for i in sorted(issues, key=lambda x: int(x["identifier"].split("-")[1])):
        st, ident, aid = i["status"], i["identifier"], i.get("assigneeAgentId")
        if st not in OPEN:
            continue
        tag = f"{ident} {st} [{name(aid)}] {i['title'][:50]}"
        lock = i.get("executionRunId")
        if lock:
            r = run_by_id.get(lock)
            if r is None:
                try:
                    r = get(f"/heartbeat-runs/{lock}")
                except Exception:
                    r = {"status": "unknown"}
            if r.get("status") not in LIVE:
                out.append(f"STALE_LOCK {tag} run={lock[:8]}:{r.get('status')}")
                continue
        if st == "blocked":
            out.append(f"BLOCKED {tag}")
        elif st == "in_review":
            out.append(f"REVIEW {tag}")
        elif st in ("todo", "in_progress"):
            mine = [r for r in runs if r.get("issueId") == i["id"]
                    and r["status"] in LIVE | {"scheduled_retry"}]
            if not aid:
                out.append(f"NO_OWNER {tag}")
            elif any(r["status"] == "scheduled_retry" for r in mine) and not any(
                    r["status"] in LIVE for r in mine):
                out.append(f"STALE_LOCK {tag} held by scheduled_retry")
            elif not lock and not any(r["status"] in LIVE for r in mine):
                out.append(f"NO_RUN {tag}")
        elif st == "backlog":
            blockers = [b.get("id") if isinstance(b, dict) else b
                        for b in (i.get("blockedBy") or i.get("blockedByIssueIds") or [])]
            if all(by_id.get(b, {}).get("status") in ("done", "cancelled") for b in blockers):
                out.append(f"BACKLOG_READY {tag}")

    for line in out:
        print(line)
    counts = {}
    for i in issues:
        counts[i["status"]] = counts.get(i["status"], 0) + 1
    live = sum(len(v) for v in live_by_agent.values())
    print(f"SUMMARY stalls={len(out)} live_runs={live} " +
          " ".join(f"{k}={v}" for k, v in sorted(counts.items())))


if __name__ == "__main__":
    main()
