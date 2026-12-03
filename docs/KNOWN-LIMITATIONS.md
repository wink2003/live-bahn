# Current limitations

- The displayed map is geographic, not the schematic KVB network diagram; exact line geometry and emphasis of central Cologne remain future work.
- Vehicle markers are estimated by interpolation between static GTFS stop coordinates, adjusted with GTFS-RT Trip Updates. The upstream feed used here does not provide Vehicle Position records to this app, so there is no direct GPS confirmation.
- Automatic data refresh is implemented in the running process with a 20-second polling loop. A failed poll retains prior vehicle data and reports an error in the API; monitor freshness rather than assuming every response is current.
- The static GTFS data has no built-in refresh: `koeln.json` is loaded once at start and must be rebuilt from a fresh feed (and the process restarted). The free feed covers only the next 30 days, so an unattended deployment stops showing vehicles after a timetable change (see [DATA.md](DATA.md)).
- Only `GET` is implemented: `HEAD /` returns 501 because the request handler does not implement `do_HEAD`.
- Terms of use of the real-time feed have not been verified (see the README).
