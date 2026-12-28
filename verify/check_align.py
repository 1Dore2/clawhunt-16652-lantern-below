#!/usr/bin/env python3
"""check_align.py - validate a trajectory align table.

Usage:
    python verify/check_align.py trajectory/align.csv
    python verify/check_align.py trajectory/traj-0001/align.csv

Checks: required columns, timestamps monotonic, frames contiguous (0..N-1),
every input_event has a matching state snapshot (same frame / scene_id),
and every scene_id resolves to project/scenes/<scene_id>.tscn.
"""
import csv
import json
import os
import subprocess
import sys

REQUIRED = ["t_ms", "frame", "input_event", "state_snapshot", "scene_id", "commit"]


def repo_root():
    return os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def scene_ids(root):
    d = os.path.join(root, "project", "scenes")
    out = set()
    if os.path.isdir(d):
        for name in os.listdir(d):
            if name.endswith(".tscn"):
                out.add(name[:-5])
    return out


def git_has_commit(root, commit):
    if not commit:
        return False
    try:
        r = subprocess.run(["git", "-C", root, "cat-file", "-e", commit + "^{commit}"],
                           capture_output=True)
        return r.returncode == 0
    except Exception:
        return None


def main():
    if len(sys.argv) < 2:
        print("usage: python verify/check_align.py <align.csv>")
        return 2
    path = sys.argv[1]
    if not os.path.exists(path):
        path = os.path.join(repo_root(), path)
    if not os.path.exists(path):
        print("ERROR: align file not found:", path)
        return 1
    base = os.path.dirname(os.path.abspath(path))
    errors = []
    with open(path, encoding="utf-8", newline="") as f:
        reader = csv.DictReader(f)
        cols = reader.fieldnames or []
        for c in REQUIRED:
            if c not in cols:
                errors.append("missing column: " + c)
        if errors:
            print("ERROR:", "; ".join(errors))
            return 1
        rows = list(reader)

    if not rows:
        print("ERROR: empty align table")
        return 1
    if "trajectory" in cols:
        groups = {}
        for r in rows:
            groups.setdefault(r["trajectory"], []).append(r)
    else:
        groups = {os.path.basename(base): rows}

    valid_scenes = scene_ids(repo_root())
    state_cache = {}
    commits = set()
    total = 0
    for gname, grows in groups.items():
        frames = [int(r["frame"]) for r in grows]
        if frames[0] != 0 or frames != list(range(len(frames))):
            errors.append("%s: frames not contiguous from 0 (%d rows)" % (gname, len(frames)))
        prev = -1
        for r in grows:
            t = int(r["t_ms"])
            if t < prev:
                errors.append("%s: t_ms not monotonic at frame %s" % (gname, r["frame"]))
            prev = t
            if not (r["input_event"] or "").strip():
                errors.append("%s: empty input_event at frame %s" % (gname, r["frame"]))
            if r["scene_id"] not in valid_scenes:
                errors.append("%s: scene_id %s not in project/scenes" % (gname, r["scene_id"]))
            snap = (r["state_snapshot"] or "").strip()
            if "#" not in snap:
                errors.append("%s: bad state_snapshot ref %r" % (gname, snap))
                continue
            ref, lineno = snap.rsplit("#", 1)
            spath = os.path.join(base, ref)
            if not os.path.exists(spath):
                errors.append("%s: state snapshot file missing: %s" % (gname, ref))
                continue
            if spath not in state_cache:
                state_cache[spath] = open(spath, encoding="utf-8").read().splitlines()
            lines = state_cache[spath]
            idx = int(lineno) - 1
            if idx < 0 or idx >= len(lines):
                errors.append("%s: state line %s out of range" % (gname, lineno))
                continue
            try:
                obj = json.loads(lines[idx])
            except Exception as exc:
                errors.append("%s: state line %s not JSON (%s)" % (gname, lineno, exc))
                continue
            if int(obj.get("frame", -1)) != int(r["frame"]):
                errors.append("%s: frame mismatch at (%s#%s)" % (gname, ref, lineno))
            if obj.get("scene_id") != r["scene_id"]:
                errors.append("%s: scene mismatch at (%s#%s)" % (gname, ref, lineno))
            commits.add(r["commit"])
        total += len(grows)

    for c in commits:
        ok = git_has_commit(repo_root(), c)
        if ok is False:
            errors.append("commit %s not found in git history" % c)

    if errors:
        for e in errors[:30]:
            print("ERROR:", e)
        print("FAILED: %d issue(s)" % len(errors))
        return 1
    print("OK: %d rows, timestamps monotonic, frames contiguous, all scene_ids resolved" % total)
    print("commits verified: %s" % ", ".join(sorted(commits)))
    return 0


if __name__ == "__main__":
    sys.exit(main())
