# Omada ingestion — reviewed design, no configuration applied

The established lab design tails the Omada controller server.log through the Mac Wazuh agent and processes it on the Lenovo manager. The protected Mac agent configuration was not readable during the repository audit; current ingestion is therefore **not certified** by this package.

## Files and permissions

Use a localfile stanza inside the existing ossec_config root, with log_format=syslog and only-future-events=yes. Resolve the actual controller log path locally rather than publishing a personal home path. Do not collect the controller database, credentials, or unrelated private logs.

The Wazuh service account needs traversal on each parent and read access to server.log. A readable file under a nontraversable directory is insufficient. If permissions need adjustment, propose narrow ACLs separately; do not make the home directory world-accessible or add broad group membership.

## Manager rule review

The established rule map is INFO -> 100010/level 0, WARN -> 100011/level 7, ERROR -> 100012/level 10, FATAL -> 100013/level 10. Keep decoder/rule files on the manager, not the endpoint. Check the live rule-ID namespace before installing anything.

For the previously reviewed Omada format, literal severity substrings such as ` WARN [` were used. A substring classifier can over-classify if that token appears in message text. Do not replace the pattern with an assumed regex without testing the chosen decoder engine/version.

This staging package intentionally contains documentation only, not purported exports of protected installed rules. Any later XML export requires source review and manager validation.

## Required future evidence

- Agent configuration syntax validation before a reload.
- Manager syntax validation and wazuh-logtest using representative INFO, WARN, ERROR and FATAL lines; assert exact rule IDs/levels.
- Agent logcollector per-file counters increasing, with no drops.
- A controlled actionable event appearing in the expected alert stream.

An INFO rule at level 0 is intentionally suppressed. Zero alerts does not establish that ingestion works. No reloads, test events or permission changes were performed for this package.
