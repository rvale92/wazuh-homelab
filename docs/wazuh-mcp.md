# Read-only Wazuh MCP integration

The inspected Mac installation uses npm package wazuh-mcp 2.1.0 and a launcher outside the Git tree. Its private environment file and enrollment-password file are not part of this package. Both were mode 0600 during the repository audit.

## Required private settings

Manager: WAZUH_URL, WAZUH_USERNAME, WAZUH_PASSWORD.
Indexer: WAZUH_INDEXER_URL, WAZUH_INDEXER_USERNAME, WAZUH_INDEXER_PASSWORD.
TLS flags in the installed package: WAZUH_VERIFY_SSL and WAZUH_INDEXER_VERIFY_SSL. A generic VERIFY_SSL variable is not a substitute. No values or environment file are exported here.

Use a dedicated least-privilege identity on each service; do not reuse administrator or dashboard accounts. The intended Manager permissions cover read-only agents, FIM/rootcheck/SCA, manager and cluster information. Indexer access is read-only to approved alert/vulnerability/monitoring/statistics indices with only the necessary cluster read permissions.

A client tool allowlist is defense in depth, not server-side RBAC. Inspect effective roles as well as assigned roles: a wildcard own_index mapping can confer write privileges even on an otherwise read-only account. Do not apply a whole security directory to repair one role mapping; such an operation can overwrite unrelated users and roles.

## TLS and transport

Prefer trusted certificates and hostname verification. The existing runbook records a self-signed/Tailscale exception; this documentation does not broaden or silently reproduce it. If verification is disabled, document the residual server-authentication risk separately. Tailscale connectivity does not itself verify the HTTPS application identity.

## Future verification gates

- Verify the actual pinned package and launcher configuration.
- Verify effective Manager/Indexer roles and read results.
- Treat any negative write-permission probe as a separate explicitly approved test; do not execute active-response actions as diagnostics.
- Do not publish tokens, enrollment secrets, client.keys, private certificates, role backups or raw MCP response logs.

No users, permissions, TLS settings or running MCP profiles were changed during staging.
