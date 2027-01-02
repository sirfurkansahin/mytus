// Android Chrome taklidi (Playwright): yeni sürüm Android'de bir şey bozmuş mu?
import { chromium, devices } from 'playwright';
import fs from 'node:fs';

const adres = 'http://localhost:8080';
const iste = (y) => fetch(adres + y);
fs.mkdirSync('cikti', { recursive: true });
const tarayici = await chromium.launch();
for (const v of ['V0', 'V4']) {
  await iste(`/_ayar?v=${v}&tohum=var`);
  const b = await tarayici.newContext({ ...devices['Pixel 7'], serviceWorkers: 'block' });
  const s = await b.newPage();
  const hatalar = [];
  s.on('pageerror', (e) => hatalar.push(String(e)));
  const t0 = Date.now();
  await s.goto(adres + '/mytus/');
  await s.waitForFunction(() => !document.getElementById('loading') && document.querySelector('flutter-view'), null, { timeout: 60000 });
  await s.waitForTimeout(3000);
  const { width: en, height: boy } = s.viewportSize();
  const resim = (ad) => s.screenshot({ path: `cikti/android-${v}-${ad}.jpg`, type: 'jpeg', quality: 45, scale: 'css' });
  const sekme = async (i) => { await s.touchscreen.tap(en * (i + 0.5) / 5, boy - 34); await s.waitForTimeout(1500); };
  console.log(v, 'ekran', en, boy, 'açılış', Date.now() - t0 - 3000, 'ms', await s.evaluate(() => document.querySelector('meta[name=viewport]').content));
  await resim('1-bugun');
  for (const [i, ad] of [[1, 'dersler'], [2, 'takvim'], [3, 'kutuphane'], [4, 'odak']]) { await sekme(i); await resim(`2-${ad}`); }
  await sekme(0);
  await s.touchscreen.tap(en - 40, 48); await s.waitForTimeout(1500); await resim('3-ayarlar');
  await s.touchscreen.tap(28, 28); await s.waitForTimeout(1500); await resim('4-geri');
  await sekme(1);
  await s.touchscreen.tap(en / 2, 260); await s.waitForTimeout(1500);
  await s.touchscreen.tap(en * 0.4, 92); await s.waitForTimeout(800);
  await s.keyboard.type('Deneme konusu'); await s.waitForTimeout(500); await resim('5-konu-yazildi');
  await s.keyboard.press('Enter'); await s.waitForTimeout(1200); await resim('6-konu-eklendi');
  console.log(v, 'hatalar', JSON.stringify(hatalar));
  await b.close();
}

// Firebase gelmezse uygulama açılıyor mu (2 Ocak 2027)? gstatic.com/firebasejs istekleri
// yanıtsız bırakılır (beklet) ya da engellenir (kes). Cihazdaki veri bir hesabınmış gibi
// hazırlanır: o arada yapılan değişiklik "bekleyen" işaretlenmeli.
let hata = 0;
const dogru = (kosul, ad) => { console.log(kosul ? '  TAMAM' : '  HATA', ad); if (!kosul) hata++; };
const tohum = JSON.parse(fs.readFileSync(process.env.TOHUM || '.github/ios-deneme/tohum.json', 'utf8'));
tohum.misafirModu = false;
const HEPSI = /gstatic\.com\/firebasejs\//;
for (const [ad, v, kalip, is] of [
  ['eski sürüm, 3 dosya yanıtsız', 'V0', HEPSI, 'beklet'],
  ['yeni sürüm, 3 dosya yanıtsız', 'V4', HEPSI, 'beklet'],
  ['yeni sürüm, 3 dosya engelli', 'V4', HEPSI, 'kes'],
  ['yeni sürüm, 1 dosya yanıtsız', 'V4', /firebasejs\/.*firebase-firestore\.js/, 'beklet'],
  ['yeni sürüm, kimlik adımının dosyası yanıtsız', 'V4', /apis\.google\.com/, 'beklet'],
]) {
  console.log(`FIREBASE ${ad}`);
  await iste(`/_ayar?v=${v}&tohum=birak`);
  const b = await tarayici.newContext({ ...devices['Pixel 7'], serviceWorkers: 'block' });
  await b.addInitScript((veri) => {
    if (location.pathname !== '/mytus/') return;
    window.addEventListener('flutter-first-frame', () => { window._ilkKare = Date.now(); });
    if (localStorage.getItem('mytus_data.json')) return;
    localStorage.setItem('mytus_data.json', veri);
    localStorage.setItem('mytus_senkron_durumu', JSON.stringify({ sahipUid: 'deneme_uid', bekleyen: [] }));
  }, JSON.stringify(tohum));
  const tutulan = [];
  let ilkIstek = 0;
  await b.route(kalip, (r) => { ilkIstek ||= Date.now(); return is === 'kes' ? r.abort() : void tutulan.push(r); });
  const s = await b.newPage();
  const hatalar = [];
  // Engellenen dosyanın kendi "indirilemedi" iletisi beklenen şey; başka hata olmamalı.
  s.on('pageerror', (e) => { if (!/dynamically imported module: https:\/\/www\.gstatic\.com\/firebasejs/.test(String(e))) hatalar.push(String(e)); });
  const { width: en, height: boy } = s.viewportSize();
  const dosya = 'firebase-' + ad.replace(/[^\wçğıöşü]+/g, '-');
  const resim = (x) => s.screenshot({ path: `cikti/${dosya}-${x}.jpg`, type: 'jpeg', quality: 45, scale: 'css' });
  const kayit = () => s.evaluate(() => ({
    konuVar: (localStorage.getItem('mytus_data.json') || '').includes('Nöbet konusu'),
    durum: JSON.parse(localStorage.getItem('mytus_senkron_durumu') || '{}'),
  }));
  const acildiMi = (ms) => s.waitForFunction(() => window._ilkKare, null, { timeout: ms }).then((x) => x.jsonValue(), () => 0);
  await s.goto(adres + '/mytus/');
  const ilkKare = await acildiMi(20000);
  await s.waitForTimeout(1500);
  await resim('1-acilis');
  console.log('  ilk istekten', ilkKare ? ilkKare - ilkIstek + ' ms sonra açıldı' : 'sonra 20 sn içinde açılmadı', '· tutulan istek', tutulan.length);
  if (v === 'V0') {
    dogru(ilkIstek && !ilkKare, 'kontrol: eski sürüm bu durumda açılmıyor');
    await b.close();
    continue;
  }
  dogru(ilkIstek && ilkKare && ilkKare - ilkIstek < 8000, 'en çok 5 sn bekleyip açıldı');

  // Dersler > ilk ders > konu ekle.
  await s.touchscreen.tap(en * 0.3, boy - 34); await s.waitForTimeout(1500);
  await s.touchscreen.tap(en / 2, 260); await s.waitForTimeout(1500);
  await s.touchscreen.tap(en * 0.4, 92); await s.waitForTimeout(800);
  await s.keyboard.type('Nöbet konusu'); await s.waitForTimeout(500);
  await s.keyboard.press('Enter'); await s.waitForTimeout(2000);
  await resim('2-konu-eklendi');
  let k = await kayit();
  dogru(k.konuVar, 'eklenen konu cihaza yazıldı');
  dogru(k.durum.sahipUid === 'deneme_uid' && k.durum.bekleyen?.includes('plan'), `"plan" bekleyen işaretlendi: ${JSON.stringify(k.durum)}`);

  // Dosyalar sonradan gelirse açık ekran bozulmamalı.
  await b.unroute(kalip); // tutulan istekleri de bırakır
  await s.waitForTimeout(8000);
  await resim('3-sonradan-gelince');
  console.log('  Firebase dosyaları geldi mi:', await s.evaluate(() => [!!window.firebase_core, !!window.firebase_auth, !!window.firebase_firestore].join()));
  dogru((await kayit()).durum.bekleyen?.includes('plan'), 'bağlantı gelince işaret duruyor');

  // Sonraki açılış, engelsiz: konu ve işaret yerinde olmalı.
  await s.reload();
  dogru(await acildiMi(20000), 'sonraki açılış geldi');
  await s.waitForTimeout(3000);
  await resim('4-sonraki-acilis');
  k = await kayit();
  dogru(k.konuVar && k.durum.bekleyen?.includes('plan'), 'sonraki açılışta konu ve işaret yerinde');
  dogru(hatalar.length === 0, `sayfa hatası yok ${JSON.stringify(hatalar)}`);
  await b.close();
}
await tarayici.close();
console.log(hata ? `${hata} KONTROL TUTMADI` : 'HEPSİ TAMAM');
process.exit(hata ? 1 : 0);
