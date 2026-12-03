# Data: files and a verified rebuild

Runtime data is **not in Git** (`data/` is ignored).

## Files

| File | Size (bytes) | SHA-256 | Origin |
|---|---|---|---|
| `data/static.zip` | 335,246,691 | `9607dea21521e83c2e21b25ec82a69dc6e45439ded7b39a9437474a470490796` | GTFS static feed `latest-nv-free` from gtfs.de (DELFI e.V.): https://download.gtfs.de/germany/nv_free/latest.zip |
| `data/koeln.json` | 5,470,788 | `cbf992a03712cd32aee231a83e66679751ba796b4b820fdc4dd66227e41c95b9` | generated from `static.zip` by `build_data.py` |

## Rebuild (verified 2026-12-03)

`koeln.json` is a pure function of the static archive:

1. Download: `curl -fsS -o data/static.zip https://download.gtfs.de/germany/nv_free/latest.zip`.
   On 2026-12-03 the published file (Last-Modified 2026-11-28) was byte-identical to the archive in the table above.
   gtfs.de replaces `latest.zip` periodically; a different hash means a newer feed and a different `koeln.json` is expected.
2. Build: `python3 build_data.py` (standard library only). Measured: about 2 minutes, about 58 MB of memory, output
   `trips 5751 stops 530 patterns 141 missing stops 0`.
3. Check: with a matching archive hash, `sha256sum data/koeln.json` equals the value in the table.

## Gaps

- No scheduled refresh of the static feed: data ages until the archive is replaced and rebuilt.
