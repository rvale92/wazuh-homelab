# Compose configuration boundary

This is a syntax-validated review template, **not a self-contained deployable stack**. All images remain pinned to 4.14.10. Named-volume declarations, container paths, dependencies, resource limits and restart policies are preserved from the inspected deployment.

## Sanitization changes

- Five password assignments now use three required environment variables: INDEXER_PASSWORD, API_PASSWORD and DASHBOARD_PASSWORD. Empty values fail interpolation; no password defaults exist.
- Service account names also come from .env. All account-name fields are empty in the example; choose identities consistent with the separately provisioned configuration.
- All existing configuration bind mounts now use the required absolute WAZUH_CONFIG_DIR. No external configuration contents are copied.
- Published ports explicitly use WSL_BIND_IP. The example retains 0.0.0.0 **inside WSL** because Windows portproxy must connect to the WSL address. This does not substitute for Windows-side Tailscale binding/firewall rules.
- The upstream UDP 514 mapping remains. Windows netsh TCP portproxy does not forward it; no UDP forwarding is introduced.

## External prerequisites — intentionally absent

WAZUH_CONFIG_DIR must contain the operator-reviewed, compatible files expected by the Compose mounts:

- wazuh_indexer_ssl_certs/: root-ca-manager.pem, root-ca.pem, wazuh.manager.pem, wazuh.manager-key.pem, wazuh.indexer.pem, wazuh.indexer-key.pem, admin.pem, admin-key.pem, wazuh.dashboard.pem, wazuh.dashboard-key.pem.
- wazuh_cluster/wazuh_manager.conf.
- wazuh_indexer/wazuh.indexer.yml and private internal_users.yml.
- wazuh_dashboard/opensearch_dashboards.yml and private wazuh.yml.

These include keys, password hashes or credential-bearing configuration. Provision them outside this repository using a separately approved workflow. Do not create empty placeholders that make deployment appear complete. Short bind syntax is retained; invoking up with missing sources could create directories where files are required. Check every file and ownership before any deployment.

## Credential consistency

An .env interpolation change does NOT update Indexer password hashes, the security index, existing API users or credential-bearing dashboard configuration. The values must match those private components. Do not generate new values and start the stack against existing volumes. Plan any rotation as a separate coordinated change with verified rollback.

The required-variable syntax prevents blank secrets. Use quoted .env values as appropriate; literal dollar signs and interpolation must be validated without printing resolved secrets. Shell variables can override .env values. Environment-based credentials remain visible to sufficiently privileged container/host inspection; .env is not a secret vault. Restrict the eventual .env to mode 0600 and its parent directory.

## Validation and deployment boundary

The review used local `docker compose ... config --quiet` with temporary, process-only validation values. No containers, networks or volumes were created. Passing config validates the model; it does not verify mounted files, runtime authentication, health, firewall isolation or reboot recovery.

No `up`, `down`, `pull`, `build`, credential-rotation or securityadmin command is authorized by this review. Preserve the deployed Compose project and volumes if a future migration is approved; a differently named staging directory can otherwise derive a different project name.

Documentation references: Docker Compose “Interpolation” and “Set, use, and manage variables … with interpolation”; Wazuh “Changing the default password of Wazuh users — Deployment on Docker”. Current upstream main may describe a newer credential model: this template deliberately follows the inspected 4.14.10 source, not upstream main.
