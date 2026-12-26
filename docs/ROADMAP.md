# Live-Bahn — canonical roadmap LB-ARCH-CLEAN-03 — Fresh Native Installation

**ACTIVE — owner approved 2026-12-25.** Supersedes CLEAN-02 and CLEAN-01 as planning baselines, not their applicable Live-Bahn security policies. Owner accepts approximately 60 minutes of planned website downtime. Initial clean Native installation is a supervised, separately authorized agent-assisted operation; subsequent routine releases use Control Center. This document grants no execution authorization.

## Ordered gates

| ID | Outcome | Required acceptance |
|---|---|---|
| S1 | DEV READY | Finish relevant INT-05R R1–R5, independent review, separately approved INT-05C, real INT-06 runtime acceptance and INT-07 checkpoint. Verify live feed, Cologne/Bonn, map and schematic. |
| S2 | CONTROL CENTER READY | Existing panel integrated with accepted DEV; dedicated release identity, source reconciliation, exact release/launcher pins, qualified package, routine update, backup and rollback. |
| S3 | SERVER PREFLIGHT | Read-only inventory of files, units, dependencies, data, ownership, network and storage; KEEP/MIGRATE/REPLACE/QUARANTINE/REMOVE/UNKNOWN, unknown protected. Verify autonomous Live-Bahn authorization and agree exact installation plan. |
| S4 | CLEAN INSTALL | Protected complete backup outside cleanup scope, exact SHA256 and isolated functional restore/DR PASS before installation. Before downtime qualify exact package, fresh timetable and timed rehearsal. Separately authorize stop, exact SHA256-bound Live-Bahn-only cleanup and fresh installation from zero; no wildcard deletion. Preserve rollback outside cleanup scope. |
| S5 | PRODUCTION ACCEPTANCE | Separately authorized fresh production startup, measured downtime and tested rollback, HTTPS/auth/API/map/schematic/live Cologne/Bonn, refresh, resources, reboot and recovery; verify routine release and rollback under separate approvals. Observe stability and preserve rollback. |
| S6 | FINAL VERIFICATION | Verify absence of legacy components, protected services, stability, final receipts, checkpoint and runbook. Residual cleanup requires separate exact-manifest authorization. |

## Scope and evidence

- Preserve existing installer/uninstaller, migration engine, test results and checkpoints. Universal installation automation and its full repeat interruption matrix are deferred, not DEV blockers. Complete the already-running matrix without interruption; do not require a second full universal-installer matrix solely for DEV completion.
- Integrate only qualified changes needed for DEV, Control Center, routine release, backup and rollback. Preserve remaining work separately. Mark deferred or untested components DEFERRED / NOT TESTED, never PASS. Any component actually used for installation or release requires appropriate qualification.
- Finish local regression, package qualification and independent review of release scope; no redundant tests without technical need. Local lab PASS is not real runtime acceptance.
- [LB-ARCH-ACCOUNT-01](ARCHITECTURE-ACCOUNTS.md) remains mandatory: ACCNT-01–10 apply to the relevant S1–S6 operations; installer-specific automation may be deferred, but ownership, least privilege, source reconciliation, authority, protected backup/restore, supervised first release and reboot recovery are not waived.
- Preserve all CLEAN-01/02 safety constraints except explicitly superseded side-by-side and post-acceptance legacy cleanup ordering. Current production serves until authorized maintenance; verified backup and isolated functional DR PASS precede removal. Protect unknown items, Orbit, ACC, Online School, shared storage, unrelated services and backups. Preserve TLS and authentication securely. Set a rehearsal-derived rollback deadline within the approximately 60-minute target; abort and restore if gates fail. No new rights or spending without separate approval. Live-Bahn authorization remains fail-closed; exact operation/artifact/scope authorization is required. Unverified Live-Bahn authority remains HOLD. No server changes, new ACC dispatch, extra spending or approval bypass is authorized here.
- Continue the existing local Full DEV Loop within the narrowed scope. Read actual evidence before advancing; do not infer completion from dispatch. Keep sensitive operational evidence out of this public repository.


## Autonomy boundary (binding)

Owner clarification 2026-12-26: Live-Bahn is autonomous. Its authorization, runtime, Release Manager, Control Center, backup, rollback and DR must work independently of Orbit. Live-Bahn and Orbit must have separate project coordination, agents, system users, groups, permissions and access boundaries. Neither project coordinates or accesses the other. External tools used by the owner/orchestrator are outside both project architectures and do not establish inter-project authority; their access controls remain binding. Orbit Guard/Passkey/A2 are not Live-Bahn acceptance or runtime dependencies. Verify Live-Bahn's own fail-closed, operation/artifact/scope-bound authorization and separate owner approvals. Missing Orbit integration alone is not a blocker. No production authorization.

Historical references to mandatory Orbit integration are superseded; historical records below are retained unchanged.

## Historical baseline — LB-ARCH-CLEAN-02 (SUPERSEDED)

Original document preserved verbatim below, including CLEAN-01 history. Historical ordering is not active.

# Live-Bahn — canonical roadmap LB-ARCH-CLEAN-02

**ACTIVE — owner approved 2026-12-25.** Supersedes CLEAN-01 as the planning baseline, not its security policies. Initial clean Native installation is a supervised, separately authorized agent-assisted operation; subsequent routine releases use Control Center. This document grants no execution authorization.

## Ordered gates

| ID | Outcome | Required acceptance |
|---|---|---|
| S1 | DEV READY | Finish relevant INT-05R R1–R5, independent review, separately approved INT-05C, real INT-06 runtime acceptance and INT-07 checkpoint. Verify live feed, Cologne/Bonn, map and schematic. |
| S2 | CONTROL CENTER READY | Existing panel integrated with accepted DEV; dedicated release identity, source reconciliation, exact release/launcher pins, qualified package, routine update, backup and rollback. |
| S3 | SERVER PREFLIGHT | Read-only inventory of files, units, dependencies, data, ownership, network and storage; KEEP/MIGRATE/REPLACE/QUARANTINE/REMOVE/UNKNOWN, unknown protected. Verify canonical Guard/Passkey/A2 and agree exact installation plan. |
| S4 | CLEAN INSTALL | Protected complete backup outside cleanup scope, exact SHA256 and isolated functional restore/DR PASS before installation. Separately authorized supervised agent-assisted clean Native installation, preferably side-by-side; no conflicting ports, shared writes or duplicate scheduler. Preserve existing production until verified replacement. |
| S5 | PRODUCTION ACCEPTANCE | Separately authorized reversible cutover, measured downtime, HTTPS/auth/API/map/schematic/live Cologne/Bonn, refresh, resources, reboot and recovery; verify routine release and rollback under separate approvals. Observe stability and preserve rollback. |
| S6 | FINAL CLEANUP | Only after acceptance and stability, separately authorized exact SHA256-bound cleanup manifest, no wildcard deletion; verify protected services, final receipts, checkpoint and runbook. |

## Scope and evidence

- Preserve existing installer/uninstaller, migration engine, test results and checkpoints. Universal installation automation and its full repeat interruption matrix are deferred, not DEV blockers. Complete the already-running matrix without interruption; do not require a second full universal-installer matrix solely for DEV completion.
- Integrate only qualified changes needed for DEV, Control Center, routine release, backup and rollback. Preserve remaining work separately. Mark deferred or untested components DEFERRED / NOT TESTED, never PASS. Any component actually used for installation or release requires appropriate qualification.
- Finish local regression, package qualification and independent review of release scope; no redundant tests without technical need. Local lab PASS is not real runtime acceptance.
- [LB-ARCH-ACCOUNT-01](ARCHITECTURE-ACCOUNTS.md) remains mandatory: ACCNT-01–10 apply to the relevant S1–S6 operations; installer-specific automation may be deferred, but ownership, least privilege, source reconciliation, authority, protected backup/restore, supervised first release and reboot recovery are not waived.
- Preserve all CLEAN-01 non-negotiable safety constraints below. Guard, Passkey and A2 remain fail-closed; exact operation/artifact/scope authorization is required. External authority blockers remain HOLD. No server changes, new ACC dispatch, extra spending or approval bypass is authorized here.
- Continue the existing local Full DEV Loop within the narrowed scope. Read actual evidence before advancing; do not infer completion from dispatch. Keep sensitive operational evidence out of this public repository.

## Historical baseline — LB-ARCH-CLEAN-01 (SUPERSEDED)

The following original roadmap is preserved verbatim for history. Its milestone ordering and historical handover are not the active plan; its non-negotiable safety constraints remain applicable.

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
