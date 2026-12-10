#!/usr/bin/env bash
# Run ONLY on a lab VM. No production endpoints or credentials.
set -euo pipefail
cd "$(dirname "$0")/.."
for tool in docker openssl python3 curl; do command -v "$tool" >/dev/null || { echo "Missing prerequisite: $tool" >&2; exit 1; }; done
docker compose version >/dev/null
docker info >/dev/null
umask 077
mkdir -p runtime/secrets
chmod 700 runtime/secrets
# Secret is a host-local file (parent 0700); mounted read-only into Alertmanager.
if [[ ! -s runtime/secrets/mattermost-url ]]; then
  if [[ ! -t 0 ]]; then echo 'Provide a lab webhook in runtime/secrets/mattermost-url before non-interactive setup.' >&2; exit 1; fi
  read -r -s -p 'Enter LAB Mattermost incoming webhook URL: ' webhook; echo
  [[ -n $webhook ]] || { echo 'Webhook required.' >&2; exit 1; }
  printf '%s' "$webhook" > runtime/secrets/mattermost-url
  unset webhook
fi
python3 - <<'PY'
from pathlib import Path
from urllib.parse import urlsplit
p=Path('runtime/secrets/mattermost-url')
u=urlsplit(p.read_text().strip())
if u.scheme not in ('http','https') or not u.hostname or not u.path.startswith('/hooks/') or not u.path.removeprefix('/hooks/') or u.username or u.password or u.query or u.fragment:
    raise SystemExit('Invalid lab Mattermost webhook format. Replace runtime/secrets/mattermost-url securely.')
PY
if [[ ! -s runtime/secrets/grafana-password ]]; then openssl rand -hex 18 > runtime/secrets/grafana-password; fi
# Container users must be able to read the individual bind-mounted files.
# The host parent directory remains owner-only.
chmod 444 runtime/secrets/mattermost-url runtime/secrets/grafana-password
# Config source files must be readable by unprivileged container users.
umask 022
bash scripts/generate-certificates.sh init
bash scripts/inventory-status.sh
docker compose pull
bash scripts/validate.sh
docker compose up -d
python3 scripts/check.py --wait 180
printf '\nLab monitoring is reachable and inventory coverage checked.\n'
printf 'Grafana user: admin; initial password: runtime/secrets/grafana-password (do not share).\n'
printf 'Mattermost delivery, Grafana rendering, demo and mentor acceptance require separate verification. See README.md.\n'
