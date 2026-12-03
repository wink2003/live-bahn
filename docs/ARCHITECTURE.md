# Architecture

```
 gtfs.de static feed (zip) ──► build_data.py ──► data/koeln.json ──┐
                                                                   ▼
 gtfs.de GTFS-RT Trip Updates ──(every 20 s)──► server.py ──► /api/live, /api/network ──► index.html (browser)
```

Everything is one small process and one HTML file; there is no database and no build step for the front end.

## Components

| Part | Role |
|---|---|
| `build_data.py` | Reads `data/static.zip`, keeps the tram routes (`route_type` 0) of one agency and a fixed list of line numbers, and writes `data/koeln.json` atomically (`.part` file, then rename). Prints `trips N stops N patterns N missing stops N`. |
| `server.py` | Loads `data/koeln.json` once at start. A background thread polls the real-time feed every 20 s and recomputes the vehicle list; a `ThreadingHTTPServer` serves the pages and two JSON endpoints. State is a single module-level dictionary. |
| `index.html` | One file with inline CSS and JavaScript. Fetches `/api/network` once and `/api/live` periodically and draws an SVG map. |

## How a vehicle position is estimated

The real-time feed has no GPS positions, only delays per trip. For each trip that is known from the static data and currently
running:

1. Take the scheduled arrival and departure at each stop and shift them by the reported delay (arrival/departure updates in the
   feed replace the schedule, and a delay propagates to later stops).
2. Skip cancelled trips and stops marked as skipped.
3. If *now* lies between the departure at stop *p* and the arrival at the next stop *q*, the vehicle is placed on the straight
   line between the two stops' coordinates, at the fraction of elapsed time.

The result is an estimate: vehicles move in straight lines between stops and ignore the real track geometry.

## Data lifetime

Trip identifiers in the real-time feed belong to the current timetable. `data/koeln.json` must therefore be rebuilt from a
static feed that covers the same timetable, and the process restarted to load it (see [DATA.md](DATA.md)). After a timetable
change an old `koeln.json` matches no trip and the map shows no vehicles.

## Process model and limits

- The server holds all state in memory; a restart takes a few seconds and starts with an empty vehicle list until the first poll.
- A failed poll keeps the previous vehicles and reports the error in `/api/live`.
- The real-time download is capped at 30 MB.
- The server binds to a loopback address; a reverse proxy is expected for any public exposure.
