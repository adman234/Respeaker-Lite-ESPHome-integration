#!/usr/bin/env bash
# Lays out the GitHub Pages site in public/. Each device gets the stable
# firmware in <device>/, the beta firmware in <device>/beta/ and the incubator
# firmware in <device>/incubator/.
#   collect-sites.sh stable|beta|incubator <version>
# artifacts/site-<device>[-incubator]/ holds what this run built for its
# channel. A deploy replaces the whole site, so the other channels come from
# the site archives of their latest GitHub releases.
# Needs GH_TOKEN and REPO. Run it from the repository root.
set -euo pipefail

[ $# -eq 2 ] || { echo "usage: $0 stable|beta|incubator <version>" >&2; exit 2; }
CHANNEL=$1 V=$2
here=$(dirname "$0")

STABLE=$(bash "$here/latest-tag.sh" stable)
BETA=$(bash "$here/latest-tag.sh" beta)
SRC_STABLE=$STABLE SRC_BETA=$BETA SRC_INCUBATOR=$(bash "$here/latest-tag.sh" incubator)
case "$CHANNEL" in
  stable) SRC_STABLE=artifacts STABLE=$V ;;
  beta) SRC_BETA=artifacts ;;
  incubator) SRC_INCUBATOR=artifacts ;;
  *) echo "::error::Unknown channel '$CHANNEL'."; exit 1 ;;
esac
test -n "$STABLE" || { echo "::error::No stable release. Publish a stable release first."; exit 1; }

# The beta manifest gives the newer of the latest beta and the latest stable.
# A beta run checked in its prepare job that it is newer.
if [ "$CHANNEL" != beta ]; then
  BASE=${BETA%b*}
  if [ -z "$BETA" ] || [ "$BASE" = "$STABLE" ] \
      || [ "$(printf '%s\n' "$STABLE" "$BASE" | sort -V | tail -n1)" != "$BASE" ]; then
    SRC_BETA=$SRC_STABLE
  fi
fi

DEVICES=$(ls artifacts | sed -E 's/^site-//; s/-incubator$//' | sort -u)
test -n "$DEVICES" || { echo "::error::No site artifacts."; exit 1; }

# put <artifacts or a release tag> <subpath under each device> [-incubator]
put() {
  local d s
  for d in $DEVICES; do
    s=site-$d${3:-}
    mkdir -p "public/$d$2"
    if [ "$1" = artifacts ]; then
      cp -R "artifacts/$s/." "public/$d$2/"
      continue
    fi
    # The same release can serve two subpaths.
    if [ ! -f "releases/$1/$s.tar.gz" ]; then
      gh release download "$1" --repo "$REPO" --pattern "$s.tar.gz" --dir "releases/$1" \
        || { echo "::error::Release $1 has no $s.tar.gz."; exit 1; }
    fi
    tar -xzf "releases/$1/$s.tar.gz" -C "public/$d$2"
  done
}

mkdir public
cp site/index.html public/
echo "stable: $SRC_STABLE, beta: $SRC_BETA, incubator: $SRC_INCUBATOR"
put "$SRC_STABLE" ""
put "$SRC_BETA" /beta
put "$SRC_INCUBATOR" /incubator -incubator
find public -type f | sort
