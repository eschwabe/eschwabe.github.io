#!/bin/sh
# Draw each diagram as SVG in images/diagrams/, once in light colors and once in dark.
# Needs uv (https://docs.astral.sh/uv/), which downloads D2 the first time.
set -e
cd "$(dirname "$0")"
out=../images/diagrams
mkdir -p "$out"

for file in *.d2; do
  name=${file%.d2}
  case $name in style|light|dark) continue ;; esac
  for theme in light dark; do
    suffix=
    [ "$theme" = dark ] && suffix=-dark
    sed "s/^\.\.\.@light\$/...@$theme/" "$file" |
      uvx d2lang@0.12.2 --scale 1 --omit-version - "$out/$name$suffix.svg"
  done
done
