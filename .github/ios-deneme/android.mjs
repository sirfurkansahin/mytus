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
// Açılışta çizim bağlantısı koparsa (V5) sayfa kendini yenileyip geliyor mu? V6: eski sürüm.
for (const v of ['V6', 'V5']) {
  await iste(`/_ayar?v=${v}&tohum=var`);
  const b = await tarayici.newContext({ ...devices['Pixel 7'], serviceWorkers: 'block' });
  const s = await b.newPage();
  let kez = 0;
  s.on('load', () => kez++);
  await s.goto(adres + '/mytus/');
  await s.waitForTimeout(15000);
  await s.screenshot({ path: `cikti/android-${v}-bozuk-acilis.jpg`, type: 'jpeg', quality: 45, scale: 'css' });
  console.log(v, 'bozuk açılış: sayfa', kez, 'kez yüklendi, yükleme perdesi', await s.evaluate(() => !!document.getElementById('loading')));
  await b.close();
}
await tarayici.close();
