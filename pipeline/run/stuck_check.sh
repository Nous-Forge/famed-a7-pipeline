#!/usr/bin/env bash
# Run 6-special stuck check (owner 16:54): checks at 15, 20, 25, 30 min, stop at 35 (helper timeout 2100 s).
# Usage: stuck_check.sh JOB_DIR RESULT_PREFIX   (run beside the job; prints one line per mark; exits when the job ends)
d="$1"; p="$2"; t0=$(date +%s); last=0; lastsz=0
for m in 15 20 25 30; do
  while [ $(( $(date +%s) - t0 )) -lt $((m*60)) ]; do
    [ -f "$p.status" ] && { echo "STUCKCHECK $(basename "$d") ended before ${m} min: $(head -1 "$p.status")"; exit 0; }
    sleep 20
  done
  sz=$(stat -c %s "$p.events.jsonl" 2>/dev/null || echo 0)
  tok=$(grep -o '"output_tokens":[0-9]*' "$p.events.jsonl" 2>/dev/null | tail -1 | cut -d: -f2)
  state=$([ "$sz" -gt "$lastsz" ] && echo "runs on (log grew $((sz-lastsz)) B)" || echo "NO GROWTH")
  [ "$m" = 30 ] && state="$state; DECIDE: more time and why, or close and split"
  echo "STUCKCHECK $(basename "$d") ${m} min: $state; last output_tokens ${tok:-0}" | tee -a "$d/stuck.log"
  lastsz=$sz
done
echo "STUCKCHECK $(basename "$d") helper stops it at 35 min"
