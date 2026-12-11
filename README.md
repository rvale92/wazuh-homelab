# Wazuh Homelab SIEM

A sanitized configuration/documentation package for the Lenovo M910q single-node **Wazuh v4.14.10** deployment, with WSL2/Docker, Windows portproxy persistence, Tailscale connectivity, Omada integration guidance, read-only Wazuh MCP guidance, and Agent Mission Control Phase 3 telemetry context.

## What This Project Does (In Simple Terms)

Think of this project as a **home security camera system, but for computers and network gear**.

- **What it watches:** My home computers (Mac mini and Windows machines) and network equipment (TP-Link Omada router/switches) continuously send activity and security logs to a central server running **Wazuh** on a dedicated **Lenovo M910q** mini PC.
- **How it works under the hood:** Because the Lenovo mini PC runs Windows, Wazuh runs inside a Linux environment (WSL2 + Docker) with a small Windows helper script (`refresh-portproxy.cmd`) that automatically reconnects network traffic after a reboot.
- **How everything stays connected:** A private **Tailscale** mesh network lets my devices and cloud dashboard securely communicate with the home SIEM server from anywhere without exposing it to the public internet.
- **Why it matters:** Instead of checking each computer or router manually when something breaks or looks suspicious, all security alerts, system health events, and login activity are collected, searchable, and monitored from one central dashboard.

## Architecture

```text
Mac mini and Windows endpoints                  srv2214198
  Wazuh agents                                 Agent Mission Control
  Omada controller log source                  adapter-health polling
  read-only MCP client                         telemetry + JSONL audit
              |                                      |
              | private Tailscale access              | ingestion snippets
              v                                      | not verified installed
Lenovo M910q / Windows                            .....+
  WSL keepalive task
  portproxy refresh task -> current WSL2 IPv4
              |
Ubuntu-22.04 / WSL2 -> Docker
  Wazuh manager 4.14.10
  Wazuh indexer 4.14.10
  Wazuh dashboard 4.14.10

Separate monitoring: Prometheus, Grafana and blackbox exporter
```

## Included files

- `docker-compose.yml`: adapted from the inspected deployment; image tags and service topology preserved, credentials parameterized, private configuration externalized.
- `.env.example`: empty account-name/password fields and non-secret configuration settings. No `.env` is supplied.
- `windows/refresh-portproxy.cmd`: parameterized Wazuh-only refresh script, with a no-change preview by default and explicit `--apply` gate.
- `docs/scheduled-tasks.md`: existing task actions, proposed installation/verification checklist and boot-order caveats.
- `docs/configuration.md`: required external files, credential consistency and validation/deployment boundaries.
- `docs/omada.md`: reviewed log collection, permissions, rule map and validation gates.
- `docs/wazuh-mcp.md`: dedicated read-only identities, effective RBAC, TLS settings and secret handling.
- `docs/agent-mission-control.md`: what Phase 3 provides and what remains unverified.
- `.gitignore`: deny-by-default publication allowlist plus secret/runtime/backup exclusions.
- `NOTICE.md` and `LICENSE`: provenance and upstream licensing.

## Compose and private prerequisites

This is **not a self-contained deployable stack or a disaster-recovery backup**. Certificates/private keys, Indexer password hashes, manager/dashboard configuration, enrolled-agent keys, logs and persistent volumes are deliberately absent.

`WAZUH_CONFIG_DIR` must point to a separately provisioned private configuration directory. `INDEXER_PASSWORD`, `API_PASSWORD` and `DASHBOARD_PASSWORD` are required and have no defaults. Environment values must match the existing users, Indexer security state and credential-bearing configuration; changing `.env` alone does not rotate those components.

The example `WSL_BIND_IP=0.0.0.0` applies **inside WSL**, allowing Windows portproxy to reach the WSL address. It is not an instruction to expose Wazuh on every Windows interface. The Windows side should retain the intended Tailscale address and scoped firewall policy. The retained UDP 514 mapping is not forwarded by TCP portproxy.

Do not run `docker compose up` from this review directory. A different derived Compose project can create conflicting containers/volumes. A future deployment requires separate approval, prepared private files, the correct production project/volume plan and live validation.

## Windows persistence

The inspected deployment uses WSL-Keepalive and WSL-Portproxy-Refresh. WSL addresses can change, so the refresh script resolves the current Ubuntu-22.04 address instead of storing a fixed destination.

The staged script handles TCP **443, 1514, 1515, 55000 and 9200**. Unlike the live script, it leaves monitoring **9090/3000** untouched. If adopted later, monitoring refresh needs an explicit separate plan. No scheduled task points at this staged copy.

The Windows script was statically reviewed only. No Windows execution, task registration, firewall modification or reboot test was performed.

## Omada, MCP and Agent Mission Control

Omada guidance describes collection through the Mac agent and processing by manager-side rules. Current protected agent configuration and live ingestion were not revalidated; this package makes no claim that the reviewed rules are loaded.

Wazuh MCP should use separate least-privilege Manager and Indexer identities. Client tool allowlists do not replace effective server-side RBAC. Private environment files and enrollment secrets remain outside Git.

**AMC Phase 3 polls Hermes/OpenClaw adapter health, not Wazuh alerts/API.** It provides telemetry, metrics and JSONL audit events. Its existing `deploy/wazuh` snippets are already in `rvale92/agent-mission-control`, but their end-to-end installation/ingestion was not established by the repository audit. This package neither pushes the VPS's pending Phase 6 commit nor changes AMC services.

## Security and configuration notes

- No literal password values, private-key/certificate contents, password hashes, or backup files are included in this repository.
- Keep your local `.env` file at mode `0600` and outside version control.
- Replace all upstream-default Wazuh credentials in your live `.env` and Wazuh MCP configuration before exposing services over your Tailscale tailnet.
