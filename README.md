# Watt'n Freund – Revierkarte

Offline-Karten für die App **Watt'n Freund**, je Revier ein eigenes Paket (Gebiete in [`regions.sh`](regions.sh)):

| Revier | Release | Gebiet |
|---|---|---|
| Ostfriesland | [`revierkarte`](../../releases/tag/revierkarte) | Borkum und Dollart bis Jade, Helgoland |
| Weser und Elbe | [`revierkarte-elbe`](../../releases/tag/revierkarte-elbe) | Jade, Weser bis Bremen, Elbe bis Hamburg, Dithmarschen |
| Nordfriesland | [`revierkarte-nord`](../../releases/tag/revierkarte-nord) | Eider bis Sylt mit Inseln und Halligen |
| Ostsee West | [`revierkarte-ostsee-west`](../../releases/tag/revierkarte-ostsee-west) | Flensburger Förde bis Fehmarn und Lübecker Bucht |
| Ostsee Mitte | [`revierkarte-ostsee-mitte`](../../releases/tag/revierkarte-ostsee-mitte) | Mecklenburger Bucht von Boltenhagen bis zum Darß |
| Ostsee Ost | [`revierkarte-ostsee-ost`](../../releases/tag/revierkarte-ostsee-ost) | Rügen, Hiddensee und Greifswalder Bodden |
| Dänische Südsee | [`revierkarte-dk-suedsee`](../../releases/tag/revierkarte-dk-suedsee) | Als bis Langeland, Kleiner Belt |
| Großer Belt | [`revierkarte-dk-belt`](../../releases/tag/revierkarte-dk-belt) | Großer Belt, Lolland, Falster und Møn |
| Dänisches Wattenmeer | [`revierkarte-dk-wattenmeer`](../../releases/tag/revierkarte-dk-wattenmeer) | Rømø, Fanø und Esbjerg |
| Øresund und Schonen | [`revierkarte-oeresund`](../../releases/tag/revierkarte-oeresund) | Kopenhagen, Helsingør, Malmö bis Simrishamn |
| Bornholm | [`revierkarte-bornholm`](../../releases/tag/revierkarte-bornholm) | Bornholm und Hanöbucht |

Dänemark und Schweden ohne BSH-Tiefenlinien (dort hat das BSH keine Daten); die App zeigt ihre eigenen Tiefenflächen.

Die Gebiete überlappen an Jade und Eider, an der Ostsee bei Boltenhagen/Wismar und Stralsund. Jedes Release enthält:

| Datei | Inhalt |
|---|---|
| `revierkarte-<Datum>.pmtiles` | Rasterkacheln Zoom 8–15 im Stil OpenStreetMap Carto (PMTiles) |
| `seezeichen-<Datum>.geojson` | Seezeichen aus OpenStreetMap (Tonnen, Pricken, Kardinal-, Sonderzeichen, Feuer, Wracks) |
| `tiefenlinien-<Datum>.pmtiles` | Tiefenlinien des BSH (Küsten- und Ansteuerungskarten), Zoom 9–14 |
| `revierkarte.json` | Stand der Daten, Dateigrößen und SHA-256-Prüfsummen |

Die App lädt die Reviere unter „Mein Boot → Offline-Karte“ und fragt beim Planen einer Route in ein noch nicht
geladenes Revier nach. Sie zeigt die Karte, wenn kein Netz verfügbar ist.

**Nicht zur Navigation.** Maßgeblich sind amtliche Seekarten, Bekanntmachungen und die Betonnung vor Ort.

## Neu bauen

**Automatisch:** Die GitHub Action [`Revierkarte bauen`](.github/workflows/revierkarte.yml) baut die Karte
für alle Reviere nacheinander am 1. April und am 1. Juli neu und veröffentlicht sie, sofern die Prüfung (`check.py`: Zoomstufen,
Kachelzahl, Größe, Seezeichen) besteht. Von Hand starten: Actions → „Revierkarte bauen“ → „Run workflow“, dabei ein Revier oder „alle“ wählen.
Neue Dateien tragen das Datum im Namen, das Manifest wird zuletzt ersetzt.

Die Tiefenlinien übernimmt die Action aus dem bisherigen Release – die Vermessung ändert sich selten, und der
BSH-Dienst liefert an GitHub nur sehr langsam. Neu abrufen: beim Start von Hand „Tiefenlinien neu beim BSH
abrufen“ ankreuzen (bis zu 3 Stunden), oder lokal `DEPTHS_REFRESH=1 ./build.sh`. Ein neues Revier ohne bisherige
Tiefenlinien versucht den Abruf immer; klappt er nicht in 3 Stunden, erscheint die Karte ohne Tiefenlinien (die App
holt sie dann online) und der nächste Lauf versucht es erneut. Die App lädt bei einer neuen
Version nur die Dateien, die sich geändert haben.

**Lokal:** Voraussetzungen Docker (z. B. `colima`), `osmium-tool`, `pmtiles`, Python 3.

```sh
./build.sh                       # Ostfriesland
REGION=elbe ./build.sh           # Weser und Elbe
REGION=nordfriesland ./build.sh  # Nordfriesland
```

Das Skript lädt die OSM-Auszüge von Geofabrik, importiert sie in einen lokalen
[OpenStreetMap-Kachelserver](https://github.com/Overv/openstreetmap-tile-server), rendert die Kacheln
und schreibt Seezeichen und Manifest.

Lehnt Geofabrik ab (bei GitHub-Runnern vorgekommen, curl-Fehler 7), lädt das Skript ganze Länder vom Spiegel
[openstreetmap.fr](https://download.openstreetmap.fr/extracts/europe/) und schneidet sie zu. Sind beide nicht
erreichbar, nimmt es einen vorbereiteten Auszug aus dem Release `osm-auszuege`, wenn er höchstens 30 Tage alt ist –
anlegen lokal mit `REGION=nordfriesland ./prepare_osm.sh`. `OSM_SOURCE=prepared` erzwingt den Auszug.

## Lizenz

Kartendaten © [OpenStreetMap-Mitwirkende](https://www.openstreetmap.org/copyright), verfügbar unter der
Open Database License (ODbL). Tiefenlinien © Bundesamt für Seeschifffahrt und Hydrographie (BSH), nach GeoNutzV,
nicht zu Navigationszwecken. Kartenstil [OpenStreetMap Carto](https://github.com/gravitystorm/openstreetmap-carto) (CC0).
Die Skripte in diesem Repo stehen unter der MIT-Lizenz.
