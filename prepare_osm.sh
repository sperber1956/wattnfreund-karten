#!/usr/bin/env bash
# Bereitet den OSM-Auszug eines Reviers lokal vor und legt ihn ins Release „osm-auszuege“.
# Nötig, wenn Geofabrik die GitHub-Runner ablehnt (curl 7); build.sh nimmt den Auszug dann von dort.
# Aufruf: REGION=nordfriesland ./prepare_osm.sh   (Voraussetzungen: curl, osmium-tool, gh)
set -euo pipefail
cd "$(dirname "$0")"
source ./regions.sh
mkdir -p work/prep && rm -f work/prep/cut-*.osm.pbf
for r in $OSM; do
  curl -fsSL --retry 3 -o "work/prep/$(basename $r).osm.pbf" "https://download.geofabrik.de/europe/$r-latest.osm.pbf"
  osmium extract -b $BBOX "work/prep/$(basename $r).osm.pbf" -o "work/prep/cut-$(basename $r).osm.pbf" --overwrite
  rm "work/prep/$(basename $r).osm.pbf"
done
OUT="work/prep/osm-$REGION.osm.pbf"
# verschiedene Auszüge können dasselbe Objekt in verschiedenen Versionen enthalten (osm2pgsql: „Input data is not ordered“)
osmium merge work/prep/cut-*.osm.pbf -o work/prep/merged.osm.pbf --overwrite
osmium time-filter work/prep/merged.osm.pbf -o "$OUT" --overwrite
rm -f work/prep/merged.osm.pbf work/prep/cut-*.osm.pbf
ls -lh "$OUT"
gh release view osm-auszuege >/dev/null 2>&1 || \
  gh release create osm-auszuege --title "OSM-Auszüge" --notes "Zugeschnittene Geofabrik-Auszüge je Revier für den Kartenbau. © OpenStreetMap-Mitwirkende, ODbL."
gh release upload osm-auszuege "$OUT" --clobber
