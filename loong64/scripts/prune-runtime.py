#!/usr/bin/env python3
"""Remove build-only files from an assembled runtime tree.

Usage: prune-runtime.py <runtime-dir>

Keeps lib/types/*.js because generated typert host modules import them at
runtime; only declarations, source maps, tsbuildinfo and test directories are
removed.
"""
import os
import shutil
import sys

PRUNE_DIRS = {"tests", "__tests__", "test"}


def main() -> None:
    if len(sys.argv) != 2:
        raise SystemExit(__doc__)
    root = os.path.abspath(sys.argv[1])

    for dirpath, dirnames, filenames in os.walk(root, topdown=True):
        parts = os.path.relpath(dirpath, root).split(os.sep)
        if parts[0] == "node_modules":
            dirnames[:] = []
            continue
        if parts[0] == "native" and len(parts) >= 2 and parts[1] == "system" and parts[-1] == "test":
            shutil.rmtree(dirpath, ignore_errors=True)
            dirnames[:] = []
            continue
        for dirname in list(dirnames):
            if dirname in PRUNE_DIRS:
                shutil.rmtree(os.path.join(dirpath, dirname), ignore_errors=True)
                dirnames.remove(dirname)
        for filename in filenames:
            if filename.endswith((".map", ".d.ts", ".d.ts.map", ".tsbuildinfo")):
                try:
                    os.remove(os.path.join(dirpath, filename))
                except FileNotFoundError:
                    pass

    print("pruned runtime tree:", root)


if __name__ == "__main__":
    main()
