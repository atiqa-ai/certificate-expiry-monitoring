#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
# Requires generated runtime files and Docker images. Does not start persistent services.
docker compose config --quiet
docker compose run --rm --no-deps --entrypoint /bin/promtool prometheus check config /etc/prometheus/prometheus.yml
docker compose run --rm --no-deps --entrypoint /bin/promtool prometheus check rules /etc/prometheus/rules/certificate-expiry.yml
docker compose run --rm --no-deps --entrypoint /bin/promtool prometheus test rules /tests/certificate-alerts.test.yml
docker compose run --rm --no-deps --entrypoint /bin/promtool prometheus test rules /tests/certificate-monitoring-health.test.yml
docker compose run --rm --no-deps --entrypoint /bin/amtool alertmanager check-config /etc/alertmanager/alertmanager.yml
echo 'Configuration checks and rule tests passed.'
