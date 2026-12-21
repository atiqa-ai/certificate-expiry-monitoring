# Test results — execution record

Lab VM: ubuntu-2 | Execution dates: December 8–10, 2026 | Commit: assigned at submission

Results below are based on observed lab command output and screenshots. Links point to the evidence collected in the VM repository.

| Test | Expected result | Actual status | Evidence |
|---|---|---|---|
| TC01 Setup | One command starts lab and validates coverage | PASS | [Clean deployment](../evidence/test-output/09-clean-deployment.txt) |
| TC02 Inventory | Five required categories, eight mapped IDs | PASS (lab) | [Inventory](../evidence/test-output/initial-certificate-inventory.csv) |
| TC03 Endpoint | Five successful probes and timestamps | PASS | [Endpoint metrics](../evidence/screenshots/03-blackbox-expiry.png) |
| TC04 File | Three expiry timestamps | PASS | [File metrics](../evidence/screenshots/04-x509-expiry.png) |
| TC05 Healthy | No expiry alerts at baseline | PASS | [Baseline](../evidence/test-output/02-baseline.txt) |
| TC06 Warning | 20-day fixtures trigger 21-day warning (both sources) | PASS | [Injected verification](../evidence/test-output/03-injected-verification.txt) |
| TC07 High | 6-day fixtures trigger 7-day alert (both sources) | PASS | [Injected verification](../evidence/test-output/03-injected-verification.txt) |
| TC08 Critical | 1-day fixtures trigger critical (both sources) | PASS | [Critical verification](../evidence/test-output/04-critical-verification.txt), [OpenSSL validity](../evidence/test-output/self-signed-certificate.txt) |
| TC09 Boundaries | Deterministic rule tests pass | PASS | [Final validation](../evidence/test-output/07-final-validation.txt) |
| TC10 Mattermost | All thresholds delivered; visual confirmation | PASS across all severities | [Firing messages](../evidence/screenshots/06-mattermost-firing.png) |
| TC11 Grafana | Required panel shows both sources sorted, thresholds correct | PASS | [Critical state](../evidence/screenshots/08-self-signed-critical-dashboard.png), [Recovered state](../evidence/screenshots/10-grafana-recovered.png) |
| TC12 Recovery | New expiry values equal OpenSSL metadata | PASS | [Recovery](../evidence/test-output/05-recovery.txt), [Recovered baseline](../evidence/test-output/06-recovered-baseline.txt) |
| TC13 Resolution | Firing alerts clear; resolved messages received | PASS across all severities | [Resolved messages](../evidence/screenshots/09-resolved.png), [Inactive rules](../evidence/screenshots/11-prometheus-recovered.png), [Empty groups](../evidence/screenshots/12-alertmanager-recovered.png) |
| TC14 Coverage | All configured IDs present; missing series not treated healthy | PASS; deliberate missing-series fault verified during review | [Final baseline](../evidence/test-output/08-final-baseline.txt) |
| TC15 Fresh checkout | Re-run setup from clean copy/VM | PASS (staged source snapshot, existing VM) | [Clean baseline](../evidence/test-output/10-clean-baseline.txt), [Original restoration](../evidence/test-output/11-original-restoration.txt) |
| TC16 Security | No secret/private key in Git staging or evidence | Preliminary pattern scan and exclusions passed; token revocation and final manual review pending | Local Git checks |
| TC17 Runbook | All renewal methods reviewed | Procedures documented; service-owner review pending | [Runbook](RUNBOOK.md) |
| TC18 Mentor | Inventory checked by mentor | REVIEWED; final acceptance pending | [Inventory review](../inventory/README.md) |
| TC19 Restart | Individual exporter recovers automatically | PASS | [Restart test](../evidence/test-output/automatic-recovery-test.txt), [Post-restart baseline](../evidence/test-output/post-restart-verification.txt) |

## Actual execution record

- Environment: [versions](../evidence/test-output/final-environment.txt) and [image digests](../evidence/test-output/image-digests.txt).
- Initial injection: two warning, two high and one critical certificate alert. Escalation: one warning, two high and two critical.
- Backup client self-signed fixture: December 9, 2026 16:40:31 UTC to December 10, 2026 16:40:31 UTC (24 hours); subject and issuer matched.
- Recovery: five affected fixtures replaced with 30-day certificates; eight healthy certificates and five successful TLS probes verified. No active expiry alerts remained.
- Mattermost: firing and resolved notifications visually verified across three severities. The screenshots do not independently show every individual notification; the CERT-006 critical state is supported by automated verification, Grafana and its resolved notification. The recorded notification metrics showed 10 operations and zero failures in one post-restart observation interval, not across the full project history.
- Resource snapshot: approximately 152.94 MiB combined container memory and 1.65% combined reported CPU ([measurements](../evidence/test-output/final-resource-usage.txt)).
- Reliability: all six containers configured with `unless-stopped`; Blackbox restart count increased from 0 to 1 after a controlled process termination. It was running at the ten-second check. Full VM reboot recovery not tested.
- Reproducibility: a separate Compose project with new runtime files, network and volumes passed baseline checks. The original stack was restored and passed verification. Isolated Mattermost delivery and dashboard rendering were not independently tested.
- Issues and fixes: rule summary annotations corrected; webhook loopback address corrected for lab forwarding; stopped containers restored; restart policies persisted. Initial connection and metric convergence messages cleared before successful checks.
- Limitations: NGINX and certificate fixtures represent the named services; no live production services, real backups, live Certbot or Vault PKI issuance, automated renewal or production deployment tested.
- Mentor review received on December 10; changes requested in [PR #1](https://github.com/atiqa-ai/certificate-expiry-monitoring/pull/1). Final acceptance pending.

## Review-phase execution record — December 10, 2026

| Test | Actual result | Evidence |
|---|---|---|
| Health unit tests and original regression | PASS; both suites | [Final validation](../evidence/test-output/review-final-validation.txt) |
| Endpoint probe failure | PASS; five firing instances | [Historical firing](../evidence/test-output/review-all-historical-health-alerts.txt) |
| Blackbox scrape failure | PASS; five firing instances | [Alertmanager](../evidence/screenshots/23-alertmanager-exporter-failure.png) |
| X.509 scrape failure | PASS; one firing instance and healthy recovery | [Historical firing](../evidence/test-output/review-x509-historical-firing.txt), [Recovery](../evidence/test-output/review-x509-recovery.txt) |
| Missing certificate file | PASS; CERT-006 expiry series disappeared with exporter UP; missing-metric alert fired | [Failure](../evidence/test-output/review-certificate-file-failure.txt) |
| Invalid certificate | PASS; `no_certificate_found` counter increased to 1, file error alert fired while exporter UP | [Test](../evidence/test-output/review-invalid-certificate-test.txt), [Notifications](../evidence/screenshots/16-mattermost-certificate-file-error.png) |
| Certificate restoration | PASS; original file SHA-256 matched after controlled file tests | [Recovery](../evidence/test-output/review-invalid-certificate-recovery.txt) |
| Dashboard | PASS; four colors, 11 checks, five active expiry alerts | [Dashboard](../evidence/screenshots/31-grafana-all-thresholds-and-active-alerts.png) |
| Final expiry demonstration | PASS; five injected risks and all five resolved notifications | [Demo recovery](../evidence/test-output/review-final-demo-recovery.txt), [Mattermost](../evidence/screenshots/32-mattermost-final-expiry-recovery.png) |
| Final baseline | PASS; eight certificates, six scrapes, five probes; all seven alerts inactive | [Health check](../evidence/test-output/review-final-health-check.txt) |
| Notification counters | 36 operations; zero recorded failures in final observed counter interval | [Metrics](../evidence/test-output/review-final-notification-metrics.txt) |

The historical query returned 13 distinct firing series across four health rules, not 13 simultaneous incidents. File removal did not raise the source error counter; persistent coverage detection caught it. Malformed content independently triggered the source error rule. Final regression ran on the existing stack; the earlier isolated clean-source setup was not repeated for the review revision. No production or full monitoring-system outage testing is claimed.
