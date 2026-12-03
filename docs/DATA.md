# Data: files, licence, validity and a verified rebuild

Runtime data is **not in Git** (`data/` is ignored).

## Files

| File | Size (bytes) | SHA-256 | Origin |
|---|---|---|---|
| `data/static.zip` | 335,246,691 | `9607dea21521e83c2e21b25ec82a69dc6e45439ded7b39a9437474a470490796` | GTFS static feed `latest-nv-free` from gtfs.de (DELFI e.V.): https://download.gtfs.de/germany/nv_free/latest.zip |
| `data/koeln.json` | 5,470,788 | `cbf992a03712cd32aee231a83e66679751ba796b4b820fdc4dd66227e41c95b9` | generated from `static.zip` by `build_data.py` |

The values are those of the feed published on 2026-11-28; a newer feed has other hashes.

## Licence and attribution

gtfs.de states that its free feeds are published under a Creative Commons licence and links
[CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) (checked 2026-12-03). Practical consequences:

- credit the publisher: *GTFS.de, data provided by DELFI e.V.* (the feed's own `attributions.txt` also lists OpenStreetMap contributors);
- link the licence;
- say that the data was changed: the app keeps only a few tram lines and derives estimated vehicle positions.

The app's UI footer carries this credit. The terms of the real-time feed were not found on the pages checked.

## Validity: the free feed covers only 30 days

gtfs.de describes the free "basic" feeds as generated daily and covering **the next 30 days**. The archive used on 2026-12-03
contains service dates 2026-11-28 to 2026-12-28, and the tram services extracted from it end on **2026-12-12**: the annual
timetable change is expected on 2026-12-13 (the second Sunday of December, consistent with the calendar ending the day before). Trip identifiers in the real-time feed belong to the current timetable, so an old
`koeln.json` stops matching any trip after a timetable change and the map shows no vehicles. Rebuild from a fresh feed
regularly (daily is fine) and again right after every timetable change.

## Rebuild (verified 2026-12-03)

`koeln.json` is a pure function of the static archive:

1. Download: `curl -fsS -o data/static.zip https://download.gtfs.de/germany/nv_free/latest.zip`.
   On 2026-12-03 the published file (Last-Modified 2026-11-28) was byte-identical to the archive in the table above.
   A different hash means a newer feed and a different `koeln.json` is expected.
2. Build: `python3 build_data.py` (standard library only). Measured: about 2 minutes, about 58 MB of memory, output
   `trips 5751 stops 530 patterns 141 missing stops 0`.
3. Check: with a matching archive hash, `sha256sum data/koeln.json` equals the value in the table.
4. Restart the server so it loads the new file (it reads `koeln.json` once at start).

Sanity checks worth automating before swapping a new file in: trips, stops and patterns above a floor (here 1000 / 300 / 50),
`missing stops 0`, and a service calendar that extends at least a few days into the future.
