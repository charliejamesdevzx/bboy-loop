# Contributing

Reproduce the problem in a temporary Git repository. Add a Bats regression,
make the smallest fix on a branch and run `scripts/ci-local.sh` with
ShellCheck, shfmt, bats-core and Gitleaks installed. Keep Bash 3.2 compatibility.
Explain changes to trust boundaries and document new runtime dependencies
and their licenses. Maintainers run `scripts/release.sh` on the clean release
commit and upload the printed directory's archive and SHA256SUMS after CI.

Security scans and packaging use standard Ubuntu runners. The platform
matrix still tests both macOS architectures and Linux. To reproduce the
pinned CI tools on Linux x86-64, install Bats and run the following from
the repository root. The optional bootstrap verifies SHA-256 digests
before extracting tools into a new temporary directory. For other hosts
use the native development tools listed above.

```sh
tools=$(scripts/ci-tools.sh) && PATH="$tools:$PATH" scripts/ci-local.sh
```
