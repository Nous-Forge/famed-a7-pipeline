#!/bin/sh
# Usage: sh tools/check-handoff-form.sh HANDOFF-FILE
# Checks the handoff form (owner order 2026-11-19 12:32). Exit 0 = PASS, 1 = FAIL.
f="$1"
[ -f "$f" ] || { echo "FAIL: file not found: $f"; exit 1; }
bad=0
grep -q '▓' "$f" || { echo "FAIL: no ▓ progress bar"; bad=1; }
grep -q -e '🟢' -e '🟡' -e '🔴' -e '⚪' "$f" || { echo "FAIL: no color light (🟢 🟡 🔴 ⚪)"; bad=1; }
grep -q -i 'Status board' "$f" || { echo "FAIL: no 'Status board' title"; bad=1; }
grep -q 'MUST-KEEP' "$f" || { echo "FAIL: no MUST-KEEP section"; bad=1; }
grep -q 'HANDOFF-TEMPLATE' "$f" || { echo "FAIL: no link to HANDOFF-TEMPLATE.md"; bad=1; }
# Step 0 (owner 2026-11-23 01:10 "bulletproof thing"): cron block in the first 25 lines, with CronList and CronCreate.
head -n 25 "$f" | grep -q 'STEP 0 CRONS' || { echo "FAIL: no 'STEP 0 CRONS' block in the first 25 lines (crons go on top)"; bad=1; }
head -n 25 "$f" | grep -q 'CronList' || { echo "FAIL: STEP 0 block lacks CronList"; bad=1; }
head -n 25 "$f" | grep -q 'CronCreate' || { echo "FAIL: STEP 0 block lacks CronCreate"; bad=1; }
# Size and archive (owner order 2026-11-23 13:02): a live handoff stays short. Old rows go to the archive.
bytes=$(wc -c < "$f" | tr -d ' ')
[ "$bytes" -le 10000 ] || { echo "FAIL: $bytes bytes, limit 10000 (owner 2026-11-23 13:26, Auditor caps 13:28). Move finished rows, old update logs and old owner asks to the archive: python -I tools/studio-handoff/archive_handoff.py --role ROLE --apply, then cut what is still old"; bad=1; }
dp=$(awk '/^## .*Done past/{s=1;next} /^## /{s=0} s && /^\|/{n++} END{print (n>2)?n-2:0}' "$f")
[ "$dp" -le 10 ] || { echo "FAIL: Done past has $dp rows, limit 10 (run archive_handoff.py --role ROLE --apply)"; bad=1; }
# Concise (owner order 2026-11-23 13:16): a file under the size limit can still be a wall of text. Cap each line and the MUST-KEEP block.
long=$(tail -n +26 "$f" | awk 'length($0)>600{n++} END{print n+0}')
[ "$long" -eq 0 ] || { echo "FAIL: $long line(s) over 600 characters after line 25. Split the line, cut it to what the next chat must do, move history to the archive snapshot"; bad=1; }
mk=$(awk '/^## .*MUST-KEEP/{s=1;next} /^## /{s=0} s{n+=length($0)+1} END{print n+0}' "$f")
[ "$mk" -le 4000 ] || { echo "FAIL: MUST-KEEP block is $mk characters, limit 4000. Link the rule files; never copy a rule text into the handoff"; bad=1; }
# One section must not swallow the file (owner order 2026-11-23 13:27): every section except STEP 0 and MUST-KEEP stays under 2500 characters.
big=$(awk '/^## /{if(h!="" && h !~ /STEP 0/ && h !~ /MUST-KEEP/ && n>2500){print substr(h,1,40) " (" n ")"}; h=$0; n=0} {n+=length($0)+1} END{if(h!="" && h !~ /STEP 0/ && h !~ /MUST-KEEP/ && n>2500)print substr(h,1,40) " (" n ")"}' "$f")
[ -z "$big" ] || { echo "FAIL: section over 2500 characters: $big. Keep only what the next chat must do; history goes to the archive snapshot"; bad=1; }
# Size guard (owner order 2026-11-23 13:26, Auditor caps 13:28): "trimmed" must mean small, not only smaller.
dt=$(awk '/^## .*Done today/{s=1;next} /^## /{s=0} s && /^- /{n++} END{print n+0}' "$f")
[ "$dt" -le 5 ] || { echo "FAIL: Done today has $dt lines, limit 5. Move the older lines to the log file"; bad=1; }
full=$(awk '/^## .*Status board/{s=1;next} /^## /{s=0} s && /^\|/ && /100%/{n++} END{print n+0}' "$f")
[ "$full" -eq 0 ] || { echo "FAIL: $full row(s) at 100% on the status board. A finished job goes to Done past or the log"; bad=1; }
s0=$(awk '/^## .*STEP 0/{s=1;next} /^## /{s=0} s{n+=length($0)+1} END{print n+0}' "$f")
[ "$s0" -le 1500 ] || { echo "FAIL: STEP 0 block is $s0 characters, limit 1500. Put each cron prompt in a notes file; the handoff holds the path and the schedule"; bad=1; }
s0l=$(awk '/^## .*STEP 0/{s=1;next} /^## /{s=0} s && length($0)>400{n++} END{print n+0}' "$f")
[ "$s0l" -eq 0 ] || { echo "FAIL: $s0l line(s) over 400 characters in STEP 0: a cron prompt written inline. Put it in a notes file"; bad=1; }
if awk '/^## .*STEP 0/{s=1;next} /^## /{s=0} s' "$f" | grep -q '[0-9*] [0-9*/,-]* \* \* '; then
  awk '/^## .*STEP 0/{s=1;next} /^## /{s=0} s' "$f" | grep -q '\.md' || { echo "FAIL: STEP 0 has a cron schedule but no path to a prompt notes file (.md)"; bad=1; }
fi
closed=$(awk '/^## .*[Oo]wner asks/{s=1;next} /^## /{s=0} s && /^- / && /\((done|closed)/{n++} END{print n+0}' "$f")
[ "$closed" -eq 0 ] || { echo "FAIL: $closed closed owner ask(s) in the handoff. Move them to the asks file in the same turn; open asks stay in full words"; bad=1; }
# MUST-KEEP shape (Auditor fault 2026-11-23 13:45): at most 13 numbered lines, none over 200 characters.
mkn=$(awk '/^## .*MUST-KEEP/{s=1;next} /^## /{s=0} s && /^[0-9]+\. /{n++} END{print n+0}' "$f")
[ "$mkn" -le 13 ] || { echo "FAIL: MUST-KEEP has $mkn numbered lines, limit 13. Link the rule files; cut the rest"; bad=1; }
mkl=$(awk '/^## .*MUST-KEEP/{s=1;next} /^## /{s=0} s && /^[0-9]+\. / && length($0)>200{n++} END{print n+0}' "$f")
[ "$mkl" -eq 0 ] || { echo "FAIL: $mkl MUST-KEEP line(s) over 200 characters. Shorten each to one fact"; bad=1; }
# Time row (Auditor fault 2026-11-23 13:45): the Time row must be within 30 min of the PC clock.
tr_=$(grep -m1 -E '^\| *[^|]*Time *\|' "$f" | grep -o '20[0-9][0-9]-[0-9][0-9]-[0-9][0-9] [0-9][0-9]:[0-9][0-9]' | head -n 1)
if [ -n "$tr_" ]; then
  t2=$(TZ=PST8PDT,M3.2.0,M11.1.0 date -d "$tr_" +%s 2>/dev/null)
  if [ -n "$t2" ]; then d2=$(( ($(date +%s) - t2) / 60 ))
    [ "$d2" -le 30 ] || { echo "FAIL: Time row $tr_ is $d2 min old (limit 30). Run sh tools/now.sh and update the Time row and the board rows"; bad=1; }
  fi
fi
# The stamp carries the byte count; a file that grew after its stamp fails. trim-stamp.sh sets HANDOFF_SKIP_STAMP=1 for its own pre-check.
sb=$(head -n 1 "$f" | grep -o 'LAST TRIM [^·]*, [0-9]* bytes' | grep -o '[0-9]* bytes$' | tr -dc '0-9')
if [ -n "$sb" ] && [ -z "$HANDOFF_SKIP_STAMP" ]; then g=$(( bytes - sb ))
  [ "$g" -le 300 ] || { echo "FAIL: the trim stamp says $sb bytes, the file is $bytes bytes: it grew $g bytes after the stamp. Trim again and run sh tools/trim-stamp.sh ROLE FILE"; bad=1; }
fi
# Time control (owner order 2026-11-23 13:10): the time in the title line must be within 15 min of the PC clock (tools/now.sh).
ts=$(head -n 1 "$f" | grep -o '20[0-9][0-9]-[0-9][0-9]-[0-9][0-9] [0-9][0-9]:[0-9][0-9]' | head -n 1)
if [ -z "$ts" ]; then echo "FAIL: no 'YYYY-MM-DD HH:MM PT' time in the title line (first line); run sh tools/now.sh"; bad=1; else
  t1=$(TZ=PST8PDT,M3.2.0,M11.1.0 date -d "$ts" +%s 2>/dev/null); t0=$(date +%s)
  if [ -n "$t1" ]; then d=$(( (t0 - t1) / 60 ))
    [ "$d" -ge -3 ] || { echo "FAIL: title time $ts is $(( -d )) min AHEAD of the PC clock: a guessed time. Run sh tools/now.sh and write that time"; bad=1; }
    [ "$d" -le 60 ] || echo "NOTE: title time $ts is $d min old; update the handoff if anything changed"
  fi
fi
# Trim stamp (owner order 2026-11-23 13:20): a " · LAST TRIM <time>" stamp must match a line in docs/studio/handoff-trim-log.tsv written by tools/trim-stamp.sh.
tt=$(head -n 1 "$f" | grep -o 'LAST TRIM 20[0-9][0-9]-[0-9][0-9]-[0-9][0-9] [0-9][0-9]:[0-9][0-9] PT' | sed 's/LAST TRIM //')
if [ -n "$tt" ]; then
  top=$(git -C "$(dirname "$f")" rev-parse --show-toplevel 2>/dev/null)
  grep -q -F "$tt" "$top/docs/studio/handoff-trim-log.tsv" 2>/dev/null || { echo "FAIL: TRIM NOT VERIFIED: stamp '$tt' has no line in docs/studio/handoff-trim-log.tsv. Run sh tools/trim-handoffs.sh ROLE, trim, then sh tools/trim-stamp.sh ROLE FILE"; bad=1; }
else echo "NOTE: no LAST TRIM stamp in the title (never trimmed, or not stamped)"; fi
if [ "$bad" = 0 ]; then echo "PASS: $f"; exit 0; fi
echo "FAIL: copy docs/studio/rules/HANDOFF-TEMPLATE.md and fill it in"
exit 1
