## Objective
Certificate expiry monitoring in a lab; no production access.

## Changes
- Inventory and ownership/renewal mappings
- Endpoint and file exporters, Prometheus, Alertmanager and Mattermost
- Grafana panel and renewal runbook
- Reproducible setup and deliberate fault/recovery demo

## Verification (mark only after actual confirmation)
- [ ] Inventory checked by mentor
- [ ] Fresh setup succeeds
- [ ] Both exporters expose correct expiry timestamps
- [ ] 21/7/1-day rule tests and live alerts pass
- [ ] Mattermost firing/resolved notifications observed
- [ ] Short-lived self-signed certificate and recovery demonstrated
- [ ] Grafana panel verified
- [ ] Certbot, Vault PKI and manual runbook reviewed
- [ ] Evidence attached; no secrets committed

Actual results/evidence: <!-- link docs/test-results.md and evidence -->
Known limitations: <!-- list actual remaining blockers -->
Mentor review: <!-- reviewer/date/link -->
