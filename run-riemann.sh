#!/usr/bin/env bash
set -uo pipefail
# Axiom check of a local mccorvie/riemann-masullo checkout; not a review of the manuscript.
# Point RIEMANN at that checkout (commit ac4d0aebe8d5e7e30ec1129e1c8c1f22981d7594).
LOG=${LOG:-./run-riemann.log}
RIEMANN=${RIEMANN:-./riemann-masullo}
HERE=$(cd "$(dirname "$0")" && pwd)
exec > >(tee -a "$LOG") 2>&1
echo "== start $(date)"
if ! command -v elan >/dev/null && [ ! -x "$HOME/.elan/bin/elan" ]; then
  curl -sSfL https://raw.githubusercontent.com/leanprover/elan/master/elan-init.sh -o /tmp/elan-init.sh && sh /tmp/elan-init.sh -y --default-toolchain none
fi
export PATH="$HOME/.elan/bin:$PATH"
cd "$RIEMANN"
echo "== commit $(git rev-parse HEAD)"
echo "== toolchain $(cat lean-toolchain)"
echo "== cache get $(date)"; lake exe cache get; echo "cache_exit=$?"
echo "== build $(date)"; lake build +Main:olean; echo "build_exit=$?"
echo "== axioms $(date)"; lake env lean "$HERE/PrintAxioms.lean"; echo "axioms_exit=$?"
echo "== end $(date)"
