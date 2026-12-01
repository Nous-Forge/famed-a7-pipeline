"""Merge queue: bring each studio branch into local main when it merges clean; tell the owner when it does not.

Piero 2026-11-08 09:45 PT (Auditor chat): decide commit, push and merge, then "put in place a system that
allows them to do this with autonomy", so the agents stop coming back for each merge.

The decision (Studio Auditor, Piero's voice, 09:44 PT):
  COMMIT  every chat commits its own paths at each task end (git commit -m ... -- PATHS), on its own branch;
          chats that work in the main checkout commit on main.
  SYNC    a branch chat merges main INTO its own branch at each CUP (in its own worktree) and solves its
          own conflicts there. It never writes another worktree or main.
  MERGE   this script, run by the Studio Manager in the main checkout once per cycle, merges each branch
          that merges clean (no conflict) into local main with --no-ff. A conflict is never solved here:
          the script writes one file to the owner's inbox ("merge main into your branch").
  PUSH    Claude chats never push (Piero's rule list, CLAUDE.md, locked). The Studio Director (Codex)
          pushes main when it wakes. A push is not needed for work: local main is the shared copy.

Safety: no force, no reset, no rebase, no delete, no stash. It stops when the main checkout is not on
main, has staged changes, or a merge is already in progress; it aborts a merge that stops for any reason.
Use:  python -I -B tools/git-flow/merge_queue.py            (report only)
      python -I -B tools/git-flow/merge_queue.py --apply    (merge clean branches, notify the others)
"""
import argparse
import subprocess
import sys
from datetime import datetime, timedelta, timezone
from pathlib import Path

PT = timezone(timedelta(hours=-8))
# Branch -> owner inbox. A branch not in this map is reported only.
OWNERS = {
    'claude/context-ee5a87': 'web-designer',
    'claude/khirho-local-env-setup-d77745': 'lead-eng',
    'claude/setup-claude-codex-plugin-a8f9f6': 'studio-runner',
    'claude/studio-auditor-role-a8a53e': 'studio-auditor',
}


def git(root, *args, check=False):
    p = subprocess.run(['git', '-C', str(root)] + list(args), capture_output=True, text=True,
                       encoding='utf-8', errors='replace')
    if check and p.returncode != 0:
        raise RuntimeError('git %s: %s' % (' '.join(args), p.stderr.strip()))
    return p


def default_root():
    root = Path(__file__).resolve().parents[2]
    if root.parent.name == 'worktrees' and root.parent.parent.name == '.claude':
        root = root.parent.parent.parent
    return root


def main_ready(root):
    """Why the main checkout cannot take a merge now, or '' when it can."""
    if git(root, 'rev-parse', '--abbrev-ref', 'HEAD').stdout.strip() != 'main':
        return 'main checkout is not on main'
    if git(root, 'diff', '--cached', '--quiet').returncode != 0:
        return 'main checkout has staged changes (another chat is committing)'
    gd = Path(git(root, 'rev-parse', '--git-dir').stdout.strip())
    gd = gd if gd.is_absolute() else root / gd
    if (gd / 'MERGE_HEAD').exists():
        return 'a merge is already in progress'
    return ''


def check_branch(root, branch):
    ahead = int(git(root, 'rev-list', '--count', 'main..' + branch).stdout.strip() or 0)
    if ahead == 0:
        return ahead, 'in main', []
    p = git(root, 'merge-tree', '--write-tree', '--name-only', 'main', branch)
    lines = p.stdout.splitlines()
    if p.returncode == 0:
        return ahead, 'clean', []
    files = [l for l in lines[1:] if l and not l.startswith(('Auto-merging', 'CONFLICT', 'warning'))]
    return ahead, 'conflict', files


def dirty_overlap(root, branch):
    """Files that the merge would change and that are modified, uncommitted, in the main checkout."""
    changed = set(git(root, "diff", "--name-only", "main..." + branch).stdout.splitlines())
    dirty = set(git(root, "diff", "--name-only").stdout.splitlines())
    # Manager 09:56 PT: git refuses a merge that would overwrite an untracked live file (day logs).
    # Manager 09:59 PT: a path list on the command line is too long on Windows; list all untracked files once.
    untracked = set(git(root, 'ls-files', '--others', '--exclude-standard').stdout.splitlines())
    return sorted((changed & dirty) | (changed & untracked))


def notify(root, owner, branch, files):
    inbox = root / 'docs' / 'studio' / 'mailboxes' / owner / 'inbox'
    if not inbox.is_dir():
        return None
    now = datetime.now(PT)
    path = inbox / ('%s_merge-queue_%s-%s.txt' % (now.strftime('%Y-%m-%d'), owner, now.strftime('%H%M%S')))
    if path.exists():
        return None
    path.write_text(
        'TO: %s\nFROM: merge-queue (Studio Auditor system, run by the Studio Manager)\nNOTIFY: QUESTION\n'
        'Time: %s PT\n\nYour branch %s does not merge clean into main. Conflicts:\n%s\n'
        'Do this yourself, in your own worktree: git merge main, solve these files, keep both sides where both\n'
        'are real work, run your tests, commit. The next merge-queue run merges your branch. No push.\n'
        % (owner, now.strftime('%Y-%m-%d %H:%M'), branch, '\n'.join('  ' + f for f in files[:40])),
        encoding='utf-8', newline='\n')
    return path.name


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument('--root', type=Path, default=default_root())
    ap.add_argument('--apply', action='store_true')
    a = ap.parse_args(argv)
    root = a.root
    branches = [b for b in git(root, 'for-each-ref', '--format=%(refname:short)', 'refs/heads/claude/').stdout.split()]
    why = main_ready(root) if a.apply else ''
    print('| Branch | Ahead of main | State | Action |')
    print('|---|---|---|---|')
    for b in branches:
        ahead, state, files = check_branch(root, b)
        owner = OWNERS.get(b)
        action = '-'
        if state == 'clean' and a.apply and owner:
            overlap = dirty_overlap(root, b)
            if why:
                action = 'skipped: ' + why
            elif overlap:
                action = 'skipped: uncommitted main files ' + ', '.join(overlap[:3])
            else:
                msg = 'Merge queue: %s into main (clean, %d commits; Auditor git rule, Piero 09:45 PT)' % (b, ahead)
                p = git(root, 'merge', '--no-ff', '--no-edit', '-m', msg, b)
                if p.returncode == 0:
                    action = 'merged ' + git(root, 'rev-parse', '--short', 'HEAD').stdout.strip()
                else:
                    git(root, 'merge', '--abort')
                    action = 'merge stopped, aborted: ' + (p.stderr or p.stdout).strip().splitlines()[-1][:80]
                why = main_ready(root)
        elif state == 'conflict' and a.apply and owner:
            name = notify(root, owner, b, files)
            action = 'owner told: ' + name if name else 'owner inbox missing'
        elif not owner and state != 'in main':
            action = 'no owner in map: report only'
        print('| %s | %d | %s%s | %s |' % (b, ahead, state, (' (%d files)' % len(files)) if files else '', action))
    return 0


if __name__ == '__main__':
    sys.exit(main())
