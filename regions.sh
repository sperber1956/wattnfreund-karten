# Reviere der Offline-Karte – je Revier ein eigenes Release, die App lädt nur, was gebraucht wird.
# Gebiete überlappen an Jade, Eider, Wismar/Boltenhagen und Stralsund, damit Fahrten über die Grenze keine Lücke haben.
# Setzt TAG, AREA, W/S/E/N, OSM (Geofabrik-Auszüge), MIN_TILES_MB und MIN_SEAMARKS für $REGION.
case "${REGION:-ostfriesland}" in
  ostfriesland)
    TAG=revierkarte; AREA="Ostfriesisches Wattenmeer, Ems bis Jade, Helgoland"
    W=6.55; S=53.20; E=8.45; N=54.25
    OSM="germany/niedersachsen germany/schleswig-holstein germany/bremen netherlands/groningen"
    MIN_TILES_MB=100; MIN_SEAMARKS=2000 ;;
  elbe)
    TAG=revierkarte-elbe; AREA="Jade, Weser bis Bremen, Elbe bis Hamburg, Dithmarschen"
    W=8.30; S=53.05; E=10.05; N=54.35
    OSM="germany/niedersachsen germany/schleswig-holstein germany/bremen germany/hamburg"
    MIN_TILES_MB=60; MIN_SEAMARKS=500 ;;
  nordfriesland)
    TAG=revierkarte-nord; AREA="Nordfriesland, Eider bis Sylt mit Inseln und Halligen"
    W=7.95; S=54.25; E=9.10; N=55.10
    OSM="germany/schleswig-holstein denmark"
    MIN_TILES_MB=25; MIN_SEAMARKS=300 ;;
  ostsee-west)
    TAG=revierkarte-ostsee-west; AREA="Ostsee West, Flensburger Förde bis Fehmarn und Lübecker Bucht"
    W=9.40; S=53.85; E=11.35; N=54.95
    OSM="germany/schleswig-holstein germany/mecklenburg-vorpommern denmark"
    MIN_TILES_MB=60; MIN_SEAMARKS=300 ;;
  ostsee-mitte)
    TAG=revierkarte-ostsee-mitte; AREA="Ostsee Mitte, Mecklenburger Bucht von Boltenhagen bis zum Darß"
    W=11.20; S=53.85; E=13.10; N=54.60
    OSM="germany/schleswig-holstein germany/mecklenburg-vorpommern denmark"
    MIN_TILES_MB=40; MIN_SEAMARKS=200 ;;
  ostsee-ost)
    TAG=revierkarte-ostsee-ost; AREA="Ostsee Ost, Rügen, Hiddensee und Greifswalder Bodden"
    W=12.95; S=53.95; E=14.30; N=54.75
    OSM="germany/mecklenburg-vorpommern"
    MIN_TILES_MB=40; MIN_SEAMARKS=200 ;;
  # Dänemark und Südschweden (Watt'n Freund #24): keine BSH-Tiefenlinien (NO_BSH), Seezeichen aus OpenStreetMap
  dk-suedsee)
    TAG=revierkarte-dk-suedsee; AREA="Dänische Südsee und Kleiner Belt, Als bis Langeland"
    W=9.40; S=54.70; E=10.95; N=55.60
    OSM="denmark germany/schleswig-holstein"; NO_BSH=1
    MIN_TILES_MB=25; MIN_SEAMARKS=200 ;;
  dk-belt)
    TAG=revierkarte-dk-belt; AREA="Großer Belt, Lolland, Falster und Møn"
    W=10.60; S=54.50; E=12.65; N=55.45
    OSM="denmark germany/schleswig-holstein germany/mecklenburg-vorpommern"; NO_BSH=1
    MIN_TILES_MB=25; MIN_SEAMARKS=150 ;;
  dk-wattenmeer)
    TAG=revierkarte-dk-wattenmeer; AREA="Dänisches Wattenmeer, Rømø, Fanø und Esbjerg"
    W=8.00; S=54.95; E=8.95; N=55.65
    OSM="denmark germany/schleswig-holstein"; NO_BSH=1
    MIN_TILES_MB=10; MIN_SEAMARKS=100 ;;
  oeresund)
    TAG=revierkarte-oeresund; AREA="Øresund und Schonen, Kopenhagen bis Simrishamn"
    W=12.20; S=55.25; E=14.45; N=56.35
    OSM="denmark sweden"; NO_BSH=1
    MIN_TILES_MB=40; MIN_SEAMARKS=150 ;;
  bornholm)
    TAG=revierkarte-bornholm; AREA="Bornholm und Hanöbucht"
    W=14.25; S=54.95; E=15.25; N=56.25
    OSM="denmark sweden"; NO_BSH=1
    MIN_TILES_MB=10; MIN_SEAMARKS=80 ;;
  # Polen (Watt'n Freund #231): Seezeichen aus OpenStreetMap
  pl-haff)
    TAG=revierkarte-pl-haff; AREA="Stettiner Haff mit Usedom und Świnoujście"
    W=13.60; S=53.40; E=14.85; N=54.10
    OSM="poland germany/mecklenburg-vorpommern"
    # deutsche Haffseite hat BSH-Tiefenlinien; Dienst derzeit oft nicht erreichbar – nicht 3 h warten
    DEPTHS_TIMEOUT=15m
    MIN_TILES_MB=20; MIN_SEAMARKS=150 ;;
  pl-west)
    TAG=revierkarte-pl-west; AREA="Westpommern, Dziwnów bis Darłowo"
    W=14.65; S=53.95; E=16.55; N=54.60
    OSM="poland"; NO_BSH=1
    # OSM kennt dort kaum Tonnen, gemessen am 31.12.2026: 25 Tonnen/Baken, 45 Feuer, 2 Wracks
    MIN_TILES_MB=10; MIN_SEAMARKS=22; MIN_LIGHTS=40 ;;
  pl-danzig)
    TAG=revierkarte-pl-danzig; AREA="Pommern und Danziger Bucht, Ustka bis Gdańsk"
    W=16.45; S=54.25; E=19.00; N=54.95
    OSM="poland"; NO_BSH=1
    MIN_TILES_MB=20; MIN_SEAMARKS=150 ;;
  # Lettland (Watt'n Freund #4): Seezeichen aus OpenStreetMap
  lv-kurland)
    TAG=revierkarte-lv-kurland; AREA="Kurland, Liepāja bis Ventspils"
    W=20.80; S=56.40; E=21.75; N=57.55
    OSM="latvia lithuania"; NO_BSH=1
    MIN_TILES_MB=8; MIN_SEAMARKS=30 ;;
  lv-riga)
    TAG=revierkarte-lv-riga; AREA="Irbenstraße und Rigaer Meerbusen, Ventspils bis Riga und Salacgrīva"
    W=21.45; S=56.90; E=24.45; N=57.90
    OSM="latvia estonia"; NO_BSH=1
    MIN_TILES_MB=20; MIN_SEAMARKS=60 ;;
  # Estland, Finnland, Åland (Watt'n Freund #4): Seezeichen aus OSM; OSM-Auszug vorbereitet (Geofabrik weist GitHub-Runner ab)
  ee-riga)
    TAG=revierkarte-ee-riga; AREA="Rigaer Meerbusen Nord, Ruhnu, Kihnu, Pärnu"
    W=22.90; S=57.70; E=24.60; N=58.45
    OSM="estonia latvia"; NO_BSH=1; OSM_SOURCE=prepared
    MIN_TILES_MB=8; MIN_SEAMARKS=30 ;;
  ee-nord)
    TAG=revierkarte-ee-nord; AREA="Hiiumaa, Tallinn bis Käsmu"
    W=22.30; S=58.85; E=26.40; N=59.75
    OSM="estonia"; NO_BSH=1; OSM_SOURCE=prepared
    MIN_TILES_MB=15; MIN_SEAMARKS=80 ;;
  fi-sued)
    TAG=revierkarte-fi-sued; AREA="Finnische Südküste, Hanko bis Helsinki"
    W=22.70; S=59.65; E=25.20; N=60.25
    OSM="finland"; NO_BSH=1; OSM_SOURCE=prepared
    MIN_TILES_MB=20; MIN_SEAMARKS=150 ;;
  aland)
    TAG=revierkarte-aland; AREA="Åland, Mariehamn bis Kumlinge und Signilskär"
    W=19.25; S=59.80; E=21.00; N=60.45
    OSM="finland"; NO_BSH=1; OSM_SOURCE=prepared
    MIN_TILES_MB=5; MIN_SEAMARKS=40 ;;
  fi-turku)
    TAG=revierkarte-fi-turku; AREA="Schärenmeer, Utö bis Turku"
    W=21.20; S=59.70; E=22.45; N=60.50
    OSM="finland"; NO_BSH=1; OSM_SOURCE=prepared
    MIN_TILES_MB=20; MIN_SEAMARKS=150 ;;
  # Finnische Westküste (Watt'n Freund #621)
  fi-west)
    TAG=revierkarte-fi-west; AREA="Finnische Westküste Süd, Kustavi bis Merikarvia"
    W=20.90; S=60.45; E=21.90; N=61.95
    OSM="finland"; NO_BSH=1; OSM_SOURCE=prepared
    MIN_TILES_MB=10; MIN_SEAMARKS=100 ;;
  fi-vaasa)
    TAG=revierkarte-fi-vaasa; AREA="Finnische Westküste Nord, Kristinestad bis Vaasa"
    W=20.80; S=61.90; E=21.90; N=63.25
    OSM="finland"; NO_BSH=1; OSM_SOURCE=prepared
    MIN_TILES_MB=10; MIN_SEAMARKS=100 ;;
  # Norwegen (Watt'n Freund #4): Seezeichen aus OSM; OSM-Auszug vorbereitet
  fi-kvarken)
    TAG=revierkarte-fi-kvarken; AREA="Kvarken und Bottenwiek Süd, Jakobstad, Kokkola bis Kalajoki"
    W=21.80; S=63.20; E=24.00; N=64.40
    OSM="finland"; NO_BSH=1; OSM_SOURCE=prepared
    MIN_TILES_MB=10; MIN_SEAMARKS=60 ;;
  fi-oulu)
    TAG=revierkarte-fi-oulu; AREA="Bottenwiek Nord, Raahe, Oulu, Kemi bis Tornio"
    W=23.90; S=64.35; E=25.80; N=66.00
    OSM="finland sweden"; NO_BSH=1; OSM_SOURCE=prepared
    MIN_TILES_MB=10; MIN_SEAMARKS=60 ;;
  ee-saaremaa)
    TAG=revierkarte-ee-saaremaa; AREA="Saaremaa, Muhu und Väinameri, Kuressaare bis Virtsu"
    W=21.75; S=57.85; E=23.80; N=58.75
    OSM="estonia"; NO_BSH=1; OSM_SOURCE=prepared
    # OSM kennt dort kaum Tonnen, gemessen am 31.12.2026: 28 Tonnen/Baken, 49 Feuer, 15 Wracks
    MIN_TILES_MB=10; MIN_SEAMARKS=25; MIN_LIGHTS=44 ;;
  dk-nord)
    TAG=revierkarte-dk-nord; AREA="Nordjütland, Skagen, Læsø und Frederikshavn"
    W=9.85; S=56.95; E=11.25; N=57.80
    OSM="denmark"; NO_BSH=1
    MIN_TILES_MB=10; MIN_SEAMARKS=80 ;;
  dk-limfjord)
    TAG=revierkarte-dk-limfjord; AREA="Limfjord, Thyborøn bis Hals, Jütlands Westküste bis Hvide Sande"
    W=8.05; S=55.95; E=10.40; N=57.20
    OSM="denmark"; NO_BSH=1
    MIN_TILES_MB=20; MIN_SEAMARKS=100 ;;
  dk-kattegat)
    TAG=revierkarte-dk-kattegat; AREA="Kattegat, Aarhus-Bucht, Djursland, Samsø bis Vejle, Anholt"
    W=9.50; S=55.65; E=11.60; N=56.80
    OSM="denmark"; NO_BSH=1
    MIN_TILES_MB=20; MIN_SEAMARKS=100 ;;
  dk-seeland-nord)
    TAG=revierkarte-dk-seeland-nord; AREA="Nordseeland, Isefjord, Roskilde, Sejerø und Kalundborg"
    W=10.90; S=55.45; E=12.25; N=56.05
    OSM="denmark"; NO_BSH=1
    MIN_TILES_MB=15; MIN_SEAMARKS=80 ;;
  se-gotland)
    TAG=revierkarte-se-gotland; AREA="Gotland, Visby, Slite und Fårösund"
    W=18.00; S=57.10; E=19.20; N=57.95
    OSM="sweden"; NO_BSH=1
    MIN_TILES_MB=8; MIN_SEAMARKS=30 ;;
  fi-ost)
    TAG=revierkarte-fi-ost; AREA="Finnische Südküste Ost, Porvoo bis Hamina"
    W=25.30; S=60.10; E=27.50; N=60.60
    OSM="finland"; NO_BSH=1; OSM_SOURCE=prepared
    MIN_TILES_MB=15; MIN_SEAMARKS=100 ;;
  lt)
    TAG=revierkarte-lt; AREA="Litauen, Klaipėda und Nida"
    W=20.90; S=55.25; E=21.25; N=55.80
    OSM="lithuania"; NO_BSH=1
    MIN_TILES_MB=2; MIN_SEAMARKS=15 ;;
  no-sued)
    TAG=revierkarte-no-sued; AREA="Norwegische Südküste, Mandal bis Larvik"
    W=7.30; S=57.95; E=10.25; N=59.12
    OSM="norway"; NO_BSH=1; OSM_SOURCE=prepared
    MIN_TILES_MB=20; MIN_SEAMARKS=150 ;;
  no-sorvest)
    TAG=revierkarte-no-sorvest; AREA="Lindesnes, Lista und Flekkefjord bis Egersund"
    W=5.55; S=57.90; E=7.35; N=58.60
    OSM="norway"; NO_BSH=1; OSM_SOURCE=prepared
    MIN_TILES_MB=20; MIN_SEAMARKS=100 ;;
  no-rogaland)
    TAG=revierkarte-no-rogaland; AREA="Jæren, Stavanger, Ryfylke und Karmøy bis Haugesund"
    W=4.90; S=58.60; E=6.40; N=59.60
    OSM="norway"; NO_BSH=1; OSM_SOURCE=prepared
    MIN_TILES_MB=20; MIN_SEAMARKS=200 ;;
  no-hordaland)
    TAG=revierkarte-no-hordaland; AREA="Sunnhordland, Bømlo, Stord und Bergen"
    W=4.60; S=59.60; E=6.20; N=60.80
    OSM="norway"; NO_BSH=1; OSM_SOURCE=prepared
    MIN_TILES_MB=20; MIN_SEAMARKS=200 ;;
  no-hardanger)
    TAG=revierkarte-no-hardanger; AREA="Hardangerfjord mit Sørfjord bis Odda und Eidfjord"
    W=5.90; S=59.95; E=7.20; N=60.65
    OSM="norway"; NO_BSH=1; OSM_SOURCE=prepared
    # OSM kennt dort kaum Tonnen, gemessen am 31.12.2026: 44 Tonnen/Baken, 10 Feuer, 0 Wracks
    MIN_TILES_MB=10; MIN_SEAMARKS=39; MIN_LIGHTS=9 ;;
  no-fjordane)
    TAG=revierkarte-no-fjordane; AREA="Küste von Fedje über Florø und Måløy bis Stad"
    W=4.40; S=60.80; E=5.60; N=62.20
    OSM="norway"; NO_BSH=1; OSM_SOURCE=prepared
    MIN_TILES_MB=10; MIN_SEAMARKS=50 ;;
  no-oslofjord)
    TAG=revierkarte-no-oslofjord; AREA="Oslofjord, Sandefjord und Hvaler bis Oslo"
    W=10.00; S=58.85; E=11.20; N=59.95
    OSM="norway sweden"; NO_BSH=1; OSM_SOURCE=prepared
    MIN_TILES_MB=20; MIN_SEAMARKS=300 ;;
  # Schweden (Watt'n Freund #570): Seezeichen aus OpenStreetMap
  se-west)
    TAG=revierkarte-se-west; AREA="Schwedische Westküste Süd, Båstad bis Göteborg"
    W=11.55; S=56.30; E=12.95; N=57.60
    OSM="sweden denmark"; NO_BSH=1
    MIN_TILES_MB=20; MIN_SEAMARKS=150 ;;
  se-bohus)
    TAG=revierkarte-se-bohus; AREA="Bohuslän, Göteborg bis Strömstad"
    W=10.90; S=57.55; E=12.05; N=59.15
    OSM="sweden norway"; NO_BSH=1
    MIN_TILES_MB=20; MIN_SEAMARKS=150 ;;
  se-blekinge)
    TAG=revierkarte-se-blekinge; AREA="Blekinge, Sölvesborg bis Kristianopel"
    W=14.55; S=55.90; E=16.30; N=56.45
    OSM="sweden"; NO_BSH=1
    MIN_TILES_MB=10; MIN_SEAMARKS=100 ;;
  se-kalmar)
    TAG=revierkarte-se-kalmar; AREA="Kalmarsund und Öland, Bergkvara bis Figeholm"
    W=15.90; S=56.20; E=17.20; N=57.45
    OSM="sweden"; NO_BSH=1
    MIN_TILES_MB=10; MIN_SEAMARKS=100 ;;
  se-ost)
    TAG=revierkarte-se-ost; AREA="Schwedische Ostküste, Västervik bis Nynäshamn"
    W=16.30; S=57.45; E=18.20; N=58.95
    OSM="sweden"; NO_BSH=1
    MIN_TILES_MB=15; MIN_SEAMARKS=150 ;;
  se-stockholm)
    TAG=revierkarte-se-stockholm; AREA="Stockholmer Schären, Nynäshamn bis Arholma"
    W=17.60; S=58.90; E=19.30; N=59.95
    OSM="sweden"; NO_BSH=1
    MIN_TILES_MB=20; MIN_SEAMARKS=200 ;;
  # Frankreich (Watt'n Freund #651): Seezeichen aus OpenStreetMap, keine BSH-Tiefenlinien
  fr-azur)
    TAG=revierkarte-fr-azur; AREA="Côte d'Azur, Menton und Monaco bis Toulon"
    W=5.70; S=42.95; E=7.60; N=43.85
    OSM="france/provence-alpes-cote-d-azur monaco italy/nord-ovest"; NO_BSH=1
    # OSM kennt dort kaum Tonnen, gemessen am 31.12.2026: 138 Tonnen/Baken, 114 Feuer, 14 Wracks
    MIN_TILES_MB=20; MIN_SEAMARKS=124; MIN_LIGHTS=102 ;;
  fr-provence)
    TAG=revierkarte-fr-provence; AREA="Provence, Toulon und Bandol bis Marseille"
    W=4.90; S=43.00; E=5.90; N=43.45
    OSM="france/provence-alpes-cote-d-azur"; NO_BSH=1
    # OSM kennt dort kaum Tonnen, gemessen am 31.12.2026: 72 Tonnen/Baken, 77 Feuer, 9 Wracks
    MIN_TILES_MB=20; MIN_SEAMARKS=64; MIN_LIGHTS=69 ;;
  fr-rhone)
    TAG=revierkarte-fr-rhone; AREA="Camargue und Étang de Berre, Port-Saint-Louis bis Saint-Chamas"
    W=4.40; S=43.30; E=5.25; N=43.60
    OSM="france/provence-alpes-cote-d-azur"; NO_BSH=1
    MIN_TILES_MB=10; MIN_SEAMARKS=50 ;;
  fr-corse)
    TAG=revierkarte-fr-corse; AREA="Korsika, Bastia, Calvi, Ajaccio, Bonifacio und Porto-Vecchio"
    W=8.50; S=41.30; E=9.60; N=43.05
    OSM="france/corse"; NO_BSH=1
    # OSM kennt dort kaum Tonnen, gemessen am 31.12.2026: 56 Tonnen/Baken, 55 Feuer, 6 Wracks
    MIN_TILES_MB=20; MIN_SEAMARKS=50; MIN_LIGHTS=49 ;;
  fr-occitanie)
    TAG=revierkarte-fr-occitanie; AREA="Languedoc-Roussillon, Port-Camargue und Sète bis Cerbère"
    W=2.95; S=42.40; E=4.25; N=43.62
    OSM="france/languedoc-roussillon spain/cataluna"; NO_BSH=1
    MIN_TILES_MB=20; MIN_SEAMARKS=100 ;;
  es-costabrava)
    TAG=revierkarte-es-costabrava; AREA="Costa Brava, Portbou bis Blanes"
    W=2.70; S=41.62; E=3.35; N=42.48
    OSM="spain/cataluna france/languedoc-roussillon"; NO_BSH=1
    MIN_TILES_MB=20; MIN_SEAMARKS=60 ;;  # OSM hat an der Costa Brava nur ≈ 90 Seezeichen (Stand 12/2026)
  es-barcelona)
    TAG=revierkarte-es-barcelona; AREA="Maresme, Barcelona und Garraf, Blanes bis Torredembarra"
    W=1.35; S=41.08; E=2.85; N=41.70
    OSM="spain/cataluna"; NO_BSH=1
    # OSM kennt dort kaum Tonnen, gemessen am 31.12.2026: 67 Tonnen/Baken, 45 Feuer, 0 Wracks
    MIN_TILES_MB=20; MIN_SEAMARKS=60; MIN_LIGHTS=40 ;;
  es-ebre)
    TAG=revierkarte-es-ebre; AREA="Tarragona, Costa Daurada und Ebro-Delta"
    W=0.45; S=40.48; E=1.45; N=41.18
    OSM="spain/cataluna spain/valencia"; NO_BSH=1
    MIN_TILES_MB=20; MIN_SEAMARKS=60 ;;
  es-azahar)
    TAG=revierkarte-es-azahar; AREA="Costa del Azahar und Valencia, Vinaròs bis Valencia"
    W=-0.45; S=39.30; E=0.65; N=40.60
    OSM="spain/valencia spain/aragon"; NO_BSH=1
    # OSM kennt dort kaum Tonnen, gemessen am 31.12.2026: 34 Tonnen/Baken, 51 Feuer, 0 Wracks
    MIN_TILES_MB=20; MIN_SEAMARKS=30; MIN_LIGHTS=45 ;;
  es-costablanca)
    TAG=revierkarte-es-costablanca; AREA="Valencia Süd und Costa Blanca, Gandia bis Pilar de la Horadada"
    W=-0.85; S=37.80; E=0.40; N=39.30
    OSM="spain/valencia spain/murcia"; NO_BSH=1
    # OSM kennt dort kaum Tonnen, gemessen am 31.12.2026: 34 Tonnen/Baken, 57 Feuer, 5 Wracks
    MIN_TILES_MB=20; MIN_SEAMARKS=30; MIN_LIGHTS=51 ;;
  es-murcia)
    TAG=revierkarte-es-murcia; AREA="Murcia, San Pedro del Pinatar bis Águilas"
    W=-1.75; S=37.30; E=-0.60; N=37.90
    OSM="spain/murcia spain/valencia spain/andalucia"; NO_BSH=1
    MIN_TILES_MB=15; MIN_SEAMARKS=30 ;;
  es-almeria)
    TAG=revierkarte-es-almeria; AREA="Almería, Villaricos bis Adra"
    W=-3.15; S=36.55; E=-1.55; N=37.45
    OSM="spain/andalucia"; NO_BSH=1
    # OSM kennt dort kaum Tonnen, gemessen am 31.12.2026: 6 Tonnen/Baken, 36 Feuer, 1 Wracks
    MIN_TILES_MB=15; MIN_SEAMARKS=5; MIN_LIGHTS=32 ;;
  es-costadelsol)
    TAG=revierkarte-es-costadelsol; AREA="Granada, Málaga und Costa del Sol, Motril bis La Línea"
    W=-5.45; S=36.05; E=-2.95; N=36.85
    OSM="spain/andalucia"; NO_BSH=1
    MIN_TILES_MB=15; MIN_SEAMARKS=30 ;;
  es-ibiza)
    TAG=revierkarte-es-ibiza; AREA="Ibiza und Formentera"
    W=1.10; S=38.60; E=1.70; N=39.15
    OSM="spain/islas-baleares"; NO_BSH=1
    # OSM kennt dort kaum Tonnen, gemessen am 31.12.2026: 17 Tonnen/Baken, 32 Feuer, 0 Wracks
    MIN_TILES_MB=8; MIN_SEAMARKS=15; MIN_LIGHTS=28 ;;
  es-mallorca)
    TAG=revierkarte-es-mallorca; AREA="Mallorca mit Cabrera"
    W=2.25; S=39.10; E=3.55; N=40.00
    OSM="spain/islas-baleares"; NO_BSH=1
    MIN_TILES_MB=15; MIN_SEAMARKS=40 ;;
  es-menorca)
    TAG=revierkarte-es-menorca; AREA="Menorca"
    W=3.75; S=39.78; E=4.36; N=40.12
    OSM="spain/islas-baleares"; NO_BSH=1
    # OSM kennt dort kaum Tonnen, gemessen am 31.12.2026: 5 Tonnen/Baken, 34 Feuer, 0 Wracks
    MIN_TILES_MB=8; MIN_SEAMARKS=4; MIN_LIGHTS=30 ;;
  it-ligurien)
    TAG=revierkarte-it-ligurien; AREA="Ligurien, Ventimiglia bis La Spezia"
    W=7.45; S=43.70; E=10.10; N=44.45
    OSM="italy/nord-ovest italy/centro france/provence-alpes-cote-d-azur monaco"; NO_BSH=1  # Ostrand 10,10 liegt in der Toskana
    MIN_TILES_MB=10; MIN_SEAMARKS=40 ;;
  it-toskana)
    TAG=revierkarte-it-toskana; AREA="Toskana, Carrara bis Argentario, Elba, Capraia und Giglio"
    W=9.75; S=42.30; E=11.35; N=44.10
    OSM="italy/centro italy/nord-ovest"; NO_BSH=1  # Rahmen reicht bis La Spezia (Ligurien); ohne nord-ovest dort leere Landkacheln
    MIN_TILES_MB=10; MIN_SEAMARKS=40 ;;
  hr-istrien)
    TAG=revierkarte-hr-istrien; AREA="Istrien und Slowenien, Koper bis Medulin"
    W=13.45; S=44.75; E=14.25; N=45.65
    OSM="croatia slovenia italy/nord-est"; NO_BSH=1  # Nordwestecke liegt im Golf von Triest (Italien)
    MIN_TILES_MB=8; MIN_SEAMARKS=40 ;;
  hr-kvarner)
    TAG=revierkarte-hr-kvarner; AREA="Kvarner, Rijeka bis Silba"
    W=13.86; S=44.28; E=14.98; N=45.38
    OSM="croatia"; NO_BSH=1
    MIN_TILES_MB=8; MIN_SEAMARKS=40 ;;
  hr-norddalmatien)
    TAG=revierkarte-hr-norddalmatien; AREA="Norddalmatien, Novalja bis Kap Ploča"
    W=14.58; S=43.44; E=16.04; N=44.62
    OSM="croatia"; NO_BSH=1
    MIN_TILES_MB=8; MIN_SEAMARKS=40 ;;
  hr-mitteldalmatien)
    TAG=revierkarte-hr-mitteldalmatien; AREA="Mitteldalmatien, Trogir bis Sućuraj"
    W=15.84; S=42.92; E=17.29; N=43.61
    OSM="croatia bosnia-herzegovina"; NO_BSH=1  # Neum (BiH) am Ostrand
    MIN_TILES_MB=8; MIN_SEAMARKS=40 ;;
  hr-sueddalmatien)
    TAG=revierkarte-hr-sueddalmatien; AREA="Süddalmatien, Korčula bis Cavtat"
    W=16.52; S=42.52; E=18.30; N=43.18
    OSM="croatia bosnia-herzegovina montenegro"; NO_BSH=1  # Neum (BiH), Bucht von Kotor (ME) am Südostrand
    # OSM kennt dort kaum Tonnen, gemessen am 31.12.2026: 20 Tonnen/Baken, 109 Feuer, 3 Wracks
    MIN_TILES_MB=8; MIN_SEAMARKS=18; MIN_LIGHTS=98 ;;
  # Griechenland (Watt'n Freund #651, Etappe G1 Ionisch): Seezeichen aus OSM, Tiefen nur EMODnet, alle Strecken ungeprüft
  gr-korfu)
    TAG=revierkarte-gr-korfu; AREA="Korfu, Paxos und Preveza"
    W=19.55; S=38.85; E=20.85; N=39.90
    OSM="greece albania"; NO_BSH=1  # albanische Küste gegenüber Korfu
    # OSM kennt dort kaum Tonnen, gemessen am 31.12.2026: 33 Tonnen/Baken, 36 Feuer, 7 Wracks
    MIN_TILES_MB=8; MIN_SEAMARKS=29; MIN_LIGHTS=32 ;;
  gr-ionisch)
    TAG=revierkarte-gr-ionisch; AREA="Lefkada, Meganisi, Ithaka, Kefalonia und Zakynthos"
    W=20.30; S=37.60; E=21.10; N=38.95
    OSM="greece"; NO_BSH=1
    # OSM kennt dort kaum Tonnen, gemessen am 31.12.2026: 48 Tonnen/Baken, 61 Feuer, 2 Wracks
    MIN_TILES_MB=8; MIN_SEAMARKS=43; MIN_LIGHTS=54 ;;
  gr-saronisch)
    TAG=revierkarte-gr-saronisch; AREA="Attika, Saronischer und Argolischer Golf"
    W=22.70; S=37.15; E=24.15; N=38.05
    OSM="greece"; NO_BSH=1
    # OSM kennt dort kaum Tonnen, gemessen am 31.12.2026: 63 Tonnen/Baken, 146 Feuer, 41 Wracks
    MIN_TILES_MB=8; MIN_SEAMARKS=56; MIN_LIGHTS=131 ;;
  gr-kykladen)
    TAG=revierkarte-gr-kykladen; AREA="Kykladen: Kythnos bis Amorgos"
    W=24.25; S=36.25; E=25.95; N=37.95
    OSM="greece"; NO_BSH=1
    # OSM kennt dort kaum Tonnen, gemessen am 31.12.2026: 59 Tonnen/Baken, 102 Feuer, 15 Wracks
    MIN_TILES_MB=8; MIN_SEAMARKS=53; MIN_LIGHTS=91 ;;
  gr-dodekanes)
    TAG=revierkarte-gr-dodekanes; AREA="Dodekanes: Leros bis Rhodos"
    W=26.40; S=35.85; E=28.30; N=37.45
    OSM="greece turkey"; NO_BSH=1
    # OSM kennt dort kaum Tonnen, gemessen am 31.12.2026: 24 Tonnen/Baken, 115 Feuer, 3 Wracks
    MIN_TILES_MB=8; MIN_SEAMARKS=21; MIN_LIGHTS=103 ;;
  gr-sporaden)
    TAG=revierkarte-gr-sporaden; AREA="Sporaden: Skyros bis Volos"
    W=22.80; S=37.90; E=24.85; N=39.45
    OSM="greece"; NO_BSH=1
    # OSM kennt dort kaum Tonnen, gemessen am 31.12.2026: 36 Tonnen/Baken, 176 Feuer, 24 Wracks
    MIN_TILES_MB=8; MIN_SEAMARKS=32; MIN_LIGHTS=158 ;;
  gr-chalkidiki)
    TAG=revierkarte-gr-chalkidiki; AREA="Chalkidiki, Thessaloniki, Thassos und Kavala"
    W=22.70; S=39.40; E=24.95; N=41.00
    OSM="greece"; NO_BSH=1
    # OSM kennt dort kaum Tonnen, gemessen am 31.12.2026: 12 Tonnen/Baken, 106 Feuer, 6 Wracks (frische OSM-Zählung gleich)
    MIN_TILES_MB=8; MIN_SEAMARKS=10; MIN_LIGHTS=95 ;;
  gr-limnos-lesbos)
    TAG=revierkarte-gr-limnos-lesbos; AREA="Limnos und Lesbos"
    W=24.85; S=38.75; E=26.75; N=40.15
    OSM="greece turkey"; NO_BSH=1
    # OSM kennt dort kaum Tonnen, gemessen am 31.12.2026: 2 Tonnen/Baken, 63 Feuer, 2 Wracks (frische OSM-Zählung gleich)
    MIN_TILES_MB=8; MIN_SEAMARKS=1; MIN_LIGHTS=56 ;;
  gr-chios-samos)
    TAG=revierkarte-gr-chios-samos; AREA="Chios, Ikaria und Samos"
    W=24.80; S=37.45; E=27.15; N=38.80
    OSM="greece turkey"; NO_BSH=1
    # OSM kennt dort kaum Tonnen, gemessen am 31.12.2026: 14 Tonnen/Baken, 120 Feuer, 1 Wracks (frische OSM-Zählung gleich)
    MIN_TILES_MB=8; MIN_SEAMARKS=12; MIN_LIGHTS=108 ;;
  gr-kreta)
    TAG=revierkarte-gr-kreta; AREA="Kreta: Chania bis Sitia"
    W=23.45; S=34.80; E=26.40; N=35.75
    OSM="greece"; NO_BSH=1
    # OSM kennt dort kaum Tonnen, gemessen am 02.01.2027 im Kartenbau: 3 Tonnen/Baken, 71 Feuer, 4 Wracks
    MIN_TILES_MB=8; MIN_SEAMARKS=3; MIN_LIGHTS=64 ;;
  it-sardinien)
    TAG=revierkarte-it-sardinien; AREA="Sardinien rundum mit La Maddalena, Sant'Antioco und San Pietro"
    W=8.10; S=38.80; E=9.90; N=41.35
    OSM="italy/isole"; NO_BSH=1  # Rahmen reicht bis Bonifacio (Korsika-Südspitze), Landkacheln dort leer
    # gemessen am 02.01.2027 im OSM-Auszug (netz-Bau): 71 Tonnen/Baken, 224 Feuer; Grenzen mit Abstand
    MIN_TILES_MB=10; MIN_SEAMARKS=45; MIN_LIGHTS=150 ;;
  it-sizilien)
    TAG=revierkarte-it-sizilien; AREA="Sizilien rundum mit Liparischen und Ägadischen Inseln, Ustica, Pantelleria, Linosa und Lampedusa"
    W=11.80; S=35.30; E=15.75; N=38.90
    OSM="italy/isole italy/sud malta"; NO_BSH=1  # Kalabrien (Straße von Messina) und Malta/Gozo liegen im Rahmen
    # gemessen am 02.01.2027 im netz-Vorbau: 242 Feuer, etwa 50 Tonnen/Baken; Grenzen mit Abstand (Kartenbau zählt anders)
    MIN_TILES_MB=10; MIN_SEAMARKS=30; MIN_LIGHTS=160 ;;
  cy-sued)
    TAG=revierkarte-cy-sued; AREA="Zypern Süd: Latchi bis Agia Napa"
    W=32.15; S=34.45; E=34.15; N=35.25
    OSM="cyprus"; NO_BSH=1
    # gemessen am 02.01.2027 im OSM-Auszug: 113 Tonnen/Baken, 45 Feuer, 37 Wracks; Grenzen mit Abstand, Kartenbau zählt etwas weniger
    MIN_TILES_MB=8; MIN_SEAMARKS=60; MIN_LIGHTS=30 ;;
  *) echo "Unbekanntes Revier: $REGION" >&2; exit 1 ;;
esac
BBOX=$W,$S,$E,$N
export TAG AREA MIN_TILES_MB MIN_SEAMARKS MIN_LIGHTS NO_BSH DEPTHS_TIMEOUT OSM_SOURCE
