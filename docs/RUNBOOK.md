# Certificate expiry response and renewal runbook

**Scope:** Procedures for an authorized engineer. All execution by the project contributor is restricted to the lab VM and generated fixtures. Production hostnames, secrets, paths, owners, PKI roles, service names and reload commands are not known and must be filled by the service owner before use. Do not run generic commands against Glynac. Example values in the inventory are not production facts.

## 1. Respond to an expiry alert

1. Read Mattermost alert ID, service, source, owner, severity and remaining days. Locate the inventory row and contact the listed owner; if ownership is unconfirmed, ask the mentor/engineer.
2. Check the actual certificate expiry and issuer; verify exporter and scrape health. For endpoint monitoring inspect the presented chain and hostname, not just an on-disk leaf. For file monitoring identify the actual file/bundle and earliest certificate. A missing metric or failed probe is not proof of renewal.
3. 21 days: arrange the renewal window and confirm prerequisites. 7 days: escalate to owner and prioritize renewal. 1 day or expired: treat as critical, coordinate immediate restoration. These are lab severity conventions, not a company incident policy.
4. Identify the correct renewal method (below) and verify authorization, validity, SANs, issuer and chain; use an approved change window and service-specific reload procedure. Securely back up the previous valid certificate/key/chain with restricted permissions. Never transmit keys to Mattermost or Git.
5. Verify renewed certificate, service health, exporter metrics, Grafana and resolution. Document actual date, owner and next action. If the new certificate fails, restore a still-valid prior pair and reload; if the prior cert is expired/revoked, do not restore it as a valid fix: obtain a working replacement and escalate.

Useful diagnostic commands (replace variables with authorized values; examples use placeholders):

```bash
openssl x509 -in "$CERT_FILE" -noout -subject -issuer -serial -dates -ext subjectAltName
openssl s_client -connect "$HOST:$PORT" -servername "$HOST" \
  -verify_hostname "$HOST" -verify_return_error -CAfile "$TRUST_CA" </dev/null
```

For a public CA endpoint use the approved OS trust store if a custom CA file is unnecessary. For client certificates verify the client-auth EKU and relevant mTLS connection. For a chain/bundle inspect every item, not only the first certificate. Compare public keys from `openssl x509 -in "$CERT_FILE" -pubkey -noout` and `openssl pkey -in "$KEY_FILE" -pubout` without exposing private key contents.

## 2. Certbot

**Applies to:** ACME-managed certificates (example public domain). **Owner:** designated web infrastructure owner. **Prerequisites:** approved ACME account, existing Certbot renewal configuration, challenge access (HTTP/DNS as configured), appropriate DNS and permissions, service-specific deploy/reload instructions. Do not invent a challenge or change DNS without authorization.

1. Confirm certificate name, current expiry and renewal configuration:

   ```bash
   sudo certbot certificates
   ```

2. Set `CERT_NAME` to the exact authorized certificate name. Test using the configured ACME staging flow:

   ```bash
   sudo certbot renew --cert-name "$CERT_NAME" --dry-run
   ```

   Resolve validation failures before live renewal. Avoid unnecessary forced renewal and rate-limit problems.
3. Renew when due using the existing configuration:

   ```bash
   sudo certbot renew --cert-name "$CERT_NAME"
   ```

   A not-yet-due certificate may be skipped. If an urgent exception needs forced renewal, the owner must decide and account for rate limits. Verify actual dates; do not infer renewal from exit status alone.
4. Use the approved deploy hook or reload mechanism for the actual consuming service. Confirm the configured `fullchain.pem` and matching `privkey.pem` (do not copy or print the key). A deploy hook runs only after successful renewal; use existing service-specific procedures.
5. Verify the new on-disk and presented expiry, SAN, chain, TLS connectivity and service health. Confirm monitoring updates and alerts resolve. If deployment fails, investigate hook/service logs and follow the approved rollback from step 1.

Reference: https://eff-certbot.readthedocs.io/en/stable/using.html#renewing-certificates

## 3. Vault PKI

**Applies to:** Vault-PKI-issued leaf certificates (example Consul/Nomad). **Owner:** designated infrastructure/PKI owner. **Prerequisites:** authorized Vault address and authentication, approved PKI mount and issuance role, certificate identity/SANs, allowed TTL, CA chain, secure destination and reload instructions. The lab does not run Vault and has no Vault token. Never issue production certificates from this project.

1. Authenticate using the approved workflow and confirm issuance role and policy. Check existing leaf and issuing CA expiry; a new leaf must fit issuer and role TTL constraints. If Vault itself is down, escalate to the PKI owner.
2. Reissue a replacement certificate (X.509 expiry cannot simply be extended). Example for an authorized engineer after setting `PKI_MOUNT`, `PKI_ROLE`, `SERVICE_DNS`, `CERT_TTL` and `OUTPUT_DIR` to approved values:

   ```bash
   umask 077
   vault write -format=json "$PKI_MOUNT/issue/$PKI_ROLE" \
     common_name="$SERVICE_DNS" ttl="$CERT_TTL" > "$OUTPUT_DIR/issued.json"
   ```

   Include additional `alt_names`, `ip_sans` or other role-authorized fields if required. If private keys are generated locally, follow the approved CSR signing workflow (`<mount>/sign/<role>`) instead. The issuance response can contain a private key; protect it, never print it, and use approved secret-handling tools to extract `data.certificate`, `data.private_key` (if returned), `data.issuing_ca` and `data.ca_chain` into restricted files. Preserve the required chain order. Keep the key outside logs, Git and monitoring mounts. Remove temporary secret material according to policy once installed.
3. Validate SAN, EKU, chain, matching key and validity. Install replacement leaf/key/chain atomically as supported by the consuming service, preserving owner, group and permissions. Reload/restart only the authorized service and follow its documented TLS rotation procedure; coordinate rolling changes for clustered services.
4. Verify actual TLS/mTLS communication, file and endpoint expiry, service health and alert resolution. Restore a still-valid prior pair only if necessary and safe. Revoke old credentials when required by the PKI owner after confirming successful cutover; revocation is not automatic in this lab.

Vault CA/issuer rotation requires a separate owner-approved trust-distribution and migration procedure; do not use leaf issuance commands to rotate an issuer. The inventory template must identify CA dependencies and their responsible owners.

Reference: https://developer.hashicorp.com/vault/api-docs/secret/pki#generate-certificate-and-key

## 4. Manual

**Applies to:** manually installed certificates, file-only samples, and CA certificates with an owner-approved manual renewal workflow. **Owner:** service or security owner. **Prerequisites:** authorized replacement certificate or CSR approval, corresponding key, correct CA/chain, secure access and reload instructions.

1. Identify the expiring certificate, its intended use, actual service and issuer. Check validity and identity with OpenSSL.
2. Obtain an appropriately signed replacement from the responsible CA using the approved CSR procedure. Self-signed certificates are appropriate for this isolated lab only; do not replace a trusted production certificate with one arbitrarily.
3. Verify chain, SAN/EKU, matching key, validity and permissions. Securely back up the existing still-valid pair; stage the replacement and install it using the service-specific procedure. Reload the service if necessary, confirm health and verify the presented leaf and chain. For file-only dependencies verify their consuming client can authenticate.
4. For manual CA expiry, coordinate with the PKI owner: generate/acquire a replacement CA through the authorized procedure, distribute new trust before changing leaf issuers, reissue dependent certificates, verify each dependency and remove old trust only after an approved transition. Never overwrite an active CA blindly. The lab demo does not rotate its shared CA.
5. Verify updated expiry metrics, Grafana and resolved notification. If replacement fails, follow the recovery procedure in section 1.

### Lab-only manual renewal and recovery

`bash scripts/demo.sh recover` replaces the affected lab leaf and self-signed file samples with 30-day certificates, reloads lab NGINX, updates the live inventory and waits for monitoring to converge. It does not renew production certificates or change the CA. File sample keys are discarded intentionally; those certificates are monitoring fixtures only.

```bash
openssl x509 -in runtime/cert-files/backup-client.pem -noout -subject -issuer -dates
python3 scripts/check.py --scenario baseline --wait 180
```

Check Mattermost for the resolved messages and Grafana for the healthy remaining days. Record before/after expiry timestamps and any failures in `docs/test-results.md`.

Reference: https://docs.openssl.org/3.5/man1/openssl-x509/

## 5. Respond to monitoring-health alerts

A missing expiry metric is not evidence of renewal. Treat monitoring loss as an operational incident, identify the affected job/source/certificate and restore visibility before closing it.

| Alert | Diagnosis and action |
|---|---|
| CertificateEndpointProbeFailed | Check endpoint availability, DNS, TLS trust/hostname and Blackbox probe output. `up=1` with `probe_success=0` indicates a successful scrape but failed probe. Restore the endpoint or correct its TLS/network configuration. |
| CertificateExporterScrapeFailed | Inspect Prometheus Targets, exporter status, network/DNS and scrape errors. A Blackbox outage can affect five scrape targets; X.509 exporter outage affects the file scrape job. Restore the exporter and confirm `up=1`. |
| CertificateFileReadError | Inspect X.509 source error reasons, configured paths, file readability and certificate format. Restore a valid authorized certificate. The cumulative counter need not reset; the alert clears when the five-minute window contains no new errors. |
| CertificateMetricMissing | Compare expected inventory IDs against raw expiry metrics. Check file paths, relabel mappings and source health. Restore the missing dependency and verify its expiry series returns. The lab file rule explicitly enumerates CERT-006/007/008; update it when adding file dependencies. |

Lab diagnostics (run in the repository on the VM):

```bash
docker compose ps
docker compose logs --tail=100 blackbox x509
python3 scripts/check.py --scenario baseline --wait 180
curl -fsSG http://127.0.0.1:19090/api/v1/query --data-urlencode 'query=ALERTS'
```

In Prometheus, inspect `probe_success{job="tls-endpoints"}`, `up{job=~"tls-endpoints|x509-files"}`, `x509_source_errors_total`, `x509_cert_not_after` and `certificate_days_remaining`. Use the configured port if overridden. Verify all expected series, all six scrape targets, five successful probes, eight inventory IDs, an empty ALERTS vector, Grafana and Mattermost resolution. `scripts/check.py` checks the expiry family; the separate ALERTS query checks monitoring-health state too. Do not silence or reset counters just to obtain a passing result.

Lab break/fix: stop only `tls-lab` or an individual exporter using `docker compose stop <service>`; restore with `docker compose start <service>` even if the test fails. For file testing preserve a backup outside the watched directory, temporarily move or replace only the lab backup-client fixture, restore the original and verify its SHA-256. Never modify real certificates or the shared CA for this demonstration. Capture the firing and resolved notifications. Full Prometheus/Alertmanager outages require an independent monitoring mechanism outside this lab scope.
