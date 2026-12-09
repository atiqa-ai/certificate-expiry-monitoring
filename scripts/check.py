#!/usr/bin/env python3
"""Check live lab coverage and firing rules; never claim Mattermost delivery."""
import argparse
import csv
import json
import os
from pathlib import Path
import time
from urllib.parse import urlencode
from urllib.request import urlopen

ROOT = Path(__file__).resolve().parent.parent
os.chdir(ROOT)
ports = {'PROMETHEUS_PORT':'19090','ALERTMANAGER_PORT':'19093','GRAFANA_PORT':'13000','BLACKBOX_PORT':'19115','X509_PORT':'19793'}
# .env supports simple numeric port overrides; environment variables take precedence.
if Path('.env').exists():
    for line in Path('.env').read_text().splitlines():
        k,sep,v = line.partition('=')
        if sep and k.strip() in ports:
            ports[k.strip()] = v.strip().strip('"\'')
for k in ports:
    ports[k] = int(os.environ.get(k, ports[k]))

def get(port, path):
    with urlopen(f'http://127.0.0.1:{ports[port]}{path}', timeout=5) as response:
        return json.load(response)

def query(q):
    data = get('PROMETHEUS_PORT', '/api/v1/query?' + urlencode({'query':q}))
    assert data['status'] == 'success', data
    return data['data']['result']

def vector(q):
    out = {}
    for item in query(q):
        ident = item['metric'].get('certificate_id')
        assert ident and ident not in out, f'Duplicate or missing certificate ID in {q}: {ident}'
        out[ident] = float(item['value'][1])
    return out

def severity(days):
    if days <= 1: return 'CertificateExpiringIn1Day'
    if days <= 7: return 'CertificateExpiringIn7Days'
    if days <= 21: return 'CertificateExpiringIn21Days'
    return None

with open('inventory/lab-certificates.csv', newline='') as f:
    inventory = {r['certificate_id']:r for r in csv.DictReader(f)}
endpoint_ids = {k for k,v in inventory.items() if v['monitoring']=='endpoint'}
file_ids = set(inventory)-endpoint_ids
parser=argparse.ArgumentParser(description=__doc__)
parser.add_argument('--wait',type=int,default=0,help='Seconds to retry while scrape/evaluation converges')
parser.add_argument('--scenario',choices=['any','baseline','injected','critical-file'],default='any')
args=parser.parse_args()

def check():
    targets=get('PROMETHEUS_PORT','/api/v1/targets')['data']['activeTargets']
    jobs=[t for t in targets if t['labels'].get('job') in ('tls-endpoints','x509-files')]
    assert len(jobs)==6 and all(t['health']=='up' for t in jobs),'Expected six healthy scrape targets'
    probe=vector('probe_success{job="tls-endpoints"}')
    assert set(probe)==endpoint_ids and all(v==1 for v in probe.values()),f'TLS probe failure or coverage gap: {probe}'
    ep=vector('min by (certificate_id) (probe_ssl_earliest_cert_expiry{certificate_id!=""})')
    files=vector('min by (certificate_id) (x509_cert_not_after{certificate_id!=""})')
    assert set(ep)==endpoint_ids and set(files)==file_ids, f'Raw expiry coverage mismatch: {set(ep)} / {set(files)}'
    days=vector('certificate_days_remaining')
    assert set(days)==set(inventory), f'Recording rule coverage mismatch: {set(days)}'
    # Compare exporter/recorded timestamps with actual lab certificate metadata.
    with open('runtime/inventory-status.csv',newline='') as f:
        from datetime import datetime
        for row in csv.DictReader(f):
            ident=row['certificate_id']
            actual=datetime.fromisoformat(row['expiration_utc']).timestamp()
            assert abs((ep|files)[ident]-actual)<2, f'Wrong expiry timestamp for {ident}'
            assert abs(days[ident]-(actual-time.time())/86400)<0.002, f'Stale days metric: {ident}'
    expected={k:severity(v) for k,v in days.items() if severity(v)}
    scenario={'baseline':{},'injected':{'CERT-001':'CertificateExpiringIn21Days','CERT-004':'CertificateExpiringIn7Days','CERT-005':'CertificateExpiringIn1Day','CERT-006':'CertificateExpiringIn21Days','CERT-008':'CertificateExpiringIn7Days'}}
    scenario['critical-file']={**scenario['injected'],'CERT-006':'CertificateExpiringIn1Day'}
    if args.scenario!='any':
        assert expected==scenario[args.scenario], f'Scenario mismatch: {expected}'
    alerts=get('PROMETHEUS_PORT','/api/v1/alerts')['data']['alerts']
    firing_rows=[a for a in alerts if a['state']=='firing' and a['labels']['alertname'].startswith('CertificateExpiringIn')]
    firing={a['labels']['certificate_id']:a['labels']['alertname'] for a in firing_rows}
    assert len(firing_rows)==len(firing), "Duplicate severity alerts for one certificate"
    assert firing==expected, f'Firing rules not yet converged: {firing} vs {expected}'
    am=get('ALERTMANAGER_PORT','/api/v2/alerts')
    from datetime import datetime, timezone
    active={a['labels']['certificate_id']:a['labels']['alertname'] for a in am if a['status']['state']=='active' and a['labels']['alertname'].startswith('CertificateExpiringIn') and datetime.fromisoformat(a['endsAt'].replace('Z','+00:00')) > datetime.now(timezone.utc)}
    assert active==expected,f'Alertmanager not yet converged: {active} vs {expected}'
    assert get('GRAFANA_PORT','/api/health')['database']=='ok','Grafana health check failed'
    print('PASS: 6 scrape targets, 5 successful TLS probes, 8 inventory IDs, expiry timestamps, Prometheus rules, Alertmanager state and Grafana health.')
    for k,v in sorted(days.items()):
        print(f'{k} | {inventory[k]["service"]} | {v:.4f} days | {firing.get(k,"healthy")}')
    print('Mattermost message delivery and Grafana panel rendering require manual evidence.')

end=time.monotonic()+args.wait
while True:
    try:
        check(); break
    except (AssertionError, OSError, ValueError, KeyError) as exc:
        if time.monotonic()>=end:
            raise SystemExit(f'FAIL: {exc}') from None
        print(f'Waiting for lab convergence: {exc}',flush=True)
        time.sleep(5)
