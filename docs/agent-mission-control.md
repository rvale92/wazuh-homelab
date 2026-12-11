# Agent Mission Control and SIEM integration

Source of truth for application code: `rvale92/agent-mission-control`, deployed at /opt/agent-mission-control on the VPS.

Phase 3 provides Hermes/OpenClaw adapter-health polling (30-second default), persisted health state, JSONL auditing, authenticated telemetry summary and Prometheus metrics endpoints. **It does not poll the Wazuh Manager/Indexer API for alerts.**

The application's deploy/wazuh directory already contains localfile, rule and optional decoder snippets. Its README and Phase 3 verification distinguish shipped snippets from installed/validated SIEM ingestion. The repository audit could not read the VPS's protected Wazuh agent configuration, so later installation remains unverified.

Do not duplicate those application files here without reviewing their source version and license. The eventual integration needs a readable JSONL source, a validated localfile collector, collision-free manager rules and per-file/event evidence. Audit-file existence is not proof of end-to-end ingestion.

The audit also found one local Phase 6 commit ahead of GitHub. It is outside this package's scope: no AMC commit, push, redeploy or Compose override change is included.
