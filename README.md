# Certificate Expiry Monitoring

An expired internal TLS certificate can interrupt dependent services and backups. This lab demonstrates a certificate inventory, endpoint and file expiry monitoring, 21/7/1-day notifications, and documented renewal and recovery. It is a lab-only implementation for engineer handover, not a production deployment.

## Architecture

```mermaid
flowchart LR
  A[Five representative HTTPS endpoints] --> B[Blackbox Exporter]
  C[Three certificate files] --> D[X.509 Certificate Exporter]
  B --> P[Prometheus]
  D --> P
  P --> M[Alertmanager]
  M --> MM[Mattermost lab webhook]
  P --> G[Grafana]
```

The NGINX TLS fixtures represent public domain, S3, Vault, Consul and Nomad endpoints; they do not run those actual applications. The internal CA is shared by the lab HTTPS endpoints; two file-only self-signed certificates represent client dependencies. Monitoring detects the earliest expiry in each endpoint chain or configured file bundle, keyed by inventory ID. No private key is mounted into either exporter.

## Prerequisites

- An Ubuntu lab VM with Docker Engine, Docker Compose v2, OpenSSL, Python 3.9+, curl and Git. Docker access for your user, outbound access to image registries and access to your **own lab** Mattermost incoming webhook.
- Confirm free resources and ports before setup. Stop other lab stacks if necessary; do not modify unrelated workloads. Docker images are version-selected in `compose.yaml` (NGINX uses a minor-series tag); record actual image digests in the test evidence after pulling.
- Create/reuse a lab Mattermost channel and incoming webhook (Integrations → Incoming Webhooks). The URL must be reachable **from the Alertmanager container**, not just from your browser. If Mattermost runs on the VM host, use `http://host.docker.internal:<port>/hooks/<token>` only if its listening interface permits Docker access. `localhost` inside Alertmanager is not the host. Use HTTPS where available; do not disable TLS validation. A webhook token is a secret. Never use a Glynac URL or credential.
- Optional port overrides: copy `.env.example` to `.env` and change numeric port values if needed. All UIs bind to loopback. For a remote lab VM, forward ports over SSH rather than exposing unauthenticated monitoring UIs.

## One-command setup

From the repository root on your lab VM:

```bash
bash scripts/setup.sh
```

The script prompts privately for the lab webhook, generates a local CA, TLS fixtures and Grafana password, creates the live inventory, pulls images, validates Compose/Prometheus/Alertmanager configuration, runs deterministic alert tests, starts the stack and checks live coverage. Non-interactive setup requires the webhook file to be populated first under an owner-only `runtime/secrets/` directory. Do not commit runtime files. A second setup preserves existing certificates and the Grafana password; it does not undo the injected scenario. If a generated key/certificate pair is incomplete, setup stops for inspection rather than silently replacing it.

Default local interfaces:

| Component | URL |
|---|---|
| Prometheus | http://127.0.0.1:19090 |
| Alertmanager | http://127.0.0.1:19093 |
| Blackbox Exporter | http://127.0.0.1:19115 |
| X.509 Exporter | http://127.0.0.1:19793/metrics |
| Grafana | http://127.0.0.1:13000 |

Grafana username: `admin`; initial password is in `runtime/secrets/grafana-password`. Keep it out of screenshots. A persisted Grafana data volume retains its configured password. If on a different computer, tunnel e.g. `ssh -L 13000:127.0.0.1:13000 <lab-user>@<lab-vm>` and open the same local URL.

## Inventory and monitoring

- `inventory/certificate-inventory-template.csv`: blank inventory template for mentor and engineer review.
- `inventory/lab-certificates.csv`: eight example entries with owners, intended renewal methods and monitoring mappings. Mentor review is recorded in `inventory/README.md`; final acceptance remains pending.
- `runtime/inventory-status.csv`: generated actual metadata (issuer, expiry UTC, serial) after setup/renewal. Run `bash scripts/inventory-status.sh` to refresh.
- `prometheus/targets/tls-endpoints.yml` defines the HTTPS targets and metadata; `x509/config.yml` lists certificate paths; `prometheus/prometheus.yml` maps each file path to its inventory metadata. Keep all three and the inventory synchronized. A real public endpoint would use the `public_https` module with system trust instead of the lab CA; production configuration belongs to the authorized engineer.

Prometheus queries:

```promql
probe_success{job="tls-endpoints"}
probe_ssl_earliest_cert_expiry
x509_cert_not_after
certificate_days_remaining
```

Days remaining = (expiry Unix timestamp − current Unix timestamp) / 86400. The recording rule groups the earliest value by inventory ID and stable metadata, avoiding alert identity changes when certificate serial numbers change. Missing metrics are not healthy; the coverage check fails if any expected series disappears or TLS probes fail. Monitoring-health rules now alert on failed probes, failed scrapes, new file-source errors and missing expiry metrics for configured dependencies.

## Alerting and visualization

| Alert | Days remaining | Severity |
|---|---|---|
| CertificateExpiringIn21Days | >7 and <=21 | warning |
| CertificateExpiringIn7Days | >1 and <=7 | high |
| CertificateExpiringIn1Day | <=1 (including expired) | critical |

Ranges are mutually exclusive. A severity change resolves the previous alert and fires the next. Threshold evaluation uses fractional days; displayed rounded values can differ near boundaries. The rule interval and scrape interval are 15 seconds. Alertmanager sends firing and resolved notifications to the lab Mattermost webhook; group wait is 5 seconds and group interval 15 seconds. Delivery still requires visual confirmation in Mattermost. Grafana provisions the dashboard **Certificate Expiry Monitoring**, with three panels: **Certificates by days left**, **Probe and scrape status**, and **Active alerts**. The expiry table uses red (<=1), orange (>1 and <=7), yellow (>7 and <=21), and green (>21). The status panel distinguishes UP, DOWN and UNKNOWN. The active alerts panel uses `ALERTS{alertstate="firing"}`. The dashboard is provisioned from the repository.

### Monitoring-health alerts

| Alert | Condition | Timing |
|---|---|---|
| CertificateEndpointProbeFailed | `probe_success{job="tls-endpoints"} == 0` | 3 minutes |
| CertificateExporterScrapeFailed | `up{job=~"tls-endpoints\|x509-files"} == 0` | 2 minutes |
| CertificateFileReadError | `increase(x509_source_errors_total{job="x509-files",source_kind="file"}[5m]) > 0` | New errors within 5 minutes |
| CertificateMetricMissing | Expected expiry series absent while scrape target is reachable (excludes failed endpoint probes) | 3 minutes |

X.509 Exporter v4.2.4 exposes `x509_source_errors_total` instead of the former `x509_read_errors`. A counter increase detects recent source errors without permanently alerting on historical errors. Removing a file did not increment the counter in the lab; the missing-metric rule detected the resulting coverage loss. The rule explicitly covers CERT-006, CERT-007 and CERT-008 for file monitoring; update it when the inventory changes. It does not detect targets removed entirely from scrape configuration or a complete Prometheus/Alertmanager outage. See the [runbook](docs/RUNBOOK.md) for diagnosis.

## Required failure and recovery demo

Use the following after setup; do not advance until the relevant notifications and screenshots are captured. No system clock changes or production services are used.

```bash
python3 scripts/check.py --scenario baseline --wait 180
bash scripts/demo.sh inject
# Capture warning, high and critical notifications; check the dashboard.
bash scripts/demo.sh critical-file
# Capture critical notification for the short-lived SELF-SIGNED file.
bash scripts/demo.sh recover
# Capture resolved notifications and the updated healthy dashboard.
```

The injection replaces three healthy HTTPS leaf certificates with 20/6/1-day CA-signed certificates and two self-signed file samples with 20/6-day certificates. The second step escalates the backup client fixture to one day. Recovery replaces the affected fixtures with 30-day certificates, reloads only the lab NGINX service and checks new expiry metrics. The shared CA remains valid. The demo intentionally creates an expiry-risk fault rather than actually expiring a certificate or stopping real backups. An expired certificate can also make an endpoint probe fail; the file exporter and coverage check are complementary.

Expected: 5 successful probes, 6 scrape targets (five probes plus one file exporter), 8 monitored inventory IDs, threshold alerts and corresponding Mattermost messages. Baseline and recovery have no expiry alerts. The automated checker verifies Prometheus and Alertmanager state, timestamp agreement with local OpenSSL metadata, and Grafana API health; it does not prove Mattermost delivery or the dashboard appearance. Those are manual evidence gates.

## Validation, evidence and handover

`bash scripts/validate.sh` reruns config checks and both unit suites: 16 original expiry scenarios and 11 monitoring-health scenarios (36 health alert assertions). `python3 scripts/check.py --wait 180` verifies current live monitoring. See [test results](docs/test-results.md) and [evidence instructions](evidence/README.md). Only record a PASS after the actual test is observed. See [runbook](docs/RUNBOOK.md) for Certbot, Vault PKI and manual renewal. See [requirements and handover](docs/acceptance.md) for the traceability checklist and pull request instructions.

For troubleshooting: `docker compose ps` and `docker compose logs --tail=100 <service>` (redact secrets). If the webhook is incorrect, edit it securely: make the file writable only to you, replace contents without echoing it to history, restore read-only mode and recreate Alertmanager (`docker compose up -d --force-recreate alertmanager`). If the host cannot resolve the webhook, check the container network and lab Mattermost settings. Do not paste a webhook or private key into issues, screenshots or chat.

Stop only this lab with `docker compose down` from this directory. This retains volumes and generated certificate material. Do not use destructive volume deletion as routine cleanup. Start again with the setup command. A fresh-checkout reproducibility test should use a separate lab VM or stop the existing stack first, with an isolated Compose project/ports if necessary.

## Scope and status

Only representative lab endpoints, certificate file samples, monitoring, notifications, Grafana, renewal instructions and evidence are included. No actual service deployment of S3/Vault/Consul/Nomad, production integration, auto-renewal, backup implementation or CI/CD pipeline. Live Certbot and Vault issuance are documented, not claimed as tested. Lab execution on December 8–9, 2026 demonstrated healthy monitoring, all three alert thresholds, firing and resolved Mattermost notifications, critical-file escalation, certificate replacement and recovery, and isolated clean-source deployment. Mentor reviewed the implementation in [PR #1](https://github.com/atiqa-ai/certificate-expiry-monitoring/pull/1) and requested monitoring-health and Grafana improvements. These were implemented and validated on December 10, 2026; final re-review and production-specific approval remain pending.

## Verified lab outcomes

| Measure | Observed result |
|---|---|
| Inventory coverage | 8/8 lab dependencies (5 endpoints, 3 files) |
| Scrape targets / TLS probes | 6/6 healthy; 5/5 successful |
| Injected expiry risks | 5 certificate dependencies; 0 after recovery |
| Notification metrics | 36 operations and 0 recorded failures in the final review-phase observation interval |
| Monitoring-health rules | 4/4 fired during live tests; 13 distinct historical firing instances |
| Final rules and dashboard | 8/8 rules healthy, 7/7 alerts inactive; 3/3 panels verified |
| Container footprint | Approximately 152.94 MiB combined memory at the recorded snapshot |
| Restart resilience | Blackbox running at the 10-second check; restart count 0 to 1 |
| Reproducibility | Clean staged-source snapshot deployed with separate ports and volumes; original baseline restored |

All six services have `restart: unless-stopped`. The process-failure test does not establish full VM reboot recovery. Mattermost delivery and Grafana rendering were demonstrated on the original stack, not separately on the isolated deployment. The 24-hour self-signed certificate was tested using lab fixtures; no live Certbot or Vault PKI issuance or real backup recovery was executed.

See the [execution record](docs/test-results.md), [screenshots](evidence/screenshots/README.md) and [handover checklist](docs/acceptance.md).

### Review-phase evidence

![All expiry thresholds and active alerts](evidence/screenshots/31-grafana-all-thresholds-and-active-alerts.png)

![Monitoring failure and recovery notifications](evidence/screenshots/15-mattermost-exporter-firing-resolved.png)

See the [final validation](evidence/test-output/review-final-validation.txt), [historical firing alerts](evidence/test-output/review-all-historical-health-alerts.txt) and [final health check](evidence/test-output/review-final-health-check.txt). The isolated clean-source test was performed before the review changes; the updated stack passed in-place regression testing.

## Original lab demonstration — selected evidence

![Grafana critical certificate dashboard](evidence/screenshots/08-self-signed-critical-dashboard.png)

![Mattermost firing certificate expiry notifications](evidence/screenshots/06-mattermost-firing.png)

![Mattermost resolved certificate expiry notifications](evidence/screenshots/09-resolved.png)

![Grafana recovered certificate dashboard](evidence/screenshots/10-grafana-recovered.png)

## References

- Blackbox configuration: https://github.com/prometheus/blackbox_exporter/blob/v0.30.0/CONFIGURATION.md
- Multi-target scraping: https://prometheus.io/docs/guides/multi-target-exporter/
- X.509 standalone config: https://github.com/enix/x509-certificate-exporter/blob/v4.2.4/docs/migration-v3-to-v4.md
- X.509 metrics: https://github.com/enix/x509-certificate-exporter/blob/v4.2.4/docs/metrics.md
- Prometheus rule tests: https://prometheus.io/docs/prometheus/latest/configuration/unit_testing_rules/
- Alertmanager v0.33 configuration: https://prometheus.io/docs/alerting/0.33/configuration/
- Grafana provisioning: https://grafana.com/docs/grafana/latest/administration/provisioning/
