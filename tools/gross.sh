#!/bin/bash
# Photographs every gore scene and joins them into one sheet for the gross critic.
# usage: GODOT=/path/to/godot tools/gross.sh <output folder>      needs xvfb-run and python3 with Pillow
set -u
cd "$(dirname "$0")/.."; out="${1:?output folder}"; mkdir -p "$out"; out="$(cd "$out" && pwd)"; godot="${GODOT:-godot}"
scenes="first_kills torn_limbs infection pop eruption huge"
rm -f "$out"/gross_*.png
shoot() { timeout -s KILL 100 xvfb-run -a "$godot" --rendering-method gl_compatibility --rendering-driver opengl3 --audio-driver Dummy --resolution 390x844 --path . -s tools/gross.gd -- "$1" "$out/gross_$1.png" > "$out/gross_$1.log" 2>&1; }
n=0; for s in $scenes; do shoot "$s" & n=$((n + 1)); [ $((n % 3)) = 0 ] && wait; done; wait
python3 - "$out" $scenes <<'P'
import sys, os
from PIL import Image, ImageDraw
out, names = sys.argv[1], sys.argv[2:]; sheet = Image.new("RGB", (390 * 3, 700 * 2)); d = ImageDraw.Draw(sheet); lost = []
for i, n in enumerate(names):
    f = f"{out}/gross_{n}.png"; x, y = i % 3 * 390, i // 3 * 700
    if os.path.exists(f): sheet.paste(Image.open(f).convert("RGB").crop((0, 72, 390, 772)), (x, y))
    else: lost.append(n)
    d.text((x + 8, y + 8), n, fill=(255, 255, 0))
sheet.save(f"{out}/gross_sheet.png"); print("sheet:", f"{out}/gross_sheet.png", "missing:", lost or "none"); sys.exit(bool(lost))
P
