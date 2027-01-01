#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
grep -qx 'MIT License' LICENSE
git ls-files >/dev/null
if git ls-files | grep -E '(^|/)(package.json|requirements.txt|go.mod|Cargo.toml|.gitmodules)$'; then
  echo "Review new dependencies and licenses" >&2; exit 1
fi
gitleaks dir --redact --no-banner .
gitleaks git --redact --no-banner .
