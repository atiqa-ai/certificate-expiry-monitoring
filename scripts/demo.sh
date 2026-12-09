#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
[[ -s runtime/cert-files/lab-ca.pem ]] || { echo 'Run setup first.' >&2; exit 1; }
# All mutations are confined to the generated lab fixtures.
case "${1:-}" in
  inject)
    bash scripts/generate-certificates.sh endpoint public 20
    bash scripts/generate-certificates.sh endpoint consul 6
    bash scripts/generate-certificates.sh endpoint nomad 1
    bash scripts/generate-certificates.sh file backup-client 20
    bash scripts/generate-certificates.sh file nomad-client 6
    docker compose exec -T tls-lab nginx -t
    docker compose exec -T tls-lab nginx -s reload
    mode=injected
    ;;
  critical-file)
    bash scripts/generate-certificates.sh file backup-client 1
    mode=critical-file
    ;;
  recover)
    for slug in public consul nomad; do bash scripts/generate-certificates.sh endpoint "$slug" 30; done
    for slug in backup-client nomad-client; do bash scripts/generate-certificates.sh file "$slug" 30; done
    docker compose exec -T tls-lab nginx -t
    docker compose exec -T tls-lab nginx -s reload
    mode=baseline
    ;;
  *) echo 'Usage: bash scripts/demo.sh inject|critical-file|recover' >&2; exit 2;;
esac
bash scripts/inventory-status.sh
python3 scripts/check.py --scenario "$mode" --wait 180
