# Contributing

Reproduce the problem in a temporary Git repository. Add a Bats regression,
make the smallest fix on a branch and run `scripts/ci-local.sh` with
ShellCheck, shfmt, bats-core and Gitleaks installed. Keep Bash 3.2 compatibility.
Explain changes to trust boundaries and document new runtime dependencies
and their licenses. Maintainers run `scripts/release.sh` on the clean release
commit and upload the printed directory's archive and SHA256SUMS after CI.
