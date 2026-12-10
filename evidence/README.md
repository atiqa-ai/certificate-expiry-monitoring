# Evidence index

Actual lab screenshots and terminal results from December 8–10, 2026 are stored under [screenshots](screenshots/README.md) and [test-output](test-output/README.md). See [test results](../docs/test-results.md) for the acceptance mapping.

| Evidence | Purpose |
|---|---|
| [Baseline](test-output/02-baseline.txt) | Healthy initial certificate monitoring |
| [Injected verification](test-output/03-injected-verification.txt) | Five active expiry alerts |
| [Critical file verification](test-output/04-critical-verification.txt) | One-day self-signed certificate escalation |
| [OpenSSL dates](test-output/self-signed-certificate.txt) | Actual self-signed fixture metadata |
| [Recovery](test-output/05-recovery.txt) | Replacement and healthy monitoring |
| [Final validation](test-output/07-final-validation.txt) | Configuration and rule tests |
| [Restart test](test-output/automatic-recovery-test.txt) | Individual container recovery |
| [Clean deployment](test-output/09-clean-deployment.txt) | Reproducible setup from isolated source snapshot |
| [Original restoration](test-output/11-original-restoration.txt) | Original monitoring returned to baseline |
| [Resource usage](test-output/final-resource-usage.txt) | Point-in-time container footprint |
| [Notification metrics](test-output/final-notification-metrics.txt) | Observed delivery counters |

Keep runtime secrets, private keys and actual webhook URLs out of Git. Inspect text logs and images before publishing. Some logs include normal startup retries or failed intermediate checks; interpret them together with the final successful verification, rather than removing failures. Use `set -o pipefail` when capturing new command output with `tee`.

## Mentor review evidence

- [Review-phase screenshots](screenshots/README.md#mentor-review-phase--december-10-2026)
- [Review-phase terminal evidence](test-output/README.md#mentor-review-phase--december-10-2026)
- [Review acceptance mapping](../docs/acceptance.md#mentor-review-follow-up--december-10-2026)
