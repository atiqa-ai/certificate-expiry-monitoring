# Requirements traceability and handover

Status as of December 9, 2026: **core lab implementation and functional validation demonstrated; formal review and submission pending.** No production access or execution. See [actual test results](test-results.md).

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
- Pending: final credential review and exposed webhook revocation, mentor inventory/renewal procedure review, PR submission and formal acceptance. Weekly check-in and escalation obligations remain; actual mentor communication is not established by the lab results.

## Submission

1. Confirm `git status` and `git check-ignore runtime/secrets/mattermost-url` before staging. Never stage runtime directories or secrets. Review staged diff and screenshots for sensitive content.
2. Use the mentor's assigned repository or an authorized personal lab repository. Branch from its default branch, commit source and actual evidence, push the feature branch and open the PR against the agreed base. Do not assume or create a production repository.
3. Use `.github/pull_request_template.md`. Include actual results and limitations, and ask the mentor to review the inventory. Record the review in `inventory/README.md` after confirmation.
4. Report actual status at weekly check-ins; raise milestones more than three days late. One-day technical completion does not waive these ground rules. Mentor sign-off cannot be claimed before receipt.
