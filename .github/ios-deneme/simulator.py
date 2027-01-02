#!/usr/bin/env python3
"""Denenecek iPhone'u seçer ve kimliğini yazar: simulator.py 26 'iPhone 17|iPhone 16'
Makinede o telefon kurulu değilse (ör. iPhone 11), destekleyen en yeni iOS ile oluşturur."""
import json
import re
import subprocess
import sys

ios, adlar = sys.argv[1], sys.argv[2].split('|')


def simctl(*a):
    return subprocess.run(['xcrun', 'simctl', *a], capture_output=True, text=True, check=True).stdout.strip()


surumler = [r for r in json.loads(simctl('list', 'runtimes', '-j'))['runtimes']
            if r['isAvailable'] and re.search(rf'iOS-{ios}-\d+(-\d+)?$', r['identifier'])]
surumler.sort(key=lambda r: [int(x) for x in r['version'].split('.')], reverse=True)
cihazlar = json.loads(simctl('list', 'devices', 'available', '-j'))['devices']
for r in surumler:
    for ad in adlar:
        for c in cihazlar.get(r['identifier'], []):
            if c['name'] == ad:
                sys.exit(print(c['udid']))
for r in surumler:
    for ad in adlar:
        for t in r.get('supportedDeviceTypes', []):
            if t['name'] == ad:
                sys.exit(print(simctl('create', ad, t['identifier'], r['identifier'])))
sys.exit(f'{adlar} için iOS {ios} simülatörü yok: {[r["version"] for r in surumler]}')
