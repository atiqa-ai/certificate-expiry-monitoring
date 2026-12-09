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
