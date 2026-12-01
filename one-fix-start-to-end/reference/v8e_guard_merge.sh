#!/bin/bash
echo "RETIRED (Run 5B G1 note 4): use v8e_guard_merge_g1.sh BRANCH NAME LANE WP"; exit 2
# Usage: v8e_guard_merge.sh BRANCH NAME LANE
# Night Run 5 step 0. Merge BRANCH into a scratch worktree from godot-v8e head, run guards 0-4,
# fast-forward godot-v8e only on pass. Exit 0 = merged, 1 = refused, 2 = setup fault.
# Rules: X:/FAMED/studio/v8e-chain/lane-paths.txt. Floor: floor.txt. Sign-off: signoff.txt. Auditor: audit-pass.txt.
# Fix 01:10 (Moon Director holds via MHS 01:06): approvals bind to the exact tip SHA
# ('PASS NAME SHA', 'SIGNOFF NAME SHA'); the merge uses that SHA, not the branch name;
# no forced checkout, no blind abort of an earlier state, no helper from a session folder.
# Any conflict = refuse (the lane rebases). Scratch must be clean, or setup fault (exit 2).
BR=$1; N=$2; LANE=$3
[ -n "$BR" ] && [ -n "$N" ] && [ -n "$LANE" ] || { echo "usage: BRANCH NAME LANE"; exit 2; }
TGT=godot-v8e
WT=X:/FAMED_worktrees/$TGT
SCR=X:/FAMED_worktrees/$TGT-scratch
OUT=X:/FAMED/studio/v8e-chain
RULES=$OUT/lane-paths.txt
GODOT=C:/Tools/godot/4.5.1/4.5.1-retained/bin/Godot_v4.5.1-stable_win64_console.exe
SIZECAP=1500
refuse() { echo "$N REFUSED ($1); $TGT untouched at $base" >> $OUT/status.txt; echo "REFUSED: $1"; exit 1; }
cd $WT || exit 2
# guard 0: worktree holds godot-v8e, clean, descends from the v8D post-review tip bb5381d
[ "$(git rev-parse --abbrev-ref HEAD)" = "$TGT" ] || { echo "$WT is on $(git rev-parse --abbrev-ref HEAD), not $TGT"; exit 2; }
git diff --quiet HEAD -- . ':!*.uid' || { echo "$TGT has local edits"; exit 2; }
base=$(git rev-parse HEAD)
git merge-base --is-ancestor bb5381d $base || refuse "godot-v8e does not contain bb5381d"
case "$BR" in *v9*) refuse "branch name carries v9";; esac
# exact tip: resolve once, merge this SHA only
TIP=$(git rev-parse -q --verify "refs/heads/$BR^{commit}") || refuse "no local branch $BR"
tipok() { # file word: line 'WORD NAME SHA' where SHA (7-40 hex) is a prefix of TIP
  awk -v w="$2" -v n="$N" -v t="$TIP" '$1==w && $2==n && length($3)>=7 && $3 ~ /^[0-9a-f]+$/ && index(t,$3)==1 {ok=1} END {exit !ok}' "$1" 2>/dev/null; }
# guard 0b (Auditor 22:14 row 6): refuse a branch that has a v9, v9a or v9b tip as ancestor
for t in godot-v9 godot-v9a godot-v9b; do tip=$(git rev-parse -q --verify "refs/heads/$t") || continue; git merge-base --is-ancestor $tip $TIP && refuse "branch has $t tip as ancestor"; done
# guard 1: Auditor PASS line for this exact tip
tipok $OUT/audit-pass.txt PASS || refuse "no 'PASS $N ${TIP:0:7}' in $OUT/audit-pass.txt"
floor=$(grep -a " MERGED " $OUT/status.txt 2>/dev/null | tail -1 | awk '{print $NF}')
[ -n "$floor" ] || floor=$(grep -o '^FLOOR [0-9]*' $OUT/floor.txt | awk '{print $2}')
[ -n "$floor" ] || { echo "no suite floor in $OUT/floor.txt"; exit 2; }
if [ ! -d $SCR ]; then git worktree add -q -B $TGT-scratch $SCR $base || exit 2; fi
cd $SCR || exit 2
# scratch must be clean, no merge in progress; nothing is forced or discarded
[ -e "$(git rev-parse --git-path MERGE_HEAD)" ] && { echo "$SCR has a merge in progress; clear it by hand"; exit 2; }
[ -z "$(git status --porcelain -- . ':!*.uid')" ] || { echo "$SCR has local edits or untracked files"; exit 2; }
git checkout -q -B $TGT-scratch $base || { echo "scratch checkout failed"; exit 2; }
git merge --no-ff $TIP -m "Merge $N ${TIP:0:7}" > $OUT/$N-merge.txt 2>&1
if [ -e "$(git rev-parse --git-path MERGE_HEAD)" ]; then
  cf=$(git diff --name-only --diff-filter=U | tr '
' ' ')
  git merge --abort  # abort only the merge this run started
  refuse "conflict $cf(lane rebases on godot-v8e)"
fi
[ "$(git rev-parse HEAD^2 2>/dev/null)" = "$TIP" ] || refuse "merge did not record tip $TIP"
M=$(git rev-parse HEAD)
[ "$(git rev-parse $M^1)" = "$base" ] || refuse "merge parent is not $base"
# guard 1b (Auditor 22:14 row 6): no v9 name in added lines, new paths or commit subjects
V9RE='(^|[^A-Za-z0-9])v9[ab]?([^0-9A-Za-z]|$)'
v9hit=$( { git diff -U0 $base..HEAD | grep -a '^+' | grep -av '^+++'; git diff --name-only --diff-filter=A $base..HEAD; git log --format=%s $base..HEAD; } | grep -aiE "$V9RE" | head -3)
[ -z "$v9hit" ] || refuse "v9 name found: $(echo $v9hit | cut -c1-200)"
# guard 2: lane file owners (no judgment)
other=""; needsign=""
for f in $(git diff --name-only $base..HEAD); do
  owner=$(awk -v f="$f" '$1=="OWN" && index(f,$3)==1 {print $2; exit}' $RULES)
  if [ -n "$owner" ]; then [ "$owner" = "$LANE" ] || other="$other $f(L$owner)"; continue; fi
  if awk -v f="$f" '$1=="SHARED" && index(f,$2)==1 {found=1} END {exit !found}' $RULES; then needsign="$needsign $f"; continue; fi
  case "$f" in
    game/godot/scripts/v8e/L${LANE}_*|game/godot/tests/v8e_L${LANE}_*) continue;;
    game/godot/*) git cat-file -e $base:"$f" 2>/dev/null && needsign="$needsign $f";;
  esac
done
[ -z "$other" ] || refuse "files owned by another lane:$other"
if [ -n "$needsign" ] && ! tipok $OUT/signoff.txt SIGNOFF; then refuse "shared or unowned files without 'SIGNOFF $N ${TIP:0:7}':$needsign"; fi
# guard 3: size cap on script lines (tests and art not counted)
size=$(git diff --numstat $base..HEAD -- game/godot/scripts | awk '{a+=$1+$2} END {print a+0}')
[ "$size" -le "$SIZECAP" ] || refuse "script diff $size lines > cap $SIZECAP; split the lane"
# guard 4: full suite, 0 fail, passed >= floor (re-import when assets change)
if [ ! -d game/godot/.godot ] || git diff --name-only $base..HEAD -- game/godot | grep -qiE '\.(png|jpg|jpeg|webp|svg|wav|ogg|mp3|ttf|otf|tscn|tres|import)$'; then (cd game/godot && $GODOT --headless --path . --import > $OUT/$N-import.log 2>&1); fi
(cd game/godot && $GODOT --headless --path . -s tests/run_tests.gd > $OUT/$N-suite.log 2>&1)
res=$(grep -a 'RESULT {' $OUT/$N-suite.log)
echo "$N $(git rev-parse --short HEAD) $res" >> $OUT/status.txt
echo "$res" | grep -q '"failed":0,' || refuse "suite failed"
pass=$(echo "$res" | grep -o '"passed":[0-9]*' | grep -o '[0-9]*')
[ -n "$pass" ] && [ "$pass" -ge "$floor" ] || refuse "passed $pass < floor $floor"
[ "$(git rev-parse refs/heads/$BR)" = "$TIP" ] || refuse "branch $BR moved during the run"
cd $WT && [ "$(git rev-parse HEAD)" = "$base" ] || refuse "$TGT moved during the run"
git merge --ff-only $M -q || refuse "fast-forward failed"
echo "$N MERGED $(git rev-parse --short HEAD) passed $pass" >> $OUT/status.txt
