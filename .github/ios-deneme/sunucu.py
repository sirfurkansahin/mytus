#!/usr/bin/env python3
"""iPhone denemesi için yerel sunucu.

Derlenmiş siteyi /mytus/ altında sunar; giriş sayfasına ölçüm betiğini (olcum.js)
ekler. Aynı adreste hangi derlemenin sunulacağı /_ayar?v=V0 ile değişir; böylece
"ana ekrana eskiden eklenmiş uygulama yeni sürümü açınca ne olur" da denenir.
Canlı siteyle ve gerçek verilerle ilgisi yoktur.
"""
import http.server
import json
import os
import re
import subprocess
import sys
import threading
import time
import urllib.parse

KOK, CIKTI = sys.argv[1], sys.argv[2]
PORT = int(sys.argv[3]) if len(sys.argv) > 3 else 8080
BURASI = os.path.dirname(os.path.abspath(__file__))

# ad -> (derleme klasörü, giriş sayfasındaki değişiklik)
VARYANTLAR = {
    'V0': ('eski', {}),
    'V1': ('eski', {'cubuk': 'default', 'cover': False}),
    'V2': ('eski', {'koru': True}),
    'V3': ('yeni', {'cubuk': 'black-translucent'}),
    'V4': ('yeni', {}),
    # Tam açılırken çizim süreci kapatılır (olcum.js): V5 yeni, V6 eski sürüm.
    'V5': ('yeni', {}),
    'V6': ('eski', {}),
    # Firebase'in gstatic.com'daki dosyaları /_birak denene kadar gelmez: V7 yeni, V8 eski sürüm.
    'V7': ('yeni', {}),
    'V8': ('eski', {}),
}
FIREBASE = 'https://www.gstatic.com/firebasejs/'
KORU = """<script>(function(){function d(){document.querySelectorAll('meta[name=viewport]').forEach(function(m){
if(m.content.indexOf('viewport-fit')<0)m.content+=', viewport-fit=cover';});}
new MutationObserver(d).observe(document.head,{childList:true});})();</script>"""

durum = {'v': 'V0', 'tohum': 'var', 'olaylar': [], 'komutlar': [], 'no': 0}
kilit = threading.Lock()
birak = threading.Event()
T0 = time.time()
with open(os.path.join(BURASI, 'tohum.json'), encoding='utf-8') as f:
    VERI = f.read()


def yaz(satir):
    with kilit:
        print(f'{time.time() - T0:7.1f} {satir}', flush=True)


def giris_sayfasi(html, v):
    _, d = VARYANTLAR[v]
    if 'cubuk' in d:
        html = re.sub(r'(apple-mobile-web-app-status-bar-style" content=")[^"]*', r'\g<1>' + d['cubuk'], html)
    if d.get('cover') is False:
        html = html.replace(', viewport-fit=cover', '')
    html = re.sub(r'(apple-mobile-web-app-title" content=")[^"]*', r'\g<1>' + v, html)
    with open(os.path.join(BURASI, 'olcum.js'), encoding='utf-8') as f:
        js = f.read()
    js = js.replace('__VARYANT__', v).replace('__TOHUM__', durum['tohum']).replace('__VERI__', json.dumps(VERI))
    ek = '<script>' + js.replace('</', '<\\/') + '</script>' + (KORU if d.get('koru') else '')
    return html.replace('<head>', '<head>' + ek, 1)


class Isleyici(http.server.SimpleHTTPRequestHandler):
    protocol_version = 'HTTP/1.1'

    def log_message(self, *a):
        pass

    def yanit(self, govde, tur='application/json', kod=200):
        if isinstance(govde, str):
            govde = govde.encode('utf-8')
        self.send_response(kod)
        self.send_header('Content-Type', tur)
        self.send_header('Content-Length', str(len(govde)))
        self.send_header('Cache-Control', 'no-store')
        self.end_headers()
        self.wfile.write(govde)

    def do_POST(self):
        veri = self.rfile.read(int(self.headers.get('Content-Length', 0)))
        u = urllib.parse.urlparse(self.path)
        q = dict(urllib.parse.parse_qsl(u.query))
        if u.path == '/_log':
            o = json.loads(veri)
            with kilit:
                durum['olaylar'].append(o)
            yaz('SAYFA ' + json.dumps(o, ensure_ascii=False))
            self.yanit('{}')
        elif u.path == '/_not':
            yaz('DENEME ' + veri.decode('utf-8'))
            self.yanit('{}')
        elif u.path == '/_resim':
            os.makedirs(CIKTI, exist_ok=True)
            with open(os.path.join(CIKTI, re.sub(r'[^\w.-]', '_', q['ad']) + '.png'), 'wb') as f:
                f.write(veri)
            yaz(f'RESİM {q["ad"]}')
            self.yanit('{}')
        else:
            self.yanit('{}', kod=404)

    def do_GET(self):
        u = urllib.parse.urlparse(self.path)
        q = dict(urllib.parse.parse_qsl(u.query))
        if u.path == '/_ayar':
            with kilit:
                durum.update({k: q[k] for k in ('v', 'tohum') if k in q})
                durum['olaylar'], durum['komutlar'] = [], []
            birak.clear()
            yaz(f'AYAR {durum["v"]} tohum={durum["tohum"]}')
            self.yanit('{}')
        elif u.path == '/_son':
            with kilit:
                uygun = [o for o in durum['olaylar'] if o['tur'] == q['tur']]
            self.yanit(json.dumps({**uygun[-1], '_adet': len(uygun)} if uygun else None))
        elif u.path == '/_temizle':
            with kilit:
                durum['olaylar'] = []
            self.yanit('{}')
        elif u.path == '/_calistir':
            with kilit:
                durum['no'] += 1
                durum['komutlar'].append([durum['no'], q['js']])
            self.yanit(json.dumps(durum['no']))
        elif u.path == '/_komut':
            son = int(q.get('son', -1))
            with kilit:
                # Yeni açılan sayfa (son = -1) eski komutları çalıştırmaz.
                k = [x for x in durum['komutlar'] if x[0] > son] if son >= 0 else [[durum['no'], '0']]
            self.yanit(json.dumps(k))
        elif u.path == '/_ac':
            # XCUITest'in kendi "adresi aç" komutu yavaş makinede denemeyi yarıda kesiyor.
            r = subprocess.run(['xcrun', 'simctl', 'openurl', 'booted', f'http://localhost:{PORT}/mytus/'],
                               capture_output=True, text=True)
            yaz('SAFARİ AÇ ' + (r.stderr.strip()[:200] or 'tamam'))
            self.yanit('{}')
        elif u.path == '/_cizimioldur':
            # Gerçek iPhone'da bellek azalınca olan şey: çizim süreci (GPU) kapanır.
            r = subprocess.run("pgrep -fl 'WebKit.GPU|GPUExtension'; pkill -9 -f 'WebKit.GPU|GPUExtension'",
                               shell=True, capture_output=True, text=True)
            yaz('ÇİZİM SÜRECİ KAPATILDI ' + ' | '.join(x[-60:] for x in r.stdout.strip().split('\n')))
            self.yanit('{}')
        elif u.path == '/_birak':
            birak.set()
            yaz('FIREBASE DOSYALARI BIRAKILDI')
            self.yanit('{}')
        elif u.path.startswith('/_beklet/'):
            self.beklet(u.path[len('/_beklet/'):])
        elif u.path == '/_islemci':
            r = subprocess.run("top -l 3 -s 2 -n 40 -stats pid,cpu,command | grep -iE 'webcontent|webkit|gpuext' | tail -6",
                               shell=True, capture_output=True, text=True)
            yaz(f'İŞLEMCİ {q.get("ad", "")}: ' + ' | '.join(' '.join(x.split()) for x in r.stdout.strip().split('\n')))
            self.yanit('{}')
        elif u.path.startswith('/mytus'):
            self.dosya(u.path[len('/mytus'):].lstrip('/'))
        else:
            self.yanit('', kod=404)

    def beklet(self, yol):
        yaz(f'FIREBASE İSTEĞİ BEKLETİLİYOR {yol}')
        if not birak.wait(600):
            return
        r = subprocess.run(['curl', '-sfL', '-m', '40', FIREBASE + yol], capture_output=True)
        # Dosyalar birbirini de çağırır; hepsi aynı adresten gelmeli.
        self.yanit(r.stdout.replace(FIREBASE.encode(), f'http://localhost:{PORT}/_beklet/'.encode()),
                   'text/javascript', 404 if r.returncode else 200)
        yaz(f'FIREBASE DOSYASI GÖNDERİLDİ {yol} {len(r.stdout)} bayt')

    def dosya(self, yol):
        v = durum['v']
        klasor = os.path.join(KOK, VARYANTLAR[v][0])
        yol = urllib.parse.unquote(yol) or 'index.html'
        tam = os.path.normpath(os.path.join(klasor, yol))
        if not tam.startswith(klasor) or not os.path.isfile(tam):
            self.yanit('', kod=404)
            return
        with open(tam, 'rb') as f:
            govde = f.read()
        if yol == 'index.html':
            yaz(f'SAYFA AÇILDI {v}')
            self.yanit(giris_sayfasi(govde.decode('utf-8'), v), 'text/html; charset=utf-8')
        elif yol in ('main.dart.js', 'flutter_bootstrap.js'):
            if v in ('V7', 'V8') and yol == 'main.dart.js':
                eski = govde
                govde = govde.replace(FIREBASE.encode(), f'http://localhost:{PORT}/_beklet/'.encode())
                yaz('FIREBASE ADRESİ ' + ('BULUNAMADI' if govde == eski else 'değişti'))
            yaz(f'DOSYA {v} {yol}')
            self.yanit(govde, 'text/javascript')
        elif yol == 'manifest.json':
            m = json.loads(govde)
            m['name'] = m['short_name'] = v
            self.yanit(json.dumps(m), 'application/manifest+json')
        else:
            tur = {'.js': 'text/javascript', '.mjs': 'text/javascript', '.wasm': 'application/wasm',
                   '.json': 'application/json', '.png': 'image/png', '.otf': 'font/otf', '.ttf': 'font/ttf',
                   }.get(os.path.splitext(yol)[1], 'application/octet-stream')
            self.yanit(govde, tur)


class Sunucu(http.server.ThreadingHTTPServer):
    def handle_error(self, istek, adres):
        pass  # Kapanan sayfanın yarım kalan istekleri günlüğü doldurmasın.


if __name__ == '__main__':
    yaz(f'Sunucu {PORT} portunda: {[v for v in VARYANTLAR if os.path.isdir(os.path.join(KOK, VARYANTLAR[v][0]))]}')
    Sunucu(('0.0.0.0', PORT), Isleyici).serve_forever()
