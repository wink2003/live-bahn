# LB-ARCH-ACCOUNT-01 — account separation and release readiness

Effective 2026-12-25. Addendum to [LB-ARCH-CLEAN-01](ROADMAP.md). Planning and acceptance requirements only; no execution authorization. Public-safe summary of the owner-provided account report; detailed operational evidence is retained privately.

## Autonomy boundary (binding)

Owner clarification 2026-12-26: Live-Bahn is autonomous. Its authorization, runtime, Release Manager, Control Center, backup, rollback and DR must work independently of Orbit. Live-Bahn and Orbit must have separate project coordination, agents, system users, groups, permissions and access boundaries. Neither project coordinates or accesses the other. External tools used by the owner/orchestrator are outside both project architectures and do not establish inter-project authority; their access controls remain binding. Orbit Guard/Passkey/A2 are not Live-Bahn acceptance or runtime dependencies. Verify Live-Bahn's own fail-closed, operation/artifact/scope-bound authorization and separate owner approvals. Missing Orbit integration alone is not a blocker. No production authorization.

## Architecture and evidence

Separate development/release preparation identities from non-interactive runtime identities and unrelated projects. Apply least privilege, explicit ownership, and scoped administrative authority. Runtime identities must not modify release code. Ordinary unrelated-project identities must not write development or release resources or administer the service. Privileged administration is a distinct trust boundary, not proof of isolation from administrators.

The supplied report describes successful initial account separation, service reachability, data-build and administrative-tool tests. These are reported results, not independent acceptance. First release under the new identity and post-reboot behavior remain unverified. Code transfer and publication integration are pending. Development toolchain availability and legacy path dependencies require reconciliation. No internal account names, identifiers, paths, command allowlists, access mechanisms, host details or private evidence are published here.

## Acceptance gates

| ID | Milestone | Requirement |
|---|---|---|
| ACCNT-01 | M2 | Adapt existing release preparation and transfer configuration to the dedicated identity; verify exact target and artifact identity in isolation. |
| ACCNT-02 | M2/M5 | Reconcile source histories, preserve both checkpoints, use a separate transfer branch; no automatic overwrite or force push. |
| ACCNT-03 | M3 | Remove obsolete identity/path dependencies from installer and preparation tooling; test ownership, permissions, clean install, uninstall, interruption recovery and DR. |
| ACCNT-04 | M4 | Independently verify least privilege and Live-Bahn's own authorization for every protected operation, including backup where protected, rollback and recovery. Reject missing, expired, mismatched or replayed authorization; bind exact artifact and scope at execution. Existing administrative approval alone is not evidence of qualified Live-Bahn authority. |
| ACCNT-05 | M5 | Read-only inventory of identities, ownership, effective permissions, dependencies and service boundaries; protect unknown resources. |
| ACCNT-06 | M6/M7/M8 | Preserve protected backup and isolated restore PASS before staging; first release under the dedicated identity must be supervised, separately authorized and reversible. |
| ACCNT-07 | M3/M10 | Verify isolated reboot recovery and actual service recovery at separately authorized runtime acceptance. |
| ACCNT-08 | M2/M3 | Qualify JS/browser tests and build dependencies locally or in an isolated lab; install server-side development tools only if demonstrated necessary and separately authorized. |
| ACCNT-09 | M2 | Verify source-control access and transfer without exposing credentials; owner handles any required authentication. |
| ACCNT-10 | M2/M3 | Additional development tooling is optional; no privilege expansion or additional spending merely to satisfy tooling preferences. |

## Sequence and rollback

Complete the independent local development loop, integrate these requirements, and qualify the exact candidate. Perform separately permitted read-only inventory and source reconciliation, verify authority, protect backups and prove isolated restore, then transfer and stage the clean installation. Keep current production serving until replacement is verified. Cutover requires separate owner authorization and supervised acceptance. Observe stability before separately authorized exact-manifest cleanup. No in-place upgrade or wildcard deletion.

Distinguish release rollback, installation rollback and account/permission rollback. Each requires its own scope, prerequisites, evidence and owner authorization. Account rollback is not routine release rollback; preserve accounts and refuse unsafe restoration when state has drifted. Private runbooks retain exact commands and paths.

## Development loop boundary

The ongoing local development loop may implement and test these requirements in an independent lab within its existing authorization. It must not access the server, modify canonical DEV or production, change active services or schedulers, incur additional costs, or bypass security gates. Lab PASS never substitutes for real runtime acceptance. Live-Bahn authority, actual transfer, first release and reboot acceptance remain pending until independently verified. No new dispatch or approval is implied by this addendum.
