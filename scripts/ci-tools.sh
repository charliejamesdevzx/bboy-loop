#!/bin/sh
# Optional CI bootstrap. Only installs into a fresh directory on Linux x86-64.
set -eu
umask 077
[ "$(uname -sm)" = "Linux x86_64" ] || exit 2
tools=$(mktemp -d "${TMPDIR:-/tmp}/bboy-ci.XXXXXXXX")
cd "$tools"
fetch() {
  curl -fsSL --proto '=https' --proto-redir '=https' --retry 3 --max-time 90 \
    "https://github.com/$1" -o "$2"
  printf '%s  %s\n' "$3" "$2" | sha256sum --check >&2
}
fetch mvdan/sh/releases/download/v3.15.0/shfmt_v3.15.0_linux_amd64 shfmt \
  f2492d84c0608cccadabf7b1f94f0b669352f17c5d19ecac5f1418b6835f5e41
fetch koalaman/shellcheck/releases/download/v0.12.0/shellcheck-v0.12.0.linux.x86_64.tar.gz shellcheck.tar.gz \
  11b3672390576d2dc9d7172d52d51a90f917100b07e0f840a1a96bcc6bc9294e
fetch gitleaks/gitleaks/releases/download/v8.30.1/gitleaks_8.30.1_linux_x64.tar.gz gitleaks.tar.gz \
  551f6fc83ea457d62a0d98237cbad105af8d557003051f41f3e7ca7b3f2470eb
tar -xOzf shellcheck.tar.gz shellcheck-v0.12.0/shellcheck >shellcheck
tar -xOzf gitleaks.tar.gz gitleaks >"$tools/gitleaks"
chmod 700 shfmt shellcheck gitleaks
printf '%s\n' "$tools"
