#!/bin/sh
set -eu
umask 077
cd "$(dirname "$0")/.."
dest=${PREFIX:-"$HOME/.local"}/bin
case $dest in /*) ;; *) exit 2 ;; esac
mkdir -p "$dest"
target=$dest/loop
mkdir "$dest/.loop-install-lock"
trap 'rmdir "$dest/.loop-install-lock"' EXIT
if [ -e "$target" ] || [ -L "$target" ]; then
  if [ -L "$target" ] || [ ! -f "$target" ] || ! grep -qx '# bboy-loop executable' "$target"; then
    echo "Refusing to replace $target" >&2; exit 1
  fi
fi
case ${1:-install} in
uninstall) rm -f "$target" ;;
install)
  tmp=$(mktemp "$dest/.loop.XXXXXXXX")
  cp bin/loop "$tmp"
  chmod 755 "$tmp"
  mv -f "$tmp" "$target"
  ;;
*) exit 2 ;;
esac
