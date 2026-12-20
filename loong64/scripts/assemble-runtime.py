#!/usr/bin/env python3
"""Create the trimmed workspace that contains the CLI/Web runtime closure.

Usage: assemble-runtime.py <built-source-tree> <runtime-dir>

The runtime keeps the same pnpm workspace layout as the source tree, so all
workspace symlinks and peer dependencies resolve normally. Only packages in
the production closure of @deepseek-ai/dsh (dependencies, optionalDependencies
and peerDependencies, transitively) are copied.
"""
import collections
import glob
import json
import os
import shutil
import subprocess
import sys

UNUSED_PATCHES = {
    "@botiverse/oar@0.67.0",
    "@electron/osx-sign@1.3.3",
    "@fortune-sheet/core@1.0.4",
    "@fortune-sheet/react@1.0.4",
    "@yao-pkg/pkg@6.21.0",
    "app-builder-lib@26.17.0",
    "exceljs@4.4.0",
    "lexical@0.49.0",
    "mdast-util-gfm-autolink-literal@2.0.1",
    "micromark-extension-gfm-autolink-literal@2.1.0",
}

WORKSPACE_PATTERNS = [
    "vendor/*",
    "vendor/im/*",
    "packages/*/*",
    "native/system",
    "native/system/packages/*",
    "apps/*",
    "benchmarks",
    "website",
    "python/sdk-runtime",
]


def main() -> None:
    if len(sys.argv) != 3:
        raise SystemExit(__doc__)
    base, dst = (os.path.abspath(p) for p in sys.argv[1:3])
    if not os.path.isdir(base):
        raise SystemExit(f"source tree not found: {base}")

    workspace = {}
    for pattern in WORKSPACE_PATTERNS:
        for path in glob.glob(os.path.join(base, pattern)):
            manifest = os.path.join(path, "package.json")
            if os.path.isfile(manifest):
                data = json.load(open(manifest, encoding="utf-8"))
                if data.get("name"):
                    workspace[data["name"]] = (os.path.relpath(path, base), data)

    root = "@deepseek-ai/dsh"
    seen = set()
    queue = collections.deque([root])
    while queue:
        name = queue.popleft()
        if name in seen or name not in workspace:
            continue
        seen.add(name)
        _, data = workspace[name]
        for section in ("dependencies", "optionalDependencies", "peerDependencies"):
            for dep in data.get(section) or {}:
                if dep in workspace and dep not in seen:
                    queue.append(dep)
    print(f"runtime closure: {len(seen)} workspace packages")

    shutil.rmtree(dst, ignore_errors=True)
    os.makedirs(dst)
    for filename in ("package.json", "pnpm-workspace.yaml", ".npmrc", "pnpm-lock.yaml", "LICENSE"):
        source = os.path.join(base, filename)
        if os.path.exists(source):
            shutil.copy2(source, os.path.join(dst, filename))
    shutil.copytree(os.path.join(base, "patches"), os.path.join(dst, "patches"))

    for name in sorted(seen):
        rel = workspace[name][0]
        if rel == ".":
            continue
        target = os.path.join(dst, rel)
        os.makedirs(os.path.dirname(target), exist_ok=True)
        subprocess.run(
            ["rsync", "-a", "--exclude", "node_modules", "--exclude", ".cache",
             os.path.join(base, rel) + "/", target + "/"],
            check=True,
        )

    # Strip devDependencies from the copied workspace manifests: pnpm still
    # validates workspace devDependencies during --prod install, and the
    # trimmed workspace intentionally omits dev-only packages.
    for dirpath, dirnames, filenames in os.walk(dst):
        if "node_modules" in dirpath.split(os.sep):
            continue
        if "package.json" not in filenames:
            continue
        path = os.path.join(dirpath, "package.json")
        data = json.load(open(path, encoding="utf-8"))
        if "devDependencies" in data:
            del data["devDependencies"]
            with open(path, "w", encoding="utf-8") as handle:
                json.dump(data, handle, indent=2)
                handle.write("\n")

    manifest_path = os.path.join(dst, "package.json")
    data = json.load(open(manifest_path, encoding="utf-8"))
    data["dependencies"] = {
        name: "workspace:*"
        for name in sorted(seen)
        if name != "@deepseek-ai/dsh-root"
    }
    # Generated typert host modules import zod, which upstream keeps only in
    # the root devDependencies.
    data["dependencies"]["zod"] = "^4.6.6"
    data.pop("devDependencies", None)
    data["optionalDependencies"] = {
        key: value
        for key, value in (data.get("optionalDependencies") or {}).items()
        if key in (
            "node-addon-require-builtin-linux-loong64-gnu",
            "lightningcss-linux-loong64-gnu",
        )
    }
    data["scripts"] = {}
    with open(manifest_path, "w", encoding="utf-8") as handle:
        json.dump(data, handle, indent=2)
        handle.write("\n")

    workspace_path = os.path.join(dst, "pnpm-workspace.yaml")
    lines = open(workspace_path, encoding="utf-8").read().splitlines(True)
    output = []
    in_patches = False
    for line in lines:
        if line.startswith("patchedDependencies:"):
            in_patches = True
            output.append(line)
            continue
        if in_patches:
            if line and not line.startswith(" "):
                in_patches = False
                output.append(line)
                continue
            key = line.strip().split(":", 1)[0].strip("'\"")
            if key in UNUSED_PATCHES:
                continue
        output.append(line)
    with open(workspace_path, "w", encoding="utf-8") as handle:
        handle.writelines(output)


if __name__ == "__main__":
    main()
