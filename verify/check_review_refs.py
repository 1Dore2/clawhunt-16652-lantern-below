#!/usr/bin/env python3
"""check_review_refs.py - check reviews.jsonl / bugs.jsonl references.

Usage:
    python verify/check_review_refs.py review/ project/

Every record must name a `commit` that exists in this repository's git history
and a `scene_id` that exists in project/scenes/. Review records also carry
`trajectory_id` + `frame` / `t_ms`, checked against
trajectory/<id>/state.jsonl (frame, t_ms and snapshot scene_id). """
import json
import os
import subprocess
import sys


def repo_root():
    return os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def scene_ids(project_dir):
    d = os.path.join(project_dir, "scenes")
    out = set()
    if os.path.isdir(d):
        for n in os.listdir(d):
            if n.endswith(".tscn"):
                out.add(n[:-5])
    return out


def git_has(root, commit):
    if not commit:
        return False
    try:
        r = subprocess.run(["git", "-C", root, "cat-file", "-e", str(commit) + "^{commit}"],
                           capture_output=True)
        return r.returncode == 0
    except Exception:
        return None


def scene_at_commit(root, commit, scene):
    """True when project/scenes/<scene>.tscn exists at that commit."""
    if not commit or not scene:
        return False
    try:
        r = subprocess.run(["git", "-C", root, "cat-file", "-e",
                            "%s:project/scenes/%s.tscn" % (commit, scene)],
                           capture_output=True)
        return r.returncode == 0
    except Exception:
        return False


def load_jsonl(path):
    out = []
    if not os.path.exists(path):
        return out
    with open(path, encoding="utf-8") as f:
        for i, line in enumerate(f, 1):
            line = line.strip()
            if not line:
                continue
            try:
                out.append(json.loads(line))
            except Exception as exc:
                print("WARN %s:%d not JSON: %s" % (path, i, exc))
    return out


def main():
    if len(sys.argv) < 3:
        print("usage: python verify/check_review_refs.py review/ project/")
        return 2
    review_dir, project_dir = sys.argv[1], sys.argv[2]
    root = repo_root()
    if not os.path.isdir(review_dir):
        review_dir = os.path.join(root, review_dir)
    if not os.path.isdir(project_dir):
        project_dir = os.path.join(root, project_dir)
    scenes = scene_ids(project_dir)
    reviews = load_jsonl(os.path.join(review_dir, "reviews.jsonl"))
    bugs = load_jsonl(os.path.join(review_dir, "bugs.jsonl"))
    errors = []
    total = 0
    traj_cache = {}

    def state_rows(tid):
        if tid not in traj_cache:
            path = os.path.join(root, "trajectory", tid, "state.jsonl")
            rows = []
            if os.path.isfile(path):
                with open(path, encoding="utf-8") as f:
                    for line in f:
                        if line.strip():
                            rows.append(json.loads(line))
            traj_cache[tid] = rows
        return traj_cache[tid]

    for rec in reviews:
        total += 1
        rid = rec.get("review_id", "?")
        if not git_has(root, rec.get("commit")):
            errors.append("%s: commit not found: %s" % (rid, rec.get("commit")))
        if rec.get("scene_id") not in scenes:
            errors.append("%s: scene_id not found: %s" % (rid, rec.get("scene_id")))
        if not scene_at_commit(root, rec.get("commit"), rec.get("scene_id")):
            errors.append("%s: scene file not present at commit %s" % (rid, rec.get("commit")))
        tid = rec.get("trajectory_id") or ""
        frame = rec.get("frame")
        if not tid:
            errors.append("%s: missing trajectory_id" % rid)
        else:
            rows = state_rows(tid)
            if not rows:
                errors.append("%s: trajectory not found: %s" % (rid, tid))
            elif not isinstance(frame, int) or isinstance(frame, bool) or frame < 0 or frame >= len(rows):
                errors.append("%s: frame out of range (%r, %d rows)" % (rid, frame, len(rows)))
            else:
                row = rows[frame]
                snap = row.get("snapshot", {})
                if row.get("frame") != frame:
                    errors.append("%s: state.jsonl frame mismatch (%r vs %r)" % (rid, row.get("frame"), frame))
                if row.get("t_ms") != rec.get("t_ms"):
                    errors.append("%s: t_ms mismatch (%r vs %r)" % (rid, row.get("t_ms"), rec.get("t_ms")))
                if snap.get("scene_id") != rec.get("scene_id"):
                    errors.append("%s: scene_id mismatch with snapshot (%r vs %r)" % (rid, snap.get("scene_id"), rec.get("scene_id")))
        print("%s commit=%s scene=%s traj=%s frame=%s %s" % (
            rid, rec.get("commit"), rec.get("scene_id"), tid, frame, "resolved"))

    for rec in bugs:
        total += 1
        bid = rec.get("bug_id", "?")
        if not git_has(root, rec.get("commit")):
            errors.append("%s: commit not found: %s" % (bid, rec.get("commit")))
        if rec.get("scene_id") not in scenes:
            errors.append("%s: scene_id not found: %s" % (bid, rec.get("scene_id")))
        if not scene_at_commit(root, rec.get("commit"), rec.get("scene_id")):
            errors.append("%s: scene file not present at commit %s" % (bid, rec.get("commit")))
        fc = rec.get("fix_commit") or ""
        if fc and not git_has(root, fc):
            errors.append("%s: fix_commit not found: %s" % (bid, fc))
        if fc and not scene_at_commit(root, fc, rec.get("scene_id")):
            errors.append("%s: scene file not present at fix_commit %s" % (bid, fc))
        print("%s commit=%s scene=%s fixed=%s %s" % (bid, rec.get("commit"), rec.get("scene_id"),
                                                     rec.get("fixed"), "resolved"))

    if errors:
        for e in errors[:30]:
            print("ERROR:", e)
        print("FAILED: %d issue(s)" % len(errors))
        return 1
    print("OK: %d records (%d reviews, %d bugs) - all commit/scene references resolved"
          % (total, len(reviews), len(bugs)))
    return 0


if __name__ == "__main__":
    sys.exit(main())
