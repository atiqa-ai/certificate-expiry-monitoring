# Certificate Expiry Monitoring — Screenshot Evidence

Actual lab screenshots, organized in test sequence. All PNG bytes are unchanged; only filenames and placement are changed.

| Screenshot | Evidence |
|---|---|
| [00-grafana-healthy-baseline.png](00-grafana-healthy-baseline.png) | Initial healthy dashboard: all eight entries green. |
| [02-targets.png](02-targets.png) | All six scrape targets UP (five endpoint scrapes and one file exporter). |
| [03-blackbox-expiry.png](03-blackbox-expiry.png) | Five endpoint expiry timestamp series. |
| [04-x509-expiry.png](04-x509-expiry.png) | Three file expiry timestamp series. |
| [05-firing.png](05-firing.png) | Three firing rules with five alert instances (2 warning, 2 high, 1 critical). |
| [05a-alertmanager-active.png](05a-alertmanager-active.png) | Five active alert groups routed to mattermost-lab. |
| [05b-mattermost-webhook-connectivity.png](05b-mattermost-webhook-connectivity.png) | Manual webhook connectivity tests; not automated expiry alerts. |
| [06-mattermost-firing.png](06-mattermost-firing.png) | Four visible firing messages, covering all three severity levels. |
| [07-grafana-risk.png](07-grafana-risk.png) | Injected state: 3 healthy, 2 warning, 2 high, 1 critical. |
| [08-self-signed-critical-dashboard.png](08-self-signed-critical-dashboard.png) | Critical escalation: CERT-006 and CERT-005 both critical. |
| [09-resolved.png](09-resolved.png) | Resolved notifications across all three severities. |
| [09a-self-signed-critical-resolved.png](09a-self-signed-critical-resolved.png) | Additional capture of the CERT-006 critical RESOLVED notification; not a FIRING message. |
| [10-grafana-recovered.png](10-grafana-recovered.png) | All eight certificates healthy after recovery. |
| [11-prometheus-recovered.png](11-prometheus-recovered.png) | All three expiry alert rules inactive. |
| [12-alertmanager-recovered.png](12-alertmanager-recovered.png) | No alert groups found in Alertmanager after recovery. |

## Notes

- The two resolved-message captures show substantially the same messages, but both user-supplied images are retained.
- CERT-006 critical FIRING notification and CERT-005 RESOLVED notification are not directly visible in these screenshots. The critical dashboard, OpenSSL output and automated checks are complementary evidence.
- The screenshots represent lab testing, not production deployment. Review personal browser/account details before public sharing.
- Keep the existing VM terminal evidence in `../test-output/`.

## Mentor review phase — December 10, 2026

| Screenshot | Evidence |
|---|---|
| [17-grafana-enhanced-dashboard.png](17-grafana-enhanced-dashboard.png) | Healthy provisioned three-panel dashboard, eight certificates and eleven UP checks. |
| [18a-grafana-endpoint-probe-down.png](18a-grafana-endpoint-probe-down.png) | Five probes DOWN while six scrapes remain UP; only three file expiry series visible. |
| [23-alertmanager-exporter-failure.png](23-alertmanager-exporter-failure.png) | Five Blackbox scrape failure alert groups routed to Mattermost. |
| [24-prometheus-scrape-failure.png](24-prometheus-scrape-failure.png) | Partial scrape failure snapshot: two Blackbox targets DOWN; X.509 UP. |
| [25-prometheus-targets-recovered.png](25-prometheus-targets-recovered.png) | All six scrape targets recovered. |
| [20-grafana-final-recovered.png](20-grafana-final-recovered.png) | Healthy dashboard following monitoring failure recovery, before final expiry demo. |
| [15-mattermost-exporter-firing-resolved.png](15-mattermost-exporter-firing-resolved.png) | Visible scrape failure FIRING and RESOLVED messages. |
| [16-mattermost-certificate-file-error.png](16-mattermost-certificate-file-error.png) | File error FIRING and RESOLVED; missing-metric RESOLVED for CERT-006. |
| [31-grafana-all-thresholds-and-active-alerts.png](31-grafana-all-thresholds-and-active-alerts.png) | All four expiry colors, eleven UP checks and five firing expiry alerts. |
| [32-mattermost-final-expiry-recovery.png](32-mattermost-final-expiry-recovery.png) | All five expiry alerts show RESOLVED notifications. |

Historical endpoint and X.509 firing evidence is available in the terminal logs; no separate screenshot is required for each alert instance.
