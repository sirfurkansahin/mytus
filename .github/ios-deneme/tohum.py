#!/usr/bin/env python3
"""iPhone denemesi için uydurma ama gerçek boyutta veri üretir (tohum.json):
Klasik Branşlar (11 ders, 1110 konu), 180 takvim kaydı, bu hafta 16 odak kaydı."""
import datetime
import json
import os
import re
import sys

burasi = os.path.dirname(os.path.abspath(__file__))
kaynak = open(os.path.join(burasi, '../../lib/features/dersler/hazir_dersler.dart'), encoding='utf-8').read()
kaynak = kaynak[kaynak.index('klasikDersler'):]
kaynak = kaynak[:kaynak.index('\n];')]
no = 0
dersler, konular = [], []
for m in re.finditer(r"HazirDers\('((?:[^'\\]|\\.)*)', DersGrubu\.(\w+), \[(.*?)\]\)", kaynak, re.S):
    no += 1
    ders = no
    dersler.append({'id': ders, 'ad': m[1].replace("\\'", "'"), 'grup': m[2]})
    for k in re.finditer(r"'((?:[^'\\]|\\.)*)'", m[3]):
        no += 1
        konular.append({'id': no, 'dersId': ders, 'ad': k[1].replace("\\'", "'"), 'not': ''})
bugun = datetime.date.today()
calismalar = []
for i, k in enumerate(konular[:180]):
    no += 1
    gun = bugun - datetime.timedelta(days=40) + datetime.timedelta(days=i // 3)
    calismalar.append({'id': no, 'konuId': k['id'], 'tarih': gun.isoformat(), 'tamam': gun < bugun, 'tekrarlar': []})
simdi = datetime.datetime.now()
odaklar = []
for i in range(16):
    bitis = simdi - datetime.timedelta(minutes=20 * i + 5)
    ms = int(bitis.timestamp() * 1000)
    odaklar.append({'anahtar': f'odak:{ms}:{konular[i * 60]["id"]}', 'tarihMs': ms, 'dakika': 10 + i * 3,
                    'konuId': konular[i * 60]['id'], 'odakPuani': 4, 'zorBilissel': True,
                    'saniye': 60 * (10 + i * 3), 'baslangicMs': ms - 60000 * (10 + i * 3)})
veri = {'surum': 2, 'sonId': no, 'karsilamaTamam': True, 'misafirModu': True, 'sinavTarihi': '2027-08-22',
        'temaSecimi': 'acik', 'mufredatTuru': 'klasik', 'dersler': dersler, 'konular': konular,
        'calismalar': calismalar, 'odaklar': odaklar}
json.dump(veri, open(os.path.join(burasi, 'tohum.json'), 'w', encoding='utf-8'), ensure_ascii=False)
print(f'{len(dersler)} ders, {len(konular)} konu, {len(calismalar)} kayıt', file=sys.stderr)
