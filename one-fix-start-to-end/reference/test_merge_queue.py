"""Isolated tests for merge_queue.py (Director faults F1-F4, 2026-11-08). Each test builds its own scratch repo."""
import io
import json
import subprocess
import sys
import tempfile
import unittest
from contextlib import redirect_stdout
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import merge_queue as mq  # noqa: E402


def g(root, *a):
    return subprocess.run(['git', '-C', str(root)] + list(a), capture_output=True, text=True, check=True).stdout.strip()


class MergeQueueTest(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.r = Path(self.tmp.name)
        g(self.r, 'init', '-q', '-b', 'main')
        g(self.r, 'config', 'user.email', 't@t'); g(self.r, 'config', 'user.name', 't')
        g(self.r, 'config', 'core.autocrlf', 'false')
        (self.r / 'tools').mkdir(); (self.r / 'tools' / 'a.py').write_text('a\n')
        (self.r / 'log.jsonl').write_text('{"id": 1}\n')
        g(self.r, 'add', '-A'); g(self.r, 'commit', '-qm', 'base')

    def tearDown(self):
        self.tmp.cleanup()

    def branch(self, name, edit):
        g(self.r, 'checkout', '-qb', name)
        edit(self.r)
        g(self.r, 'add', '-A'); g(self.r, 'commit', '-qm', name)
        tip = g(self.r, 'rev-parse', 'HEAD')
        g(self.r, 'checkout', '-q', 'main')
        return tip

    def plan(self, entries):
        p = self.r / 'plan.json'
        p.write_text(json.dumps({'approved_by': 'test', 'main_oid': g(self.r, 'rev-parse', 'HEAD'),
                                 'branches': entries}))
        return p

    def run_mq(self, *args):
        buf = io.StringIO()
        with redirect_stdout(buf):
            code = mq.main(['--root', str(self.r)] + list(args))
        return code, buf.getvalue()

    def test_apply_without_plan_stops(self):  # F1
        code, out = self.run_mq('--apply')
        self.assertEqual(code, 2)
        self.assertIn('--plan', out)

    def test_planned_clean_branch_merges(self):  # F1 happy path
        tip = self.branch('claude/x', lambda r: (r / 'tools' / 'b.py').write_text('b\n'))
        code, out = self.run_mq('--apply', '--plan', str(self.plan([{'branch': 'claude/x', 'tip_oid': tip, 'allowed_paths': ['tools/']}])))
        self.assertEqual(code, 0, out)
        self.assertIn('merged', out)
        self.assertTrue((self.r / 'tools' / 'b.py').exists())

    def test_path_outside_plan_refused(self):  # F1
        tip = self.branch('claude/x', lambda r: (r / 'other.txt').write_text('x\n'))
        code, out = self.run_mq('--apply', '--plan', str(self.plan([{'branch': 'claude/x', 'tip_oid': tip, 'allowed_paths': ['tools/']}])))
        self.assertIn('refused: path outside plan: other.txt', out)
        self.assertFalse((self.r / 'other.txt').exists())

    def test_deletion_refused(self):  # F1
        tip = self.branch('claude/x', lambda r: g(r, 'rm', '-q', 'tools/a.py'))
        code, out = self.run_mq('--apply', '--plan', str(self.plan([{'branch': 'claude/x', 'tip_oid': tip, 'allowed_paths': ['tools/']}])))
        self.assertIn('refused: deletes tools/a.py', out)
        self.assertTrue((self.r / 'tools' / 'a.py').exists())

    def test_moved_tip_refused(self):  # F2
        old = self.branch('claude/x', lambda r: (r / 'tools' / 'b.py').write_text('b\n'))
        g(self.r, 'checkout', '-q', 'claude/x'); (self.r / 'tools' / 'c.py').write_text('c\n')
        g(self.r, 'add', '-A'); g(self.r, 'commit', '-qm', 'more'); g(self.r, 'checkout', '-q', 'main')
        code, out = self.run_mq('--apply', '--plan', str(self.plan([{'branch': 'claude/x', 'tip_oid': old, 'allowed_paths': ['tools/']}])))
        self.assertIn('refused: branch tip moved from the plan', out)

    def test_main_moved_stops(self):  # F2
        tip = self.branch('claude/x', lambda r: (r / 'tools' / 'b.py').write_text('b\n'))
        p = self.plan([{'branch': 'claude/x', 'tip_oid': tip, 'allowed_paths': ['tools/']}])
        (self.r / 'tools' / 'm.py').write_text('m\n'); g(self.r, 'add', '-A'); g(self.r, 'commit', '-qm', 'main moves')
        code, out = self.run_mq('--apply', '--plan', str(p))
        self.assertEqual(code, 2)
        self.assertIn('main moved', out)

    def test_conflict_merge_stops_without_abort(self):  # F3
        tip = self.branch('claude/x', lambda r: (r / 'tools' / 'a.py').write_text('branch\n'))
        p = self.plan([{'branch': 'claude/x', 'tip_oid': tip, 'allowed_paths': ['tools/']}])
        # make main conflict but keep the plan main_oid current
        (self.r / 'tools' / 'a.py').write_text('main\n'); g(self.r, 'add', '-A'); g(self.r, 'commit', '-qm', 'main edit')
        data = json.loads(p.read_text()); data['main_oid'] = g(self.r, 'rev-parse', 'HEAD'); p.write_text(json.dumps(data))
        # check_branch reports a conflict, so the planned merge is not tried: owner is told, nothing merges
        code, out = self.run_mq('--apply', '--plan', str(p))
        self.assertEqual(code, 0)
        self.assertIn('conflict', out)
        self.assertEqual((self.r / 'tools' / 'a.py').read_text(), 'main\n')

    def test_jsonl_duplicate_id_stops_uncommitted(self):  # F4
        tip = self.branch('claude/x', lambda r: (r / 'log.jsonl').write_text('{"id": 1}\n{"id": 1}\n'))
        head = g(self.r, 'rev-parse', 'HEAD')
        code, out = self.run_mq('--apply', '--plan', str(self.plan([{'branch': 'claude/x', 'tip_oid': tip, 'allowed_paths': ['log.jsonl']}])))
        self.assertEqual(code, 4, out)
        self.assertIn('repeats id 1', out)
        self.assertEqual(g(self.r, 'rev-parse', 'HEAD'), head)  # not committed
        gd = Path(g(self.r, 'rev-parse', '--absolute-git-dir'))
        self.assertTrue((gd / 'MERGE_HEAD').exists())  # merge state kept for the owner, no abort

    def test_report_only_changes_nothing(self):
        self.branch('claude/x', lambda r: (r / 'tools' / 'b.py').write_text('b\n'))
        head = g(self.r, 'rev-parse', 'HEAD')
        code, out = self.run_mq()
        self.assertEqual(code, 0)
        self.assertEqual(g(self.r, 'rev-parse', 'HEAD'), head)


if __name__ == '__main__':
    unittest.main()
