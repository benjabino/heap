#!/bin/bash
# Photographs every gore scene and joins them into one sheet for the gross critic.
# usage: GODOT=/path/to/godot tools/gross.sh <output folder> [scene ...]   naming scenes makes gross_part.png instead: the critic only ever gets the full sheet
#     needs xvfb-run and python3 with Pillow
set -u
cd "$(dirname "$0")/.."; out="${1:?output folder}"; mkdir -p "$out"; out="$(cd "$out" && pwd)"; godot="${GODOT:-godot}"
all="first_kills torn_limbs infection pop eruption huge"; shift; scenes="${*:-$all}"; name=gross_part; [ "$scenes" = "$all" ] && name=gross_sheet
rm -f "$out/$name.png"; for s in $scenes; do rm -f "$out/gross_$s.png"; done
if ! timeout 40 "$godot" --headless --path . -s tools/check.gd > "$out/check.log" 2>&1; then grep -A1 "Parse Error\|BROKEN" "$out/check.log" | head -12; exit 1; fi
shoot() { timeout -s KILL 100 xvfb-run -a "$godot" --rendering-method gl_compatibility --rendering-driver opengl3 --audio-driver Dummy --resolution 390x844 --path . -s tools/gross.gd -- "$1" "$out/gross_$1.png" > "$out/gross_$1.log" 2>&1; }
export LP_NUM_THREADS=2 # software graphics: stops the scenes fighting over cores
for s in $scenes; do while [ "$(jobs -rp | wc -l)" -ge 3 ]; do wait -n; done; shoot "$s" & done; wait
python3 - "$out" "$name" $scenes <<'P'
import sys, os
from PIL import Image, ImageDraw
out, name, names = sys.argv[1], sys.argv[2], sys.argv[3:]; sheet = Image.new("RGB", (390 * 3, 700 * 2)); d = ImageDraw.Draw(sheet); lost = []
for i, n in enumerate(names):
    f = f"{out}/gross_{n}.png"; x, y = i % 3 * 390, i // 3 * 700
    if os.path.exists(f): sheet.paste(Image.open(f).convert("RGB").crop((0, 72, 390, 772)), (x, y))
    else: lost.append(n)
    d.text((x + 8, y + 8), n, fill=(255, 255, 0))
sheet.save(f"{out}/{name}.png"); print("sheet:", f"{out}/{name}.png", "missing:", lost or "none"); sys.exit(bool(lost))
P
