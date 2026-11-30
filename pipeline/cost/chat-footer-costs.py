# Copyright 2026 Piero L. S. Folly | Khi-Rho Studios | All rights reserved.
# Recomputes the Claude app footer "Chat" number for every Claude Code session from its own log
# (~/.claude/projects/<project>/<session>.jsonl): footer = new + write x 1.25 + re-read x 0.1 + out x 5,
# summed over every model call, including subagent calls logged under <session>/subagents/.
# Each call is counted once (logs repeat a message's usage across its content blocks; dedupe by message id).
# Usage: python -I tools/chat-footer-costs.py [OUT.json]
import json, os, sys, glob, re
HOME = os.path.expanduser('~')
ROOT = os.path.join(HOME, '.claude', 'projects')

def usage_of(files):
    seen = set(); t = {'new': 0, 'write': 0, 'read': 0, 'out': 0, 'calls': 0}; title = None; first = last = None; models = {}
    for f in files:
        for line in open(f, encoding='utf-8', errors='replace'):
            try: e = json.loads(line)
            except Exception: continue
            if e.get('type') == 'custom-title' or 'customTitle' in e: title = e.get('customTitle') or title
            m = e.get('message') or {}
            u = m.get('usage') if isinstance(m, dict) else None
            if not u: continue
            key = m.get('id') or e.get('uuid')
            if key in seen: continue
            seen.add(key)
            t['new'] += u.get('input_tokens', 0) or 0
            t['write'] += u.get('cache_creation_input_tokens', 0) or 0
            t['read'] += u.get('cache_read_input_tokens', 0) or 0
            t['out'] += u.get('output_tokens', 0) or 0
            t['calls'] += 1
            md = m.get('model') or 'unknown'; models[md] = models.get(md, 0) + 1
            ts = e.get('timestamp')
            if ts: first = min(first or ts, ts); last = max(last or ts, ts)
    t['footer_chat_tokens'] = round(t['new'] + t['write'] * 1.25 + t['read'] * 0.1 + t['out'] * 5)
    return t, title, first, last, models

rows = []
for proj in sorted(glob.glob(os.path.join(ROOT, '*'))):
    for f in sorted(glob.glob(os.path.join(proj, '*.jsonl'))):
        sid = os.path.basename(f)[:-6]
        subs = glob.glob(os.path.join(proj, sid, 'subagents', '*.jsonl')) + glob.glob(os.path.join(proj, sid, '**', 'agent-*.jsonl'), recursive=True)
        main_t, title, first, last, models = usage_of([f])
        sub_t, _, _, _, _ = usage_of(sorted(set(subs))) if subs else ({'footer_chat_tokens': 0, 'calls': 0}, None, None, None, None)
        if not main_t['calls']: continue
        rows.append({'project': os.path.basename(proj), 'session': sid, 'title': title, 'first_utc': first, 'last_utc': last, 'models': models,
                     'main': main_t, 'subagents_footer_tokens': sub_t['footer_chat_tokens'], 'subagent_calls': sub_t['calls']})
rows.sort(key=lambda r: r['last_utc'] or '', reverse=True)
out = sys.argv[1] if len(sys.argv) > 1 else None
if out: json.dump({'formula': 'new + write*1.25 + read*0.1 + out*5 (app footer math)', 'rows': rows}, open(out, 'w', encoding='utf-8', newline='\n'), indent=1)
for r in rows[:25]:
    print(f"{(r['title'] or '-')[:34]:34} {r['session'][:8]} last {str(r['last_utc'])[:16]} chat {r['main']['footer_chat_tokens']/1e6:8.1f}M  sub {r['subagents_footer_tokens']/1e6:7.1f}M  calls {r['main']['calls']}")
