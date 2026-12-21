# Requirements traceability and handover

Status as of December 10, 2026: **mentor review received; requested technical changes implemented and validated in the lab; final acceptance pending.** No production access or execution. See [actual test results](test-results.md).

| Original criterion | Repository implementation | Required verification |
|---|---|---|
| Lab-only | Compose fixtures; local runtime | Confirm VM and lab Mattermost |
| Inventory template | inventory/certificate-inventory-template.csv | Review fields and commit |
| Public, S3, Vault, Consul, Nomad | inventory/lab-certificates.csv; lab/nginx.conf | Eight IDs and five representative endpoints |
| Owner and renewal method | Inventory metadata; runbook | Mentor checks example mapping |
| Blackbox exporter | blackbox/blackbox.yml; Compose | Five successful TLS probes |
| X.509 exporter | x509/config.yml; Compose | Three expiry metrics |
| Scrape expiry | prometheus/prometheus.yml | Match actual OpenSSL timestamps |
| 21, 7, 1 days | prometheus/rules; tests | Deterministic boundaries and live alerts |
| Mattermost notifications | alertmanager/alertmanager.yml | Actual firing and resolved messages |
| Short-lived self-signed cert | scripts/demo.sh; generator | File fixture triggers critical alert |
| Grafana panel | grafana dashboard and provisioning | Visual confirmation of both sources, sorted by urgency |
| Certbot, Vault PKI, manual | docs/RUNBOOK.md | Review all three procedures |
| Re-run by another engineer | scripts/setup.sh; README | Fresh checkout setup succeeds |
| Deliberate fault and fix | scripts/demo.sh | Before/after evidence and resolution |
| Pull request + runbook | source and PR template | Submit PR, mentor review |
| Weekly check-in and >3 days late escalation | This handover section | Actual mentor communication |

## Observed acceptance results

- Eight lab inventory entries, six scrape targets and five TLS probes verified; endpoint and file expiry metrics observed.
- All three alert thresholds fired; Mattermost firing and resolved messages observed across all severities; Grafana risk and recovered states captured.
- One-day self-signed fixture and five-certificate recovery demonstrated; all eight dependencies returned to healthy status.
- Clean-source one-command deployment and original stack restoration passed on the existing VM; individual exporter automatic restart verified.
- Mentor reviewed the inventory, implementation and renewal runbook in [PR #1](https://github.com/atiqa-ai/certificate-expiry-monitoring/pull/1) and requested two improvements. Final acceptance, production-owner approval, and confirmation of credential review/revocation remain pending. Weekly check-in and escalation obligations remain.

## Mentor review follow-up — December 10, 2026

| Requested change | Verified evidence |
|---|---|
| Endpoint probe failure | [Historical firing](../evidence/test-output/review-all-historical-health-alerts.txt): five endpoint IDs |
| Blackbox and X.509 scrape failure | Same historical query: five endpoint scrapes and one X.509 scrape; [Mattermost](../evidence/screenshots/15-mattermost-exporter-firing-resolved.png) |
| File read error (version-compatible metric) | [Invalid file test](../evidence/test-output/review-invalid-certificate-test.txt); [notifications](../evidence/screenshots/16-mattermost-certificate-file-error.png) |
| Persistent missing metric (additional safeguard) | [Missing file test](../evidence/test-output/review-certificate-file-failure.txt) |
| Promtool tests | [Final validation](../evidence/test-output/review-final-validation.txt) |
| New firing notification | [Mattermost evidence](../evidence/screenshots/15-mattermost-exporter-firing-resolved.png) |
| All four expiry colors; probe/scrape status; active alerts | [Three-panel dashboard](../evidence/screenshots/31-grafana-all-thresholds-and-active-alerts.png) |
| Provisioned dashboard and final recovery | [Final health check](../evidence/test-output/review-final-health-check.txt); existing repository provisioning retained |

All mandatory technical changes demonstrated in the lab. Optional merge into main is deferred until mentor approval.

## Submission

1. Confirm `git status` and `git check-ignore runtime/secrets/mattermost-url` before staging. Never stage runtime directories or secrets. Review staged diff and screenshots for sensitive content.
2. Update the existing feature branch `feature/certificate-expiry-monitoring` and [PR #1](https://github.com/atiqa-ai/certificate-expiry-monitoring/pull/1); do not create a duplicate PR. Merge only after approval.
3. Include actual review-phase results and limitations in the existing PR; request re-review and record final acceptance only after confirmation.
4. Report actual status at weekly check-ins; raise milestones more than three days late. One-day technical completion does not waive these ground rules. Mentor sign-off cannot be claimed before receipt.
