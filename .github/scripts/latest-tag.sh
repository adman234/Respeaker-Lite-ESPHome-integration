#!/usr/bin/env bash
# Prints the latest release tag of a channel, or nothing if there is none.
#   latest-tag.sh stable      for example 2026.12.0
#   latest-tag.sh beta        for example 2026.12.1b2, a beta of 2026.12.1
#   latest-tag.sh incubator   for example 2026.12.4-incubator
# It reads the tags of origin, so a shallow checkout is enough.
# A beta is older than the stable release of its base version. To compare
# channels, compare the base (${tag%b*}) with the stable tag.
set -euo pipefail

case "${1:-}" in
  stable) re='^[0-9]+\.[0-9]+\.[0-9]+$' ;;
  beta) re='^[0-9]+\.[0-9]+\.[0-9]+b[0-9]+$' ;;
  incubator) re='^[0-9]+\.[0-9]+\.[0-9]+-incubator$' ;;
  *) echo "usage: $0 stable|beta|incubator" >&2; exit 2 ;;
esac

tag=$(git ls-remote --tags --refs origin | sed 's#.*refs/tags/##' | { grep -E "$re" || true; } | sort -V | tail -n1)
# Up to 2026.12.3 the stable release built the incubator firmware too. That
# release holds the incubator site until the first incubator release exists.
if [ "$1" = incubator ] && [ -z "$tag" ]; then
  tag=2026.12.3
fi
echo "$tag"
