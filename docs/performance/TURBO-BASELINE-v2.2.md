# LIVE-BAHN-TURBO-01 — BEFORE checkpoint
2026-12-10; [Issue #2](https://github.com/wink2003/live-bahn/issues/2), [measured evidence](https://github.com/wink2003/live-bahn/issues/2#issuecomment-7596906238).
Local source HEAD 5fba9014218ba4b644bef95df023612ef8db45eb (not found in remote repository, HTTP 422). Archive branch based on remote main, not a source/deployment candidate. No optimization authorized yet.
Original report: Desktop/LIVE-BAHN-TURBO-baseline-2026-12-10T18-45-17-042Z.json (MacGateway denies Desktop access; raw JSON not archived yet).
Protocol: Node 26.13.1, playwright-core 1.65.2 in ~/.local/live-bahn-perf/node_modules, Chromium 159.0.8154.6, headed 1440x900 DPR1, manual login, local DEV port 18865, cold HTTP cache then warm, 20 cycles City→Studio→LED→SVG, settle 2000 ms, sample 1500 ms, final 35000 ms cooldown, 82 samples. Real visible #quick-layer-options [data-view-target] controls; verify internal and visible aria-pressed. No forced hidden clicks. Do not change protocol for AFTER comparison.
COMPLETE 82/82, zero frame/readiness timeouts, all visible, fresh live observed, all process metrics and source hashes available per report. Cold interface 1527 ms/live 1616 ms; warm 1672/1755 ms.
| Metric median / p95 | SVG | City | Studio | LED |
|---|---:|---:|---:|---:|
| FPS |27.39/30|29.68/32.99|28/30.33|27.69/29.33|
| CPU % |153.75/174.4|132.2/145.7|128.6/184.1|150.3/171|
| RSS MiB |2219.5/2329.28|2202.09/2317.02|2221.21/2330.52|2229.55/2322.91|
| GPU RSS MiB |326.57/338.89|323.39/337.36|322.13/335.95|323.65/336.8|
| Heap MiB |102.36/122.2|116.17/140.29|119.44/145.79|98.77/115.55|
| RAF/s |54.53/60.11|59.5/65.89|83.8/90.3|82.46/87.07|
| Readiness ms |580/632|595/667|623/726|584/622|
SVG start→cycle20→cooldown RSS 1490.38→2336.61→2563.41 MiB; GPU RSS 239.27→343.16→556.14; heap 56.74→114.88→130.37. Final 19 retained Studio tiles, rendering false, LED count 0, canvas delta +2, listeners +295, DOM -158, WebGL created +1/lost 0. RSS aggregate not unique physical memory, GPU RSS not VRAM, RAF FPS proxy, readiness proxy, retention not proof of unlimited leak.
Proposed future work: stop hidden renderers, bounded eviction of GPU resources, decouple live engine from SVG presentation, reduce per-frame computation, version static cache. Preserve visual geometry, shared live polling, safety gates, functional parity. Proposed targets (not acceptance promises): 50–60 FPS, final RSS ≤1600 MiB, GPU RSS ≤280 MiB, heap ≤75 MiB, SVG CPU ≤60%, final retained tiles 0, RSS growth ≤10%. No production changes, no deployment, no additional costs. The benchmark runner is archived and verified below. Raw JSON still needs owner-side byte-preserving transfer and review before any publication.

## Immutable runner checkpoint (refs #2)
- Runner: [live-bahn-turbo-baseline-v2.2.sh](./live-bahn-turbo-baseline-v2.2.sh)
- Checksum: [live-bahn-turbo-baseline-v2.2.sha256](./live-bahn-turbo-baseline-v2.2.sha256)
- Script commit: 50b92c5081bfe6d545df4460e0b47cc000d3439c
- SHA-256: 9f5006f4eb47a828ab45e19e5219b2b7f0aed017d6b595470400238542b1f4c5
- Git mode: 100755; verified exact readback against archived content and matching SHA-256 before advancing archive branch.
- Source: the previously supplied v2.2 Terminal block, transcribed as a shell file with a #!/bin/bash shebang; no deliberate benchmark logic or parameter changes. Original executed stdin was not persisted or independently hashed; byte identity with that actual Terminal execution cannot be independently established.
- The script deliberately preserves the original working directory, local endpoint :18865, environment, protocol and baseline label. For AFTER, run against the intended isolated candidate served at the same endpoint, verify runtime identity and distinguish reports by their recorded HEAD and filename timestamp. Do not silently change the runner.
- No benchmark rerun, optimization, deployment, merge or production change performed.
- Original JSON remains on the Mac Desktop. Repository visibility is PUBLIC; do not upload the raw JSON before reviewing for secrets and private identifiers. Preserve original bytes locally in the allowed workspace with SHA-256; publish only reviewed evidence if appropriate. This checkpoint does not yet include raw JSON or verified remote availability of the local source HEAD.

## Evidence closure — raw JSON verified (2026-12-10)
Owner copied the original Desktop JSON to the local workspace inbox, with cmp PASS and file mode 0600. MacGateway read all 597739 bytes; independently calculated SHA-256 matched the owner's original and copy:
`0df1ac4bc3ca067e2afa6a57361e42e2ec0d65207d9692ac03008691b0b9339a`.
Raw original remains private on Mac; public repository evidence is [baseline-v2.2-public.json](./evidence/baseline-v2.2-public.json), commit 4159c8588270a4f170e6dce53b44af9f7f06fa5d, SHA-256 `fbea37b8baabb034642368d11dacbf7a6c42adf53a7b69b6a78db4b7f946c980` (597120 bytes). Exact readback and SHA-256 PASS. Removed only listener (local account/process/device identifiers), browser.root_pid and git.status (local uncommitted file details); all 82 samples, 9 source hashes, quality flags, timings, network counters, retention, host configuration and HEAD retained. No obvious credential/token/cookie fields or values observed during string-field review. This public copy is deliberately not byte-identical to the raw original. Earlier pending evidence notes above are historical; this section supersedes them.
Status COMPLETE, 82/82, zero page errors, all quality flags true. Network totals: 146 requests, 612683456 encoded bytes (584.30 MiB); Live API 76 requests, 577005469 bytes (94.18%, mean 7592171 bytes/request); HTML 18355208 bytes; JS 14629374 bytes; 3D tiles 1843057 bytes; external 827761 bytes; JSON 14597 bytes; other 7990 bytes. Zero failed/canceled, one HTTP error in other bucket; exact status/path not retained. 9 external cache hits; no local cache hits recorded. Cold/warm HTML each 6117986 encoded body bytes and identical decoded size; local JS each 4876458 transferred bytes; Live API each about 7520868 bytes. Cold TTFB 4.8 ms / warm 8.4 ms. CDP encoded bytes are browser-observed network counters including login and full run, not server egress invoices. 
Future optimization should prioritize compact Live API payloads and static asset/cache separation alongside lifecycle/rendering work, subject to unchanged safety/functionality. No optimization or deployment started. Local source HEAD remains unverified remotely; script identity to original executed stdin remains unproven independently.
