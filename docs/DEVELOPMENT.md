# Development

## Layout

| Path | Purpose |
|---|---|
| `server.py` | HTTP server and real-time poller |
| `build_data.py` | GTFS static feed → `data/koeln.json` |
| `index.html` | the whole front end |
| `requirements.txt` | pinned runtime dependencies (GTFS-realtime bindings, protobuf) |
| `tests/` | unit tests (standard-library `unittest`, no network) |
| `docs/` | documentation |

## Setup

```
python3 -m venv .venv
.venv/bin/pip install -r requirements.txt
```

Python 3.12 is what the project is run and tested with. Virtual environments are machine-specific: recreate, never copy.

## Tests

```
.venv/bin/python -m unittest discover -s tests -v
```

- `tests/test_build_data.py` builds `koeln.json` from a tiny synthetic GTFS feed and checks which trips and stops are kept.
- `tests/test_server.py` starts the HTTP handler on an ephemeral port against a minimal data file and checks `/`, `/api/network`,
  `/api/live`, 404 handling and the GTFS time parser.
- `tests/gtfs_fixture.py` creates the synthetic feed. No test needs the real feed or network access.

The workflow in `.github/workflows/ci.yml` runs the same commands on every push to `main` and on pull requests. Its third-party
actions are pinned to full commit SHAs and the job has read-only repository permissions.

## Conventions

- Keep the runtime dependency-free beyond `requirements.txt`; the code is deliberately small and dense.
- Never commit `data/`, virtual environments, GTFS archives, generated feeds or credentials.
- `build_data.py` must stay deterministic: the same archive must produce a byte-identical `koeln.json` (documented in
  [DATA.md](DATA.md)); change it only together with the expected values there.
- A change that alters `/api/live` or `/api/network` needs [API.md](API.md) updated in the same commit.
