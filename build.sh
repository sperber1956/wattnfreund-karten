#!/usr/bin/env bash
# Baut die Revierkarte für Watt'n Freund: OSM-Carto-Kacheln (PMTiles) und Seezeichen (GeoJSON).
# Voraussetzungen: docker, osmium-tool, pmtiles, python3
# Ergebnis in out/: revierkarte-<Datum>.pmtiles, seezeichen-<Datum>.geojson, tiefenlinien-<Datum>.pmtiles, revierkarte.json
# Revier wählen mit REGION=ostfriesland|elbe|nordfriesland|ostsee-west|ostsee-mitte|ostsee-ost (siehe regions.sh), Standard Ostfriesland.
set -euo pipefail
cd "$(dirname "$0")"
source ./regions.sh
echo "== Revier ${REGION:-ostfriesland}: $AREA ($BBOX) → Release $TAG"
ZMIN=8; ZMAX=15
THREADS=${THREADS:-6}
IMAGE=overv/openstreetmap-tile-server:2.3.0
VERSION=${VERSION:-$(date -u +%Y-%m-%dT%H%M)}
TILES=revierkarte-$VERSION.pmtiles
SEAMARKS=seezeichen-$VERSION.geojson
DEPTHS=tiefenlinien-$VERSION.pmtiles
rm -rf out && mkdir -p work out

echo "== OSM-Daten laden"
# 1. Geofabrik (Bundesländer, klein) – lehnt GitHub-Runner teils ab (curl 7)
# 2. Spiegel openstreetmap.fr (nur ganze Länder, täglich aktuell) – Deutschland ~6 GB, wird gleich zugeschnitten
# 3. zuletzt ein vorbereiteter Auszug im Release osm-auszuege (prepare_osm.sh), höchstens 30 Tage alt
R=${REGION:-ostfriesland}
cut_all() {  # $1 Basis-URL, Rest: Auszüge
  local base=$1; shift; rm -f work/cut-*.osm.pbf
  for r in "$@"; do
    local f="work/$(basename $r).osm.pbf"
    curl -fsSL --connect-timeout 30 --speed-limit 50000 --speed-time 120 --retry 2 --retry-all-errors --retry-delay 30 -o "$f" "$base/$r-latest.osm.pbf" || { rm -f "$f"; return 1; }
    osmium extract -b $BBOX "$f" -o "work/cut-$(basename $r).osm.pbf" --overwrite
    rm "$f"
  done
  # Auszüge verschiedener Länder überlappen; haben sie unterschiedliche Stände, stünde dasselbe Objekt in zwei
  # Versionen in der Datei (osm2pgsql: „Input data is not ordered“) – time-filter behält je Objekt die neueste
  osmium merge work/cut-*.osm.pbf -o work/merged.osm.pbf --overwrite
  osmium time-filter work/merged.osm.pbf -o work/revier.osm.pbf --overwrite
  rm -f work/merged.osm.pbf
}
# Länder für den Spiegel: germany/niedersachsen → germany, netherlands/groningen → netherlands
MIRROR=$(for r in $OSM; do echo "${r%%/*}"; done | sort -u)
if [ "${OSM_SOURCE:-auto}" != prepared ] && cut_all https://download.geofabrik.de/europe $OSM; then
  echo "   Quelle: Geofabrik"; POLY_SRC="$OSM"
# Geofabrik lehnt Runner oft nur kurz ab; der Spiegel hat nicht alle Länder (Griechenland fehlt, 404) – daher erst
# nach einer längeren Pause noch einmal Geofabrik
elif [ "${OSM_SOURCE:-auto}" != prepared ] && echo "   Geofabrik nicht erreichbar, neuer Versuch in 5 Minuten" && sleep 300 && \
     cut_all https://download.geofabrik.de/europe $OSM; then
  echo "   Quelle: Geofabrik (zweiter Versuch)"; POLY_SRC="$OSM"
elif [ "${OSM_SOURCE:-auto}" != prepared ] && cut_all https://download.openstreetmap.fr/extracts/europe $MIRROR; then
  echo "   Quelle: Spiegel openstreetmap.fr ($(echo $MIRROR))"; POLY_SRC="$MIRROR"
else
  updated=$(gh api "repos/{owner}/{repo}/releases/tags/osm-auszuege" -q ".assets[] | select(.name==\"osm-$R.osm.pbf\") | .updated_at" 2>/dev/null || true)
  [ -n "$updated" ] || { echo "Keine OSM-Daten: Geofabrik und Spiegel nicht erreichbar, kein vorbereiteter Auszug (prepare_osm.sh)" >&2; exit 7; }
  age=$(( ($(date -u +%s) - $(date -u -d "$updated" +%s)) / 86400 ))
  [ $age -le 30 ] || { echo "Vorbereiteter Auszug ist $age Tage alt (> 30) – mit REGION=$R ./prepare_osm.sh erneuern" >&2; exit 7; }
  gh release download osm-auszuege -p "osm-$R.osm.pbf" -D work --clobber
  mv "work/osm-$R.osm.pbf" work/revier.osm.pbf
  echo "   Quelle: vorbereiteter Auszug vom $updated ($age Tage)"; POLY_SRC="$OSM"
fi

echo "== Seezeichen"
osmium tags-filter work/revier.osm.pbf n/seamark:type -o work/seamarks.osm.pbf --overwrite
osmium export work/seamarks.osm.pbf -f geojsonseq -o work/seamarks.geojsonseq --overwrite
python3 build_seamarks.py work/seamarks.geojsonseq "out/$SEAMARKS"

echo "== Tiefenlinien (BSH)"
# Die Vermessung ändert sich selten und der BSH-Dienst ist von GitHub aus sehr langsam:
# normalerweise die bisherige Version übernehmen, neu abrufen nur mit DEPTHS_REFRESH=1 oder wenn keine da ist
# Schranke: deutsches Revier ohne Tiefenlinien im Release → sofort abbrechen statt 3 Stunden am BSH-Dienst zu laden.
# Tiefenlinien vorher außerhalb holen (fetch_depths.py, z. B. vom Rechner zu Hause) und als tiefenlinien-*.pmtiles hochladen;
# ausdrücklich doch hier laden mit DEPTHS_FETCH=1 (oder DEPTHS_REFRESH=1).
if [ "${NO_BSH:-0}" != 1 ] && [ "${DEPTHS_REFRESH:-0}" != 1 ] && [ "${DEPTHS_FETCH:-0}" != 1 ] \
   && ! gh release view $TAG --json assets -q '.assets[].name' 2>/dev/null | grep -q '^tiefenlinien-.*\.pmtiles$'; then
  echo "::error::$TAG hat keine tiefenlinien-*.pmtiles im Release. Erst Tiefenlinien außerhalb abrufen und hochladen (oder DEPTHS_FETCH=1 setzen)."
  exit 3
fi
if [ "${NO_BSH:-0}" = 1 ]; then
  # außerhalb Deutschlands hat das BSH keine Tiefenlinien – nicht 3 Stunden auf den Dienst warten
  echo "Revier außerhalb des BSH-Gebiets – Karte ohne Tiefenlinien"
  DEPTHS=
elif [ "${DEPTHS_REFRESH:-0}" != 1 ] && gh release download $TAG -p "tiefenlinien-*.pmtiles" -D work --clobber 2>/dev/null; then
  echo "übernehme $(ls work/tiefenlinien-*.pmtiles)"
  mv work/tiefenlinien-*.pmtiles "out/$DEPTHS"
elif timeout ${DEPTHS_TIMEOUT:-3h} python3 fetch_depths.py $W $S $E $N 9 14 work/tiefenlinien.mbtiles; then
  pmtiles convert work/tiefenlinien.mbtiles "out/$DEPTHS"
elif gh release download $TAG -p "tiefenlinien-*.pmtiles" -D work --clobber 2>/dev/null; then
  echo "Tiefenlinien nicht abrufbar – übernehme die bisherige Version"
  mv work/tiefenlinien-*.pmtiles "out/$DEPTHS"
else
  # neues Revier und BSH zu langsam: Karte ohne Tiefenlinien, die App holt sie dann online
  echo "Tiefenlinien nicht abrufbar und keine bisherige Version – Karte ohne Tiefenlinien"
  DEPTHS=
fi

echo "== Import in den Kachelserver"
docker rm -f wf-tiles >/dev/null 2>&1 || true
docker volume rm wf-osm >/dev/null 2>&1 || true
docker volume create wf-osm >/dev/null
docker run --rm -e THREADS=$THREADS -v "$PWD/work/revier.osm.pbf:/data/region.osm.pbf" -v wf-osm:/data/database/ $IMAGE import

echo "== Kacheln rendern (Zoom $ZMIN–$ZMAX)"
docker run -d --name wf-tiles -p 8080:80 -e THREADS=$THREADS -v wf-osm:/data/database/ $IMAGE run >/dev/null
until curl -sf -o /dev/null --max-time 300 http://localhost:8080/tile/8/132/82.png; do sleep 5; done
python3 fetch_tiles.py $W $S $E $N $ZMIN $ZMAX work/revierkarte.mbtiles
# Randkacheln außerhalb des Revierrahmens durchsichtig (Watt'n Freund #713), sonst verdecken sie das Nachbarrevier
python3 mask_edges.py work/revierkarte.mbtiles $W $S $E $N
docker rm -f wf-tiles >/dev/null
pmtiles convert work/revierkarte.mbtiles "out/$TILES"

echo "== Prüfen"
python3 check.py work/revierkarte.mbtiles "out/$TILES" "out/$SEAMARKS" ${DEPTHS:+"out/$DEPTHS"}
# Rahmen über die Auszüge hinaus → leere Landkacheln über dem Nachbarrevier (La Spezia, 29.12.2026)
mkdir -p work/poly; POLYS=()
for r in $POLY_SRC; do
  f="work/poly/$(echo $r | tr / _).poly"
  # Geofabrik lehnt die Runner manchmal ab (curl 7) → Grenze vom Spiegel (dort nur ganze Länder, wie $MIRROR)
  if curl -fsSL --retry 2 -o "$f" "https://download.geofabrik.de/europe/$r.poly" || \
     curl -fsSL --retry 2 -o "$f" "https://download.openstreetmap.fr/polygons/europe/$r.poly"; then POLYS+=("$f")
  else echo "   Grenze $r nicht abrufbar"; fi
done
python3 check_leer.py work/revierkarte.mbtiles "${POLYS[@]}"

echo "== Manifest"
BOUNDS=$BBOX python3 make_manifest.py "$VERSION" "out/$TILES" "out/$SEAMARKS" ${DEPTHS:+"out/$DEPTHS"} > out/revierkarte.json
cat out/revierkarte.json
