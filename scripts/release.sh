#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
version=v0.2.0
name=bboy-loop-$version
[ -z "$(git status --porcelain)" ] || {
  echo 'Commit changes first' >&2; exit 1
}
if [ -n "${GITHUB_REF_NAME:-}" ]; then [ "$GITHUB_REF_NAME" = "$version" ]; fi
scripts/ci-local.sh
out=$(mktemp -d "${TMPDIR:-/tmp}/$name.XXXXXXXX")
git archive --prefix="$name/" --format=tar.gz -o "$out/$name.tar.gz" HEAD
cd "$out"
shasum -a 256 "$name.tar.gz" >SHA256SUMS
shasum -a 256 -c SHA256SUMS
tar -xzf "$name.tar.gz"
export PREFIX="$out/check"
"$name/scripts/install.sh"
"$PREFIX/bin/loop" help
"$name/scripts/install.sh" uninstall
echo "$out"
