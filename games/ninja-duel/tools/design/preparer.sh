#!/bin/sh
# Rebuilds the designer's bench (/tmp/dz) from what is in the repository, then draws again everything the design hands over.
#   sh tools/design/preparer.sh          the bench only (a few seconds): any script of v4, atelier_v5, atelier_v6 can then be run in /tmp/dz/v6
#   sh tools/design/preparer.sh tout     and all the drawings of V6 to V8 (about ten minutes on two cores), into /tmp/dz/v6 and docs/design/systeme
# Needs Python 3.11+, the Inter fonts, and: pip install bpy opencv-python cairocffi cairosvg scipy shapely pillow playwright backports.zstd ; playwright install chromium
set -e
HERE=$(cd "$(dirname "$0")" && pwd); REPO=$(cd "$HERE/../.." && pwd)
[ "$REPO" = /home/claude/roblox-dev/games/ninja-duel ] || echo "NOTE: the scripts write to /home/claude/roblox-dev/games/ninja-duel; link it: ln -s $(cd "$REPO/../.." && pwd) /home/claude/roblox-dev"
[ -e /tmp/dz ] && { echo "/tmp/dz is there already: move it away first"; exit 1; }
mkdir -p /tmp/dz/p /tmp/dz/lib/m /tmp/dz/captures /tmp/dz/v4/g /tmp/dz/v4/r /tmp/dz/v5 /tmp/dz/v6
cp "$HERE"/entrees/racine/*.py /tmp/dz/; for f in poses poses_more; do xz -dc "$HERE/entrees/racine/$f.json.xz" > /tmp/dz/$f.json; done
for f in "$HERE"/entrees/vetements/*.xz; do xz -dc "$f" > /tmp/dz/v4/g/$(basename "$f" .xz); done
cp "$HERE"/entrees/captures/*.jpg /tmp/dz/captures/; cp "$HERE"/entrees/captures/menu*.jpg "$HERE"/entrees/captures/hud*.jpg /tmp/dz/lib/m/; cp "$HERE"/entrees/captures/mark.png "$HERE"/v4/street.jpg /tmp/dz/v4/r/
cp -r "$HERE"/v4/. /tmp/dz/v4/; cp "$HERE"/entrees/visages/*.svg /tmp/dz/v4/faces/
cp -r "$HERE"/atelier_v5/. /tmp/dz/v5/; for f in acts hero ico lang poses3 room thumbs; do cp "$HERE/v4/$f.py" /tmp/dz/v5/; done; ln -s /tmp/dz/v4/faces /tmp/dz/v5/faces; ln -s /tmp/dz/v4/g /tmp/dz/v5/g
cp -r "$HERE"/atelier_v6/. /tmp/dz/v6/; cd /tmp/dz/v6; mkdir -p own ink port pow faces maq
echo "the bench is ready: /tmp/dz/v6"
[ "$1" = tout ] || exit 0
run() { echo "== $*"; python3 "$@" > /tmp/dz/last.log 2>&1 || { tail -5 /tmp/dz/last.log; exit 1; }; }
run vign.py; run wash.py; run icons6.py; run faces6.py; cp faces/*.svg faces/*.png /tmp/dz/v4/faces/; run mapill.py; run ports.py HairSwept; run full.py; run powers6.py; run auras6.py; run auras6.py --fx; run cast6.py; run menus6.py; run huds6.py; run screens7.py; run screens8.py; run library6.py; run choix9.py --deposer; run dojo10.py --deposer
echo "drawn again"
