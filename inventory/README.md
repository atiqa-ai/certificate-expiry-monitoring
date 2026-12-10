# Inventory and mentor review

`certificate-inventory-template.csv` is the blank handover template. `lab-certificates.csv` lists eight example dependencies: five representative HTTPS endpoints and three certificate-file dependencies. The `.test` names resolve only on the Compose network; they are not real public or internal Glynac addresses. Owners and intended renewal methods are illustrative, not confirmed. Actual lab issuance is OpenSSL (local CA for HTTPS, self-signed for file samples). The lab CA is the actual trust root for the five HTTPS endpoints. File-only client certificates are representative monitoring fixtures, not used by real backup or Nomad clients.

Run `bash scripts/inventory-status.sh` after setup/renewal to generate `runtime/inventory-status.csv` with real UTC expiry dates, issuers and serials. The static inventory remains a reproducible template. Add one entry per certificate dependency; a chain or bundle is represented by its earliest expiration in the monitoring view. Expand separately when independent ownership or renewal is required.

For production handover, the authorized engineer fills real endpoints, paths, owners, issuers, dates and procedures; config targets and file mappings must match. No production discovery is permitted in this lab.

Mentor review: **REVIEWED — changes requested**. Date: December 10, 2026. Review/PR: [PR #1](https://github.com/atiqa-ai/certificate-expiry-monitoring/pull/1). The mentor acknowledged the eight-entry inventory and alert metadata; requested monitoring-health alerts and dashboard improvements. Final approval and production owner confirmation remain pending.
