#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
scripts/lint.sh
scripts/test.sh
scripts/security.sh
