#!/usr/bin/env python3
"""check_sources.py - check SOURCES.md against project/ assets.

Usage:
    python verify/check_sources.py SOURCES.md project/

The file must contain a "## 第三方素材" table whose rows look like:
    | name | license | path |
where `path` is relative to project/. Rows saying "（无）" mean no third-party
assets. Licenses must be in the allowlist (CC0, MIT, OFL, BSD, Apache-2.0).
Every file found under project/assets/ must be listed (or be a .gdignore).
"""
import os
import sys

ALLOWED = {"CC0", "MIT", "OFL-1.1", "BSD-2-Clause", "BSD-3-Clause", "Apache-2.0"}


def main():
    if len(sys.argv) < 3:
        print("usage: python verify/check_sources.py SOURCES.md project/")
        return 2
    sources_path, project_dir = sys.argv[1], sys.argv[2]
    if not os.path.exists(sources_path):
        print("ERROR: SOURCES.md not found:", sources_path)
        return 1
    text = open(sources_path, encoding="utf-8").read()
    lines = text.splitlines()
    in_section = False
    rows = []
    for line in lines:
        if line.strip().startswith("## "):
            in_section = "第三方素材" in line
            continue
        if in_section and line.strip().startswith("|"):
            parts = [p.strip() for p in line.strip().strip("|").split("|")]
            if not parts or parts[0].startswith("---") or parts[0] in ("名称", "name", "Name"):
                continue
            rows.append(parts)
    errors = []

    project_assets = os.path.join(project_dir, "assets")
    actual = []
    if os.path.isdir(project_assets):
        for dirpath, _dn, files in os.walk(project_assets):
            for f in files:
                rel = os.path.relpath(os.path.join(dirpath, f), project_dir).replace("\\", "/")
                actual.append(rel)

    if not rows or (len(rows) == 1 and ("无" in rows[0][0] or "none" in rows[0][0].lower())):
        listed_any = False
    else:
        listed_any = True
    listed = set()
    for parts in rows:
        if len(parts) < 3:
            continue
        if "无" in parts[0] or "none" in parts[0].lower():
            continue
        name, lic, path = parts[0], parts[1], parts[2]
        if lic not in ALLOWED:
            errors.append("license not in allowlist: %s (%s)" % (lic, name))
        full = os.path.join(project_dir, path)
        if not os.path.exists(full):
            errors.append("listed asset missing: %s" % path)
        listed.add(path.replace("\\", "/"))

    for rel in actual:
        if rel.endswith(".gdignore"):
            continue
        if rel not in listed:
            errors.append("asset not listed in SOURCES.md: %s" % rel)

    if "原创" not in text:
        errors.append("SOURCES.md missing 原创 section")
    if "AI" not in text and "训练" not in text:
        errors.append("SOURCES.md missing AI training grant section")

    if errors:
        for e in errors:
            print("ERROR:", e)
        print("FAILED: %d issue(s)" % len(errors))
        return 1
    print("OK: SOURCES.md valid - %d third-party rows, %d asset files checked"
          % (len(listed), len(actual)))
    return 0


if __name__ == "__main__":
    sys.exit(main())
