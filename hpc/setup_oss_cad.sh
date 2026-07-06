#!/usr/bin/env bash
# Install the self-contained OSS CAD Suite (ghdl, yosys, nextpnr-ice40, icetime)
# into $HOME. No root, no modules, works on any linux-x64 login/compute node.
#
#   bash hpc/setup_oss_cad.sh                     # latest nightly release
#   OSS_CAD_TAG=2026-07-03 bash hpc/setup_oss_cad.sh   # pinned (reproducible)
#
# The exact release URL is recorded in ~/oss-cad-suite/INSTALLED_FROM so any
# number produced on the cluster can be traced back to its toolchain.
set -euo pipefail

PREFIX="${OSS_CAD_PREFIX:-$HOME}"
TAG="${OSS_CAD_TAG:-latest}"

if [ "$TAG" = "latest" ]; then
  URL=$(curl -fsSL https://api.github.com/repos/YosysHQ/oss-cad-suite-build/releases/latest \
        | grep -o 'https://[^"]*linux-x64[^"]*\.tgz' | head -1)
else
  URL="https://github.com/YosysHQ/oss-cad-suite-build/releases/download/${TAG}/oss-cad-suite-linux-x64-${TAG//-/}.tgz"
fi
[ -n "$URL" ] || { echo "could not resolve an oss-cad-suite release" >&2; exit 1; }

echo "fetching $URL"
curl -fL --retry 3 -o "$PREFIX/oss-cad-suite.tgz" "$URL"
tar -xzf "$PREFIX/oss-cad-suite.tgz" -C "$PREFIX"
rm -f "$PREFIX/oss-cad-suite.tgz"
echo "$URL" > "$PREFIX/oss-cad-suite/INSTALLED_FROM"

echo
echo "installed. activate in every shell and every job with:"
echo "  source $PREFIX/oss-cad-suite/environment"
"$PREFIX/oss-cad-suite/bin/ghdl" --version | head -1
"$PREFIX/oss-cad-suite/bin/yosys" -V
