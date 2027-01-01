#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
shellcheck bin/loop scripts/*.sh
shfmt -i 2 -d bin/loop scripts/*.sh tests/*.bats
