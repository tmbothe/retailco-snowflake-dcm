#!/usr/bin/env python3
"""Copy shared/macros and shared/definitions into every projects/<domain>/sources/.
Run after editing shared/. With --check (used in CI) it only reports drift and fails."""
import filecmp, pathlib, shutil, sys
 
ROOT = pathlib.Path(__file__).resolve().parent.parent
check = "--check" in sys.argv
stale = []
for manifest in sorted((ROOT / "projects").glob("*/manifest.yml")):
    for kind in ("macros", "definitions"):
        src_dir = ROOT / "shared" / kind
        dst_dir = manifest.parent / "sources" / kind
        for src in sorted(src_dir.glob("*.sql")):
            dst = dst_dir / src.name
            if dst.exists() and filecmp.cmp(src, dst, shallow=False):
                continue
            stale.append(str(dst.relative_to(ROOT)))
            if not check:
                dst_dir.mkdir(parents=True, exist_ok=True)
                shutil.copy2(src, dst)
if check and stale:
    print("Out of sync with shared/ (run python ci/sync_shared.py):", *stale, sep="\n  ")
    sys.exit(1)
print(f"{len(stale)} file(s) {'out of date' if check else 'updated'}")
