# Installation and removal

Use Bash 3.2+, Git and standard Unix tools on macOS or Linux. WSL remains unverified.

```sh
git clone https://github.com/charliejamesdevzx/bboy-loop.git
cd bboy-loop
scripts/install.sh
"$HOME/.local/bin/loop" help
```

Add ~/.local/bin to PATH yourself if needed. To upgrade, review and check out
the new tag and rerun the installer. Remove with `scripts/install.sh uninstall`.
Use the same absolute PREFIX for all three operations. Local state survives.
For manual use run bin/loop directly from the extracted tree.

For [releases](https://github.com/charliejamesdevzx/bboy-loop/releases)
download the named tarball and SHA256SUMS together into an empty directory.

```sh
shasum -a 256 -c SHA256SUMS
tar -xzf bboy-loop-v0.2.0.tar.gz
cd bboy-loop-v0.2.0
scripts/install.sh
```

Stop on any mismatch. Checksums detect corruption. Authenticate the source separately.
