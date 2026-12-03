# Current limitations

- The displayed map is geographic, not the schematic KVB network diagram; exact line geometry and emphasis of central Cologne remain future work.
- Vehicle markers are estimated by interpolation between static GTFS stop coordinates, adjusted with GTFS-RT Trip Updates. The upstream feed used here does not provide Vehicle Position records to this app, so there is no direct GPS confirmation.
- Automatic data refresh is implemented in the running process with a 20-second polling loop. A failed poll retains prior vehicle data and reports an error in the API; monitor freshness rather than assuming every response is current.
- GTFS static data is supplied as a local archive and currently has no scheduled automated download job.
- `HEAD /` returns 501 because the request handler does not implement `do_HEAD`. Browser GET requests work normally.
