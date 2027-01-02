# HANDOFF.md: Devir notu

Son guncelleme: 2 Ocak 2027 (`claude/ios-dokunma-donma`).

## 2 Ocak 2027, iPhone'da basılmayan düğmeler ve donma (`claude/ios-dokunma-donma`, main'e birleştirilmedi)
- Kararlar ve nedenler: DECISIONS.md > "iPhone Uyumu". Kod: `web/index.html` (görünüm ayarı, kaymış sayfa, kopan çizim bağlantısı, yükleme yazısı), `.github/workflows/deploy-web.yml` (Flutter 3.50.4), `lib/app/ana_iskelet.dart` (gizli sekmede canlandırma durur), `lib/features/odak/canli_gorunumu.dart` (30 kare, tam piksel), `lib/main.dart` (temalar bir kez kurulur, iPhone'da sayfa zemini), `lib/core/sayfa_zemini_*.dart`. Test: `test/iphone_uyumu_test.dart`.
- Firebase en çok 5 sn beklenir, sonra yerel veriyle açılır: `lib/main.dart` (`_firebaseyeBaglan`, `_gelinceBagla`, `_AcilisKapisi`), `bulut_senkron_servisi.dart` (`_baglanmadanDegiseniIsaretle`). Firestore servisleri `FirebaseFirestore.instance`'a ilk kullanımda ulaşır; Firebase bağlanmadan da kurulabilirler. Test: `test/gec_baglanti_test.dart`.
- Simülatör denemesi: `claude/ios-deneme-duzenegi` dalı. Canlı sürüm ile yeni sürümü yan yana dener (Safari sekmesi, ana ekran simgesi, eski simge, klavye, çizim süreci kapatma, Firebase'in gelmemesi). Sonuç Actions günlüğünde; ekran görüntüleri de günlükte base64 olarak.
- Birleştirmeden sonra: gerçek bir iPhone'da ana ekran simgesinden açıp Ayarlar'a ve alt menüye basarak denenmeli.

## 2 Ocak 2027, tek seferlik SpeeTUS Ocak planı (`claude/ocak-plani-yukle`)
- Kararlar: DECISIONS.md > "Tek Seferlik Ocak Planı". Kod: `lib/features/takvim/ocak_plani.dart` (önizleme + yükleme), `ocak_plani_verisi.dart` (ÜRETİLDİ: 207 video, gün + ders + konu adı), `ocak_plani_dialogu.dart`; `AnaIskelet` `?plan=ocak2027` adresinde bulut ilk eşitlemesi bitince bir kez sorar (`BulutSenkronServisi.ilkEsitlemeTamam` eklendi, eşitleme bitince bildirir). Düğme yok.
- Günü geçen video yükleme gününe gelir; bitmiş ya da takvimde bekleyeni olan atlanır (ikinci açılış bir şey eklemez, kalıcı bayrak yok). Günlük yeni konu sınırı sorulmaz.
- Test: `test/ocak_plani_test.dart`. PR #32 ile main'de.
- 2 Ocak 2027 (`claude/ocak-plani-kaldir`): kullanıcı planı yükledi ve kodun kaldırılmasını istedi ("Yükledim. Kaldır"). Üç dosya, test, `AnaIskelet` bağlantı kontrolü ve `ilkEsitlemeTamam` kaldırıldı. Yerleşen çalışmalar kullanıcının verisinde kalır.

## 1 Ocak 2027, SpeeTUS kitap eşleştirmesi (`claude/speetus-kitap-eslesme`, PR #31, kullanıcının "Birleştir" onayıyla)
- Kararlar: DECISIONS.md > "SpeeTUS Kitap Eşleştirmesi". Kod: `lib/features/kutuphane/speetus_eslesme.dart` (konu adı → bölüm id), `speetus_eslesme_verisi.dart` (ÜRETİLDİ: 125 anahtar, 117 bölüm), `PlanDeposu._speetusBolumleriniIsaretle` (`calistim`, `hazirKlasorYukle`, `oncedenBitenleriAyarla` ve açılıştan çağrılır; yeni kayıt alanı yok, işaretlenecek bölüm yoksa veri değişmez, böylece senkron çakışması doğmaz). Test: `test/speetus_kitap_eslesme_test.dart`.

## 1 Ocak 2027, İlerleme paylaşımı (`claude/ilerleme-paylasimi`, main'e birleştirilmedi)
- Kararlar: DECISIONS.md > "İlerleme Paylaşımı". Kod: `lib/features/paylasim/` (özet, gönderim servisi, Ayarlar kartı), `PlanDeposu.ilerlemePaylasimKodu`, `main.dart` bağlantısı, `firestore.rules` yeni `ilerlemePaylasim` bloğu. Test: `test/ilerleme_paylasimi_test.dart`.
- Birleştirmeden sonra: `firestore.rules` Firebase konsolunda (Firestore > Kurallar) elle yayınlanmalı; yoksa yazma reddedilir.

## 1 Ocak 2027, Odak modülü (`claude/odak-modulu`, PR #27)
- Kararlar: DECISIONS.md > "Odak Modülü". Kod: `lib/features/odak/`.
- 5. sekme "Odak": sıradaki video kartı + Başlat, başka konu seç, ders başına canlı (dokununca değişir), "Önceden bitirdiklerini işaretle". İstatistik bölümü: bugün/hafta süresi, haftalık akvaryum, Test görünümü, derslere ve konulara göre süre.
- Tam ekran odak ekranı (`odak_sayac_ekrani.dart`): su altı sahnesi (saate göre gündüz/akşam/gece), büyüyen canlı, saat, Küçült / Bitti / Durdur, "Sıradaki derse geç".
- Veri (`PlanDeposu`): `kronometre` (çalışan sayaç) ve `odakCanlilari` (ders → canlı) buluttaki `odak` bölümünde; `OdakKaydi.saniye/baslangicMs`; `Konu.oncedenBitti` (`konuCalisildi` bunu da sayar).
- `canli_cizimleri.dart` Odak sayfasının çizim kodundan ÜRETİLDİ (160 SVG parçası); elle düzenleme.
- Tema: `morAna` → `anaRenk` (mavi), yeni `turuncuVurgu`; koyu tema lacivert; manifest tema rengi mavi.
- Yeni bağımlılık: `flutter_svg` (kullanıcı onayladı). `pubspec.lock` CI'da güncellenir, depoya yazılmadı.
- Testler: `test/odak_modulu_test.dart`, `test/odak_ekrani_test.dart`; İlerleme testi yeni bayrağa bağlandı.
- 1 Ocak 2027 (`claude/onceden-bitenler-test`, PR #28): "Önceden bitirdiklerini işaretle" düğmesi ders listesinin altında gözden kaçtığı için "Başka konu seç"in altına alındı; ekran için uçtan uca test eklendi (`test/onceden_bitenler_test.dart`).
- 1 Ocak 2027 (`claude/onceden-bitenler-kaldir`, PR #29): kullanıcı isteğiyle "Önceden bitirdiklerini işaretle" düğmesi ve ekranı (`onceden_bitenler_ekrani.dart`) ile testi kaldırıldı. `Konu.oncedenBitti` ve `PlanDeposu.oncedenBitenleriAyarla` duruyor: yapılmış 59 işaret bitti sayılmaya devam eder.
- Bilinen: kuyruk hareketi yok; Odak sekmesinde sürekli animasyon olduğu için o sekme `pumpAndSettle` ile test edilemez (testler `pump` kullanır).

## 1 Ocak 2027, Klasik Branşlar konuları ve bölüm gruplaması (`claude/klasik-konular`, kullanıcının "canlıya gönder" onayıyla)
- `klasikDersler` içine 11 derste 1110 konu eklendi ("Bölüm · Başlık"), kullanıcının ders notlarının içindekiler listelerinden. Fizyoloji'de içindekiler yoktu; 52 başlık sayfa başlıklarından çıkarıldı, kontrol edilmeli.
- Ders ekranında (yalnız Klasik) konular bölüm altında açılır kapanır gruplanır.
- Konu adı sınırı 80 → 160.
- Mevcut hesaplara konular kendiliğinden gelmez; müfredat değiştirmek verileri siler.
- Açık: takvimdeki konu seçme ekranı hâlâ düz liste.

## Durum
- **8 Aralık 2026, Bugün ekranı toplu konu ekleme düzeltmesi (`model2/bugun-toplu-konu-ekle`, PR #25 ile `main`'de, kullanıcının 8 Aralık onayıyla):**
  - `BugunEkrani._buguneKonuYerlestir` (`lib/features/bugun/bugun_ekrani.dart`) yalnızca tekil `int` beklediği için kutucuklarla çoklu konu veya "Dersler (Toplu Ekle)" sekmesinden ders seçilip "Takvime Ekle" (`List<int>`) basıldığında oluşan tip hatası giderildi.
  - Günlük yeni konu sınırı onayı eklenen toplam konu sayısına (`eklenecekSayi`) bağlandı, toplu kayıt (`depo.calismalariEkle`) ve bilgilendirme mesajı (`SnackBar`) eklendi (kullanıcı Seçenek 1'i seçti: tek düğme korundu).
  - `test/bugun_toplu_konu_test.dart` ile kutucuklu çoklu seçim, "Dersler (Toplu Ekle)" sekmesi ve doğrudan tekil konu ekleme testleri eklendi.
- **27 Kasım 2026, GitHub temizliği (`model2/github-temizlik`, PR #21 ile `main`'de):**
  - `github-pages` ortamı yalnızca `main` dalına kısıtlandı (`claude/*` ve `model2/*` yayın izinleri kaldırıldı).
  - PR birleşince otomatik dal silme (`delete_branch_on_merge`) açıldı.
  - İçeriği zaten `main`'e alınmış 29 eski dal + gereksiz `claude/s2-giris-yedek` dalı silindi (birleşmemiş aktif dallar ve kanıt dalları korundu).
  - Kullanılmayan 5 eski Secret (`ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`, `FIREBASE_SERVICE_ACCOUNT`, `FIREBASE_TESTERS`, `FIREBASE_WEB_APP_ID`) silindi; yalnızca aktif 5 Firebase Web anahtarı kaldı.
  - Eski Android döneminden kalan `.github/workflows/bootstrap-android.yml` kaldırıldı ve `README.md` güncel Web Mobil (PWA) durumuna göre yenilendi.
  - Not (Claude): dal silme `git ls-remote` ile doğrulandı. Ortam kısıtı ve Secret silme bu ortamdan görülemiyor (doğrulanmadı).
- **25 Kasım 2026, denetim 1. aşama (PR #20 ile `main`'de):** `claude/yayin-yalniz-main`,
  `claude/kayit-hatasi-uyari`, `claude/bulut-esitleme-onarim`, `claude/kayit-alan-koruma`
  (A1–A3 ve "yalnız main yayınlar").
- **1 Aralık 2026, denetim 2. aşama (PR #22 ile `main`'de, kullanıcının 27 Kasım onayıyla):**
  kullanıcının 25 Kasım kararları ve onayladığı bulgular ayrı dallarda, zincir halinde yapıldı;
  hepsi GitHub Actions'ta geçti:

| Dal | İçerik | CI |
|---|---|---|
| `claude/ekran-metin-duzeltmeleri` | B1, B2, B5, C4: kaybolan sayılar geri kondu, 320 px ekranda taşma yok, tahmini puan 45'e yükseltilmiyor, nöbet düğmesine sağlık simgesi | #89 geçti |
| `claude/veri-hesap-duzeltmeleri` | A4, A5, A6, A8: sıfırla/müfredat uyarıları doğru, hesap silmeden önce şifre doğrulaması, yarıda bozulan yedek veriyi değiştirmez, eski kayıtta müfredat tanınır, çalışılmamış konunun tekrarları sınıra sayılmaz, grup puanı haftalık | #90 geçti |
| `claude/sinav-tarihi-secimi` | Karar 1: 27 Mart veya 22 Ağustos 2027 (karşılama + Ayarlar) | #92 geçti |
| `claude/bilissel-icerik-kaldir` | Karar 2 ve 3: Bilişsel & Uyku, nefes/panik, kafein, Kokpit, %70 Kurtarma Modu kaldırıldı | #98 geçti |
| `claude/affet-dagit` | Karar 6: "Tekrarları affet & dağıt" gecikenleri günlük sınırla dağıtır, yapıldı saymaz | #100 geçti |
| `claude/ders-paylasimi-istege-bagli` | Karar 7: son ders paylaşımı Ayarlar'dan açılır, varsayılan kapalı | #101 geçti |
| `claude/puan-secenek-c` | Karar 8: puan her yerde 1 konu = 10, 1 soru = 1; odak süresi "dk"; sabit "22 Ağustos" metinleri seçilen tarihe bağlandı | #102 geçti (212 test) |
| `claude/ornek-kitap-kaldir` | Karar 9: örnek kitap kaldırıldı; cihazdan, yedekten ve buluttan da siliniyor | #104 geçti (217 test) |
| `claude/belgeler-guncel` | A11: DECISIONS/README güncel; A9: kalan kanıt testleri kalıcı testlere alındı; `main` (PR #21) ile birleştirildi | #105 geçti (220 test) |

Zincir: `main` ← yukarıdaki dallar, tablo sırasıyla. Son dal `main`'i (PR #21) de içerir.
GitHub Pages yayın kaydı: `eae31a5`, 1 Aralık 2026 01:41 UTC (deploy işi başarılı).

- **1 Aralık 2026, B4 ve F.T. time gizleme (PR #23 ile `main`'de, kullanıcının 1 Aralık onayıyla):**

| Dal | İçerik | CI |
|---|---|---|
| `claude/bugun-kisayollar` | B4 (kullanıcı "A · Kısayol şeridi" seçti): Bugün'ün üstünde yalnız Rehber ve Ayarlar; altında adı yazan Denemeler, Defterler, İlerleme, Grup. Uçtan uca ekran turu yardımcısı iki yöne kaydırıyor ve hata işleyiciyi `finally` ile geri alıyor | #112 geçti (221 test) |
| `claude/ft-anlatim-gizle` | F.T. time gizliyken Tanıtım turu slaytı, Rehber bölümü ve ilk gün adımı, İlerleme'deki Odak / Biten döngü / Odak süresi kutuları, odak grafiği, derslere göre odak listesi, haftalık özetteki odak satırı ve Ayarlar'daki "F.T. TIME" bölümü gösterilmiyor; numaralar ve slayt sayısı kendiliğinden ayarlanıyor | #115 geçti (221 test) |

Zincir: `main` ← `claude/bugun-kisayollar` ← `claude/ft-anlatim-gizle`.

## 1 Aralık 2026, tekrar planı isteğe bağlı (PR #24 ile `main`'de, kullanıcının 1 Aralık onayıyla)

| Dal | İçerik | CI |
|---|---|---|
| `claude/tekrar-plani-istege-bagli` | Kullanıcı kararı (1 Aralık 2026): tekrar planı isteğe bağlı. Ayarlar > Plan > "Tekrar planı" (tümü) + konu ekranında "Bu konu için tekrar planı"; ikisi de başta açık. Kapalıyken R0–R4 tekrarları hiçbir yerde oluşmaz/görünmez, günlük sınıra sayılmaz; yapılmış kayıtlar silinmez, açınca döner. Konu kaydında `tekrarKapali` yalnız kapalıyken yazılır; genel anahtar `ayarlar` bölümüyle eşitlenir | #118 geçti (227 test) |

## Sıradaki adım
1. Yayından sonra canlı sitede kontrol (GitHub yayın kaydı).
2. Açık soru (sorulmadı): Ayarlar'daki "ARKA PLAN" kartı (pil/bildirim) ve "GELİŞMİŞ >
   Sayaç testi" de yalnız sayaçla ilgili. Arka plan bildirim sorunu kapsam dışı olduğu için
   dokunulmadı.
3. 2. aşama dalları ve kanıt dalları (`claude/kanit-testleri-main`, `claude/kanit-testleri-uc`)
   silinebilir (içerikleri `main`'de ya da artık gereksiz). Bu ortamdan dal silinemiyor (403).

## Kanıt testleri (A9)
KANIT-01…17'nin karşılığı artık kalıcı testlerde. KANIT-03 (%70 Kurtarma Modu) özellik
kaldırıldığı için düştü.

## Bilinen sorunlar / notlar
- 27 Kasım'da iki model aynı saatlerde depoya yazdı (`model2`: GitHub temizliği; Claude:
  2. aşama). Kod çakışması olmadı; README ve HANDOFF elle birleştirildi.
- Bulut eşitlemesinin Firestore tarafı (sunucudan okuma, önbellek olaylarını atlama) gerçek
  Firebase'de denenmedi; testler sahte bulutla.
- `kurtarmaModuAktif` alanı eski kayıtlarla uyum için kayıtta duruyor; hiçbir şeyi etkilemiyor.
- Arka planda süre bitince bildirim gelmemesi (17 Ekim 2026 notu) planın dışında.

## Calisma kurali
- Tek yazar: baska model calisiyorsa dokunma. Isi birakirken bu dosyayi guncelle.
