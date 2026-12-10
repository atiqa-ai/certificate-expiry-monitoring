# Terminal evidence

This folder contains captured lab command output, including baseline, injected, critical-file, recovery, final validation, restart and isolated deployment tests. See [test results](../../docs/test-results.md) for the interpretation and [evidence index](../README.md) for navigation. Do not include credentials or private keys.

## Mentor review phase — December 10, 2026

| File | Evidence |
|---|---|
| [review-health-unit-tests.txt](review-health-unit-tests.txt) | New health unit tests |
| [review-expiry-regression-tests.txt](review-expiry-regression-tests.txt) | Original tests |
| [review-dashboard-validation.txt](review-dashboard-validation.txt) | Nine threshold checks and panel structure |
| [review-all-historical-health-alerts.txt](review-all-historical-health-alerts.txt) | 13 distinct historical firing series |
| [review-x509-historical-firing.txt](review-x509-historical-firing.txt) | X.509 scrape firing |
| [review-certificate-file-failure.txt](review-certificate-file-failure.txt) | Missing file test |
| [review-invalid-certificate-test.txt](review-invalid-certificate-test.txt) | File error live test |
| [review-invalid-certificate-recovery.txt](review-invalid-certificate-recovery.txt) | Recovered baseline |
| [review-final-expiry-demo.txt](review-final-expiry-demo.txt) | Final expiry injection |
| [review-final-demo-recovery.txt](review-final-demo-recovery.txt) | Final expiry recovery |
| [review-final-validation.txt](review-final-validation.txt) | Configuration and both unit suites |
| [review-final-baseline.txt](review-final-baseline.txt) | Eight healthy certificates |
| [review-final-health-check.txt](review-final-health-check.txt) | All rules and panel queries |
| [review-final-alert-state.txt](review-final-alert-state.txt) | Empty active/pending alerts vector |
| [review-final-notification-metrics.txt](review-final-notification-metrics.txt) | 36 operations, zero recorded failures |
| [review-final-containers.txt](review-final-containers.txt) | Six running services |

Other review-prefixed logs retain intermediate checks and recovery details. The final notification counter is a snapshot, not a lifetime guarantee.
