#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
python3 - <<'PY'
import csv, pathlib, subprocess, datetime
root = pathlib.Path('.')
with open('inventory/lab-certificates.csv', newline='') as f:
    rows = list(csv.DictReader(f))
for row in rows:
    if row['monitoring'] == 'endpoint':
        slug = row['endpoint'].split('//')[1].split('.')[0]
        path = root / 'runtime/tls' / (slug+'.pem')
    else:
        path = root / 'runtime/cert-files' / pathlib.Path(row['certificate_path']).name
    output = subprocess.check_output(['openssl','x509','-in',str(path),'-noout','-enddate','-issuer','-serial'],text=True)
    data = dict(line.split('=',1) for line in output.splitlines())
    date = datetime.datetime.strptime(data['notAfter'], '%b %d %H:%M:%S %Y %Z').replace(tzinfo=datetime.timezone.utc)
    row['expiration_utc'] = date.isoformat()
    row['issuer'] = data['issuer']
    row['serial'] = data['serial']
with open('runtime/inventory-status.csv','w',newline='') as f:
    writer=csv.DictWriter(f,fieldnames=list(rows[0])); writer.writeheader(); writer.writerows(rows)
print('Updated runtime/inventory-status.csv (local certificate metadata only).')
PY
