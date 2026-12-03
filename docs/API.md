# HTTP API

The server listens on a loopback address (`LIVE_BAHN_PORT`, default `18766`). All responses are UTF-8; JSON endpoints send
`Cache-Control: no-store`. Only `GET` is implemented; every other path answers `404`.

## `GET /`

The single-page map (`text/html`).

## `GET /api/network`

The static network built from the GTFS feed. Large (a few MB) and unchanging between rebuilds: fetch it once.

```json
{
  "stops": { "<stop_id>": ["<stop name>", 50.94, 6.95] },
  "patterns": [ ["<line>", ["<stop_id>", "<stop_id>"], 42] ]
}
```

- `stops`: stop id → `[name, latitude, longitude]`; only stops used by the included lines.
- `patterns`: distinct stop sequences per line as `[line, stop ids in order, number of trips using the pattern]`.

## `GET /api/live`

The current estimated vehicles.

```json
{
  "vehicles": [
    { "id": "<trip_id>", "line": "1", "headsign": "Weiden West", "lat": 50.94, "lon": 6.95, "next": "Neumarkt", "delay": 60 }
  ],
  "timestamp": 1796300000,
  "error": null
}
```

| Field | Meaning |
|---|---|
| `vehicles[].id` | GTFS `trip_id`. |
| `vehicles[].line` | Line number. |
| `vehicles[].headsign` | Trip headsign. |
| `vehicles[].lat`, `lon` | Estimated position, interpolated between two stops (see [ARCHITECTURE.md](ARCHITECTURE.md)). |
| `vehicles[].next` | Name of the next stop. |
| `vehicles[].delay` | Current delay in seconds (negative = early). |
| `timestamp` | Timestamp of the real-time feed in Unix seconds; `0` before the first successful poll. |
| `error` | `null`, `"initializing"` before the first poll, or the text of the last poll error. On error the previous `vehicles` are kept. |

A healthy deployment shows `timestamp` advancing; monitoring should alert when it stops moving, not only when the request fails.
