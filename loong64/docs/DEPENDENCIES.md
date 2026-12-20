# Dependencies

DeepSeek Harness is a Node.js application plus native LoongArch64 addons
(`system.node`, `pty.node`, sharp/libvips). The deb and the tar archives handle
the Node runtime differently.

## Debian package

`deepseek-harness_0.3.0-rc.4_loong64.deb` declares:

```
Depends: nodejs (>= 24.22.3), ca-certificates, libc6 (>= 2.42), libstdc++6, libgcc-s1
```

Install it with apt so the dependencies are resolved automatically:

```sh
sudo apt install ./deepseek-harness_0.3.0-rc.4_loong64.deb
```

Do not use bare `dpkg -i` unless you follow it with `sudo apt -f install`.

## Standalone archives

`deepseek-harness-linux-loong64-0.3.0-rc.4.tar.gz` and `.tar.xz` embed a
portable Node.js **v24.24.0** built for loong64 (`deepseek-harness/node/bin/node`).
This avoids Debian's `libnode.so` dependency and its externalized
`/usr/share/nodejs` builtins, so the archive does not require a system `nodejs`
package.

The archive still needs the standard LoongArch64 C/C++ runtime:

- glibc (new-world, glibc >= 2.42; built on Debian forky 2.43)
- `libstdc++6`
- `libgcc-s1`
- `ca-certificates` for HTTPS requests made by the Web UI/agent

Run the bundled check after extracting:

```sh
tar -xJf deepseek-harness-linux-loong64-0.3.0-rc.4.tar.xz
cd deepseek-harness
./check-deps.sh
./dsh --version
./dsh web
```

If `check-deps.sh` reports missing libraries, install the matching Debian
packages (normally `sudo apt install libc6 libstdc++6 libgcc-s1`).

## Build-only dependencies

These are needed only to build from source, not to run the packages:

- `/usr/bin/node` 24.x + `libnode-dev` (Node-API headers)
- `musl-tools` (`musl-gcc` for the static Landlock launcher and musl flock addon)
- pnpm 11.28.5 (standalone tarball, no npm needed)
- a C/C++ toolchain, Python 3, `make`, `dpkg-deb`, `tar`, `xz`

The tar runtime Node is the official Node "unofficial-builds" v24.24.0 loong64
tarball (self-contained, only libc/libm, GLIBC <= 2.38). `node-pty` was built
on the Debian forky host and references GLIBC_2.42, so the package as a whole
requires glibc >= 2.42.
