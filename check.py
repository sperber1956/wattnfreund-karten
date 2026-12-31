"""Plausibilitätsprüfung vor dem Veröffentlichen – bricht mit Fehler ab, wenn etwas fehlt.

Aufruf: python3 check.py <revierkarte.mbtiles> <revierkarte.pmtiles> <seezeichen.geojson> [<tiefenlinien.pmtiles>]
"""
import json
import math
import os
import sqlite3
import sys

mbtiles, pmtiles, seamarks = sys.argv[1:4]
depths = sys.argv[4] if len(sys.argv) > 4 else None
errors = []

db = sqlite3.connect(mbtiles)
counts = dict(db.execute("SELECT zoom_level, COUNT(*) FROM tiles GROUP BY zoom_level"))
total = sum(counts.values())
# Erwartet: Zoom 8–15 vollständig, Kachelzahl wie aus dem Gebiet errechnet
if sorted(counts) != list(range(8, 16)):
    errors.append(f"Zoomstufen unvollständig: {sorted(counts)}")
w, s_, e, n_ = map(float, dict(db.execute("SELECT name, value FROM metadata"))["bounds"].split(","))
def _t(lon, lat, z):
    k = 2 ** z
    return int((lon + 180) / 360 * k), int((1 - math.asinh(math.tan(math.radians(lat))) / math.pi) / 2 * k)
expected = 0
for z in range(8, 16):
    (x0, y0), (x1, y1) = _t(w, n_, z), _t(e, s_, z)
    expected += (x1 - x0 + 1) * (y1 - y0 + 1)
if total < expected * 0.98:
    errors.append(f"nur {total} von {expected} Kacheln")
# leere oder fehlerhafte Kacheln (Renderfehler liefern winzige Antworten)
tiny = db.execute("SELECT COUNT(*) FROM tiles WHERE length(tile_data) < 100").fetchone()[0]
if tiny > total * 0.02:
    errors.append(f"{tiny} verdächtig kleine Kacheln")

size = os.path.getsize(pmtiles)
if size < int(os.environ.get("MIN_TILES_MB", "100")) * 1_000_000:
    errors.append(f"PMTiles nur {size // 1_000_000} MB")

# Tonnen/Baken und Feuer getrennt: die Prüfung soll einen kaputten Kartenauszug erkennen.
# Feuer (k == "light") zählen nicht für MIN_SEAMARKS, sonst gleichen viele Leuchtfeuer fehlende Tonnen aus.
feats = json.load(open(seamarks, encoding="utf-8"))["features"]
kinds = [f.get("properties", {}).get("k") for f in feats]
n_light = kinds.count("light")
n_wreck = kinds.count("wreck")          # Wracks sind weder Tonne noch Feuer
n_mark = len(feats) - n_light - n_wreck
n = len(feats)
if n_mark < int(os.environ.get("MIN_SEAMARKS", "2000")):
    errors.append(f"nur {n_mark} Tonnen/Baken (Grenze {os.environ.get('MIN_SEAMARKS', '2000')})")
if n_light < int(os.environ.get("MIN_LIGHTS") or 0):
    errors.append(f"nur {n_light} Feuer (Grenze {os.environ.get('MIN_LIGHTS')})")

if depths:
    dsize = os.path.getsize(depths)
    if dsize < 1_000_000:
        errors.append(f"Tiefenlinien nur {dsize // 1000} kB")
    print(f"Tiefenlinien {dsize // 1_000_000} MB")

print(f"{total} Kacheln, {size // 1_000_000} MB, {n_mark} Tonnen/Baken, {n_light} Feuer, {n_wreck} Wracks")
if errors:
    print("FEHLER: " + "; ".join(errors))
    sys.exit(1)
print("Prüfung bestanden")
