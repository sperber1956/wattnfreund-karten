"""Randkacheln einer Revierkarte außerhalb des Revierrahmens durchsichtig machen (Watt'n Freund #713).

Der Kachelserver bekommt nur die OSM-Daten im Revierrahmen (osmium extract -b), gerendert werden aber ganze
Kacheln. Kacheln am Rand sind außerhalb des Rahmens deshalb leer (nur Landfarbe) und verdeckten in der App
das Nachbarrevier und die Grundkarte. Hier werden diese Pixel durchsichtig (PNG mit Alpha).

Aufruf:
  python3 mask_edges.py <revierkarte.mbtiles> W S E N                 MBTiles an Ort und Stelle maskieren
  python3 mask_edges.py --pmtiles <ein.pmtiles> <aus.mbtiles> W S E N  vorhandene PMTiles einlesen, maskiert als MBTiles
Voraussetzungen: Pillow; für --pmtiles zusätzlich das Python-Paket pmtiles.
"""
import io
import math
import sqlite3
import sys

from PIL import Image

SIZE = 256


def px_x(lon, z, x):
    """Pixelspalte (Kommazahl) von lon in Kachel x"""
    return ((lon + 180) / 360 * 2 ** z - x) * SIZE


def px_y(lat, z, y):
    return ((1 - math.asinh(math.tan(math.radians(lat))) / math.pi) / 2 * 2 ** z - y) * SIZE


def mask(data, z, x, y, w, s, e, n):
    """Kachel (XYZ) maskieren; None, wenn sie ganz im Rahmen liegt (unverändert lassen)"""
    x0, x1 = px_x(w, z, x), px_x(e, z, x)
    y0, y1 = px_y(n, z, y), px_y(s, z, y)
    if x0 <= 0 and y0 <= 0 and x1 >= SIZE and y1 >= SIZE:
        return None
    img = Image.open(io.BytesIO(data))
    size = img.size[0]
    k = size / SIZE
    l, t = max(0, round(x0 * k)), max(0, round(y0 * k))
    r, b = min(size, round(x1 * k)), min(size, round(y1 * k))
    out = Image.new("RGBA", img.size, (0, 0, 0, 0))
    if r > l and b > t:
        out.paste(img.convert("RGBA").crop((l, t, r, b)), (l, t))
    buf = io.BytesIO()
    out.save(buf, "PNG", optimize=True)
    return buf.getvalue()


def mask_mbtiles(db, w, s, e, n):
    rows = db.execute("SELECT zoom_level, tile_column, tile_row FROM tiles").fetchall()
    changed = 0
    for z, x, tms in rows:
        y = (2 ** z - 1) - tms
        (data,) = db.execute("SELECT tile_data FROM tiles WHERE zoom_level=? AND tile_column=? AND tile_row=?",
                             (z, x, tms)).fetchone()
        new = mask(data, z, x, y, w, s, e, n)
        if new is not None:
            db.execute("UPDATE tiles SET tile_data=? WHERE zoom_level=? AND tile_column=? AND tile_row=?",
                       (new, z, x, tms))
            changed += 1
    db.commit()
    print(f"{changed} von {len(rows)} Kacheln am Rand maskiert", flush=True)


def from_pmtiles(src, out):
    from pmtiles.reader import MmapSource, Reader, all_tiles
    db = sqlite3.connect(out)
    db.executescript("""
        DROP TABLE IF EXISTS metadata; DROP TABLE IF EXISTS tiles;
        CREATE TABLE metadata (name TEXT, value TEXT);
        CREATE TABLE tiles (zoom_level INTEGER, tile_column INTEGER, tile_row INTEGER, tile_data BLOB);
        CREATE UNIQUE INDEX tile_index ON tiles (zoom_level, tile_column, tile_row);
    """)
    with open(src, "rb") as f:
        get = MmapSource(f)
        meta = Reader(get).metadata()
        h = Reader(get).header()
        info = {"name": meta.get("name", "Watt'n Freund Revierkarte"), "format": "png", "type": "baselayer",
                "minzoom": str(h["min_zoom"]), "maxzoom": str(h["max_zoom"]),
                "attribution": meta.get("attribution", "© OpenStreetMap-Mitwirkende")}
        if "bounds" in meta:
            info["bounds"] = meta["bounds"]
        db.executemany("INSERT INTO metadata VALUES (?, ?)", info.items())
        for (z, x, y), data in all_tiles(get):
            db.execute("INSERT INTO tiles VALUES (?, ?, ?, ?)", (z, x, (2 ** z - 1) - y, data))
    db.commit()
    return db


def main():
    a = sys.argv[1:]
    if a[0] == "--pmtiles":
        db = from_pmtiles(a[1], a[2])
        w, s, e, n = map(float, a[3:7])
    else:
        db = sqlite3.connect(a[0])
        w, s, e, n = map(float, a[1:5])
    mask_mbtiles(db, w, s, e, n)
    db.close()


if __name__ == "__main__":
    main()
