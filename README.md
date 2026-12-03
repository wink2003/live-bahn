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
- `index.html` draws a geographic map of the network and the moving vehicles.

## Run locally

```
python3 -m venv .venv
.venv/bin/pip install -r requirements.txt
mkdir -p data
curl -fsS -o data/static.zip https://download.gtfs.de/germany/nv_free/latest.zip
.venv/bin/python build_data.py          # about two minutes, writes data/koeln.json
LIVE_BAHN_PORT=18766 .venv/bin/python server.py
```

The server listens on a loopback address only. See [docs/DATA.md](docs/DATA.md) for the data files and a verified rebuild,
and [docs/KNOWN-LIMITATIONS.md](docs/KNOWN-LIMITATIONS.md) for what the app does not do yet.

## Data and attribution

The datasets are **not** part of this repository (`data/` is ignored). Schedule and real-time data come from
[gtfs.de](https://gtfs.de), provided by DELFI e.V.; the feed's attribution file also credits OpenStreetMap contributors.
Check the terms of use on gtfs.de before redistributing any of that data.

## Status

Work in progress. No open-source license has been selected yet.
