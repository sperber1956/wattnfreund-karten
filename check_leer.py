"""Leere Landkacheln außerhalb der OSM-Auszüge melden (La Spezia, 29.12.2026).

Liegt ein Teil des Revierrahmens außerhalb aller geladenen Auszüge (z. B. Toskana-Rahmen bis nach Ligurien,
nur italy/centro geladen), rendert OSM-Carto dort nur Land und Wasser aus den Küstenlinien. Diese Kacheln liegen in
der App über dem Nachbarrevier und verdecken es mit beiger Fläche.

Aufruf: python3 check_leer.py <revierkarte.mbtiles> <auszug.poly> [<auszug.poly> …]
Prüft Zoom 12: eine Kachel ist „fast leer an Land“, wenn im sichtbaren Teil über 25 % Landhintergrund liegen und die
übrigen Farben (Straßen, Orte, Landnutzung) weniger als 15 % davon ausmachen. Gemeldet werden nur solche Kacheln,
deren Mitte mehr als 0,02° außerhalb aller Auszüge liegt – leere Kacheln im Auszug sind dünn kartiertes Gelände.
Ausgang 1 mit Liste, wenn welche gefunden werden.
"""
import io, math, sqlite3, sys
from PIL import Image

LAND, WATER = (242, 239, 233), (170, 211, 223)
Z = 12
TOL = 0.02


def read_poly(path):
    lines = [l.strip() for l in open(path) if l.strip()][1:]
    rings, k = [], 0
    while k < len(lines) and lines[k] != "END":
        hole = lines[k].startswith("!"); k += 1; pts = []
        while lines[k] != "END":
            x, y = map(float, lines[k].split()[:2]); pts.append((x, y)); k += 1
        k += 1
        rings.append((hole, pts))
    return rings


def inside(rings, x, y):
    """Punkt im Gebiet: in einem äußeren Ring und in keinem Loch"""
    def pip(pts):
        c = False
        for (x1, y1), (x2, y2) in zip(pts, pts[1:] + pts[:1]):
            if (y1 > y) != (y2 > y) and x < (x2 - x1) * (y - y1) / (y2 - y1) + x1: c = not c
        return c
    return any(pip(p) for h, p in rings if not h) and not any(pip(p) for h, p in rings if h)


def covered(polys, x, y):
    return any(inside(r, x + dx, y + dy) for r in polys
               for dx, dy in ((0, 0), (TOL, 0), (-TOL, 0), (0, TOL), (0, -TOL)))


def near(p, c, t=6): return all(abs(p[i] - c[i]) <= t for i in range(3))


def main():
    mbtiles, polys = sys.argv[1], [read_poly(p) for p in sys.argv[2:]]
    if not polys:
        print("Leere Landkacheln: keine Auszugsgrenzen, Prüfung übersprungen"); return
    k = 1 << Z
    found, n = [], 0
    for x, ty, d in sqlite3.connect(mbtiles).execute(
            "SELECT tile_column, tile_row, tile_data FROM tiles WHERE zoom_level=?", (Z,)):
        y = k - 1 - ty
        lon = (x + 0.5) / k * 360 - 180
        lat = math.degrees(math.atan(math.sinh(math.pi * (1 - 2 * (y + 0.5) / k))))
        if covered(polys, lon, lat): continue
        n += 1
        im = Image.open(io.BytesIO(d)).convert("RGBA").resize((64, 64), Image.NEAREST)
        px = list(im.get_flattened_data() if hasattr(im, 'get_flattened_data') else im.getdata()); op = sum(1 for p in px if p[3] > 0)
        if op < len(px) * 0.10: continue
        land = sum(1 for p in px if p[3] > 0 and near(p, LAND)) / op
        water = sum(1 for p in px if p[3] > 0 and near(p, WATER)) / op
        other = 1 - land - water
        if land > 0.25 and other < 0.15 * land:
            found.append(f"z{Z}/{x}/{y} ({lat:.2f}° N, {lon:.2f}° E, Land {land:.0%})")
    print(f"Leere Landkacheln: {n} Kacheln außerhalb der Auszüge geprüft, {len(found)} fast leer an Land")
    if found:
        print("FEHLER: Revierrahmen reicht über die OSM-Auszüge hinaus, dort fehlen die Landdaten – "
              "fehlenden Auszug in regions.sh (OSM=…) ergänzen:")
        for f in found: print("  " + f)
        sys.exit(1)


if __name__ == "__main__":
    main()
