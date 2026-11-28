#!/usr/bin/env bash
# Every distros/<name>/ needs a complete distro.env, or the Makefile and CI build it wrong.
set -uo pipefail

KEYS="BASE_IMAGE_NAME BUILD_ARGS IMAGE TAG_SUFFIX DEFAULT PACKAGES"

fail=0
for d in distros/*/; do
  for k in $KEYS; do
    grep -q "^${k}=" "${d}distro.env" || { echo "${d}distro.env: missing ${k}"; fail=1; }
  done
done

defaults=$(grep -lE '^DEFAULT="?true"?$' distros/*/distro.env | wc -l)
[ "$defaults" -eq 1 ] || { echo "expected exactly one distro with DEFAULT=\"true\", found ${defaults}"; fail=1; }

exit "$fail"
