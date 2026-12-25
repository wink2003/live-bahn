# Live-Bahn — canonical roadmap LB-ARCH-CLEAN-01

Effective 2026-12-24. Owner-directed planning baseline. Supersedes in-place upgrade as the target migration strategy, not existing security policies. This document grants no execution authorization.

## Milestones (ordered gates)

| ID | Outcome | Required acceptance |
|---|---|---|
| M1 | DEV READY | Finish INT-05R R1–R5: MapLibre worker routing, exact rollback baseline, backup and launcher hardening, isolated regression and recovery acceptance. Independent review, separately approved INT-05C, real runtime acceptance INT-06, final checkpoint INT-07. |
| M2 | CONTROL CENTER READY | Integrate existing panel with accepted DEV, exact release pins, verified restart and release preparation. Preserve security gates. |
| M3 | CLEAN INSTALL READY | Qualify clean installer, scoped uninstall, interruption recovery and DR in isolation; no reliance on legacy files. |
| M4 | AUTHORITY READY | Verify canonical authority for installation, prepare, promote, stop, cleanup, rollback and recovery. Guard, Passkey and A2 remain fail-closed. |
| M5 | PRODUCTION INVENTORY | Read-only inventory of files, units, dependencies, data, network, ownership and storage. Classify KEEP/MIGRATE/REPLACE/QUARANTINE/REMOVE/UNKNOWN. Unknown items are protected. |
| M6 | DISASTER RECOVERY READY | Protected complete backup outside cleanup scope; exact SHA256, metadata and private authentication state; isolated restore and functional DR PASS. |
| M7 | CLEAN INSTALL STAGED | Separately authorized clean installation, preferably isolated alongside existing production if inventory permits; no conflicting ports, shared writes or duplicate scheduler. Verify exact artifact and health. |
| M8 | PRODUCTION CUTOVER | Separately authorized controlled cutover, minimal measured downtime, public health acceptance, preserved rollback and stability observation. |
| M9 | LEGACY CLEANUP | Only after new production acceptance and stability: separately authorized exact SHA256-bound cleanup manifest. No wildcard deletion. Verify protected services afterwards. |
| M10 | PRODUCTION ACCEPTED | Functional map/schematic, live transport, auth/API, refresh, resources, restart, recovery readiness, final installation/cleanup/acceptance receipts and runbook. |

## Non-negotiable constraints

- Keep current production serving until verified replacement is ready. Do not delete it prematurely. Clean Native installation, not in-place upgrade.
- Preserve Orbit, ACC, Guard, A2, Gateway, DNS/TLS, unrelated services, routes and backups. Never weaken authorization or recovery gates.
- Separate read-only inspection from writes; require explicit operation-scoped approval and exact artifact binding for protected operations. No production changes merely because a milestone is listed here.
- Do not repeat completed audits without new evidence, redesign accepted components without a demonstrated defect, or deviate from this roadmap without owner approval.
- Optional after first accepted release: ACC mobile automation if a verified canonical Terminal route is available, cosmetic panel improvements, additional monitoring, further performance and 3D enhancements.
- Keep sensitive runtime evidence, credentials, private paths and internal security details out of this public repository.

## Account separation addendum (2026-12-25)

[LB-ARCH-ACCOUNT-01](ARCHITECTURE-ACCOUNTS.md) adds mandatory account-separation and release-readiness gates ACCNT-01–10 to M2–M8 and M10 without replacing any existing M1–M10 acceptance requirement. In particular, verify source reconciliation and dedicated release identity, installer ownership, canonical authority, protected backup/restore, supervised first release and reboot recovery. Keep private operational evidence outside this public repository.

The independent full local development loop is authorized only within its existing local scope. Real INT-06/07, actual server transfer, authority verification and production acceptance require their own evidence and approvals. No server execution or new task dispatch is authorized by this document.

## Current handover

M1 is active at INT-05R; implementation and independent acceptance are pending. INT-05C and production changes remain HOLD. Read actual task evidence before advancing; do not infer completion from dispatch. Future chats should read this document first, reconcile actual evidence, and continue the earliest unmet gate. Update progress only with verified receipts; preserve historical records.
