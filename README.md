# Live Bahn Köln

A small web app that shows the positions of Cologne trams on a map. It is a plain Python service (standard library plus the
GTFS-realtime protobuf bindings) that serves a single-page map.

## How it works

- `build_data.py` compiles the GTFS **static** feed (`data/static.zip`) into `data/koeln.json`: trips, stops and line patterns
  for the tram lines.
- `server.py` serves `index.html`, `/api/network` (stops and line patterns) and `/api/live` (vehicles). It polls the free
  GTFS-realtime **Trip Updates** feed every 20 seconds.
- Vehicle positions are **estimates**: they are interpolated between scheduled stop coordinates using the real-time delays.
  The feed used here carries no vehicle GPS positions.
- `index.html` draws a map of the network and the moving vehicles.

More detail: [architecture](docs/ARCHITECTURE.md), [HTTP API](docs/API.md), [data and rebuild](docs/DATA.md),
[development and tests](docs/DEVELOPMENT.md), [known limitations](docs/KNOWN-LIMITATIONS.md).

## Run locally

```
python3 -m venv .venv
.venv/bin/pip install -r requirements.txt
mkdir -p data
curl -fsS -o data/static.zip https://download.gtfs.de/germany/nv_free/latest.zip
.venv/bin/python build_data.py          # about two minutes, writes data/koeln.json
LIVE_BAHN_PORT=18766 .venv/bin/python server.py
```

The server listens on a loopback address only. Run the tests with `python -m unittest discover -s tests -v`.

## Data and attribution

The datasets are **not** part of this repository (`data/` is ignored). Schedule and real-time data come from
[gtfs.de](https://gtfs.de), provided by DELFI e.V.; the feed's attribution file also credits OpenStreetMap contributors.

- The static GTFS feeds are published by gtfs.de under a Creative Commons licence; their feeds page links
  [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) (checked 2026-12-03). That licence requires credit to the
  publisher, a link to the licence, and an indication of changes: this app filters the feed to a few tram lines and
  derives estimated vehicle positions, and its UI says so.
- Terms for the real-time feed were not found on the pages that were checked: confirm them at gtfs.de before relying on
  it commercially or redistributing it.
- The source of the static data is a daily-generated "basic" feed that only covers the next 30 days; see
  [docs/DATA.md](docs/DATA.md).

## License

The source code is released under the [MIT License](LICENSE). The data is licensed separately by its publisher (above).

## Status

Work in progress; see [known limitations](docs/KNOWN-LIMITATIONS.md).
