#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Allen Sanborn
# Render test: the AWS icon theme through Structurizr's own SVG renderer (the only image source).
# Asserts today's behaviour so an upstream change fails here and the docs
# (references/structurizr-dsl.md, "Icons outside the Structurizr renderer") get updated.
# Needs Docker and network: pulls the pinned image.
# Usage: bash evals/render/test.sh [output-dir]   render with Docker, then check (output kept when given)
#        bash evals/render/test.sh --check DIR    check renders someone else made (the Dagger renderTest)
# The image version comes from SKILL.md ("Pinned images"); the Dagger renderTest reads the same line.
# Renovate bumps it.
set -euo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
render() {
  pin() { sed -nE "s/^$1=([^ ]+@sha256:[0-9a-f]{64})$/\1/p" "$HERE/../../SKILL.md"; }
  STRUCTURIZR=$(pin IMG)
  : "${STRUCTURIZR:?IMG missing from SKILL.md}"

  mkdir -p "$WORK"
  cp "$HERE/aws-deployment.dsl" "$WORK/installed.dsl"
  dockerq() { docker run --rm --ipc=host -v "$WORK:/work" -w /work "$@" >"$WORK/last.log" 2>&1 || { cat "$WORK/last.log"; exit 1; }; }
  # As the caller, so the mermaid step (also the caller) can write into these output dirs on Linux.
  structurizr() { dockerq -u "$(id -u):$(id -g)" -e HOME=/tmp -e STRUCTURIZR_THEMES=/usr/local/structurizr-themes "$STRUCTURIZR" "$@"; }

  echo "== rendering"
  structurizr export -workspace installed.dsl -format svg -output installed/svg
}

if [ "${1:-}" = "--check" ]; then
  WORK="${2:?usage: test.sh --check DIR}"
else
  WORK="${1:-$(mktemp -d)}"
  render
fi

pass=0 fail=0
check() { # name expected actual
  if [ "$2" = "$3" ]; then echo "ok   $1 ($3)"; pass=$((pass + 1))
  else echo "FAIL $1: expected $2, got $3"; fail=$((fail + 1)); fi
}
count() { # a missing file must not pass as "0 icons"
  [ -f "$2" ] || { echo "missing"; return; }
  { grep -o "$1" "$2" || true; } | wc -l | tr -d ' '
}

echo "== installed theme (bundled in the image; icons inlined as data: URIs)"
check "SVG export embeds icons" 9 "$(count 'data:image/png;base64' "$WORK/installed/svg/Deployment.svg")"

echo "== $pass passed, $fail failed (output: $WORK)"
[ "$fail" -eq 0 ]
