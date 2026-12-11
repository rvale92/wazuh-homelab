# Scheduled tasks and forwarding — review only

## Existing deployment observed

- WSL-Keepalive runs `wsl.exe -d Ubuntu-22.04 -e sleep infinity`.
- WSL-Portproxy-Refresh runs the live CMD file under `C:\ProgramData\Wazuh`.
- The existing live script refreshes Wazuh TCP 443/1514/1515/55000/9200 on the Lenovo Tailscale address and separately refreshes monitoring 9090/3000 on all interfaces.

This package did not register, edit, export or execute any scheduled task. Existing task trigger/privilege settings were not exhaustively audited. Do not assume the presence of a task proves restart persistence.

## Proposed script behavior

`windows/refresh-portproxy.cmd` is a new reviewed copy, not the live file:

- Supply the actual assigned Tailscale IPv4 address as its first argument. No machine address is embedded.
- With no second argument it prints a preview and exits, without starting WSL or touching portproxy.
- `--apply` is required to make changes. It retries Ubuntu-22.04 address discovery and checks the Windows listener address is present before removing proxies.
- It refreshes only the five Wazuh TCP ports. It intentionally leaves monitoring 9090/3000 untouched instead of copying the live script's all-interface monitoring behavior.
- It reports an add failure and exits nonzero. netsh operations are not transactional: a later failure can leave some ports changed. Check and recover explicitly rather than assuming rollback.
- It does not edit firewall rules, start Tailscale, configure systemd, alter WSL settings or forward UDP 514.

The script has been reviewed statically, but **not executed under Windows cmd.exe** in this local-only staging task. No Windows runtime or reboot test is claimed. Use canonical numeric IPv4 notation without leading zeroes. The listener check depends on Windows netsh output and must be verified on the target locale before adoption.

## Future installation checklist — separate approval required

1. Record existing task definitions, portproxy entries and scoped firewall rules in a protected operator backup outside Git.
2. Confirm the configured Windows account owns Ubuntu-22.04. A SYSTEM task may not see a distribution registered to the interactive user.
3. Plan the keepalive task at logon under that account. Confirm the persistent wsl.exe session and Docker startup behavior; do not infer either from a registration success.
4. Review the refresh task's trigger/delay/retry policy. Tailscale and the WSL distribution must be ready; the address check fails closed if the chosen interface is absent.
5. For a future approved refresh task, use `cmd.exe` with arguments following this pattern, replacing the placeholder locally:

   `/d /c C:\ProgramData\Wazuh\refresh-portproxy.cmd <LENOVO_TAILSCALE_IP> --apply`

   Run with the privileges required by netsh. Do not paste a placeholder into a registered task. This is a proposed action, not an executed registration command.
6. Validate the preview, then apply only in an approved maintenance window. Read back all five entries, their listen addresses and the live WSL destination. Check allowed-client connectivity and firewall scope independently.
7. Plan an approved reboot/logon test and confirm task LastTaskResult, the keepalive process, WSL/Docker availability and end-to-end Wazuh connectivity. No such test was run for this draft.

If replacing the live script later, explicitly decide how monitoring proxy refresh will continue. This Wazuh-only copy is not a drop-in persistence replacement for the separate Prometheus/Grafana stack.
