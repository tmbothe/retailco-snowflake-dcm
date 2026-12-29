#!/usr/bin/env python3
"""Print a JSON list of the domain projects changed between two commits.
A change under shared/ affects every project. Usage: changed_projects.py <base> <head>"""
import json, pathlib, subprocess, sys
 
ROOT = pathlib.Path(__file__).resolve().parent.parent
ALL = sorted(m.parent.name for m in (ROOT / "projects").glob("*/manifest.yml"))
 
def changed_files(base, head):
    if set(base) == {"0"}:                       # first push of a branch: treat as "everything"
        return None
    try:
        out = subprocess.run(["git", "diff", "--name-only", f"{base}...{head}"],
                             cwd=ROOT, check=True, capture_output=True, text=True).stdout
    except subprocess.CalledProcessError:        # unknown base (e.g. force push): be safe
        return None
    return out.splitlines()
 
files = changed_files(sys.argv[1], sys.argv[2])
if files is None or any(f.startswith("shared/") for f in files):
    selected = ALL
else:
    touched = {f.split("/")[1] for f in files if f.startswith("projects/") and f.count("/") >= 2}
    selected = [p for p in ALL if p in touched]
print(json.dumps(selected))
