# DECISIONS.md: Kararlar

Son guncelleme: 27 Kasim 2026 (en sondaki "Denetim Sonrası Kararlar" bölümü). Bu kararlar kullanici tarafindan onaylandi. Degistirmeden once kullaniciya sor.

Not: Yerini yeni bir karara bırakan satırlar silinmedi; yanlarına **(Değişti, tarih: ...)** notu düşüldü. Çelişki varsa en yeni karar geçerlidir.

| Konu | Karar |
|---|---|
| Urun | Calisma sureci takibi + planlama. Soru bankasi degil. Tibbi icerik yok; ISTISNA (6 Kasim 2026): kucuk, salt-okunur "Referans" (hazir skorlar, mekanizma sablonlari) serbest. |
| Kullanicilar | Kullanicinin arkadaslari, 2-10 kisi, hepsi Android ve 18+. Ucretsiz. **(Değişti, 6 Kasım 2026:** Web Mobil uygulama; iPhone ve Android tarayıcılarda çalışır.) |
| Uygulama adi / modul | MY TUS / "F.T. time" (odak sayaci modulu) |
| Paket adi | com.mytus.app |
| Teknoloji | Flutter + Firebase Spark. Puan hesabi istemcide. |
| Surumler | Surum 1: planlama + takvim + F.T. time, hesapsiz/yerel. Surum 2: Google girisi, bulut, davet kodlu grup, haftalik puan tablosu, istege bagli konu paylasimi, KVKK ekranlari |
| Veri (Surum 2) | Takma ad + e-posta + calisma verisi. Notlar ozel, asla paylasilmaz. |
| Puan tablosu | Haftalik sifirlanir |
| Paylasim | Istege bagli (opt-in), yalnizca konu adlari |
| Plan olusturma | Resmi TUS sinav tarihi `22 Agustos 2027` olarak sabitlendi (2 Kasim 2026 kullanici karari). **(Değişti, 25 Kasım 2026:** 27 Mart 2027 ile 22 Ağustos 2027 arasında seçilir.) |
| Hazir icerik ve Mufredat | Çift Müfredat desteği (3 Kasım 2026 kullanıcı kararı): Başlangıç karşılama ekranında iki seçenek sunulur: 1) **Klasik Branşlar** (11 branş: Anatomi, Fizyoloji, Biyokimya, Patoloji, Farmakoloji, Mikrobiyoloji - Temel; Dahiliye, Pediatri, Genel Cerrahi, Kadın Doğum, Küçük Stajlar - Klinik; Dersler ekranında Temel/Klinik sekme ayrımı aktif). 2) **SpeeTUS Sarmal Sistem** (19 Sistem Paketi ve hazır video alt konuları; tek liste, sekmesiz). Kullanıcı ayrıca Ayarlar ekranından dilediği zaman müfredat tarzını değiştirebilir veya sıfırlayabilir. |
| Dagitim | Android icin Firebase App Distribution (APK); iPhone ve tarayici testi icin GitHub Pages (Web / PWA: `https://sirfurkansahin.github.io/mytus/`) (3 Kasim 2026 kullanici karari - Secenek 1). **(Değişti, 6 Kasım 2026:** APK kaldırıldı; yalnız Web Mobil, GitHub Pages.) |
| KVKK | Hafif uyum: aydinlatma metni, ilk giriste onay, hesap/veri silme, minimum veri |
| Gelir | Yok |
| Derleme | GitHub Actions |
| Yapay zeka ozelligi | Ileride dusunulecek |
| Tasarim | Faz 3 ekran taslaklari ONAYLANDI (16 Ekim 2026). Kopya: `docs/tasarim/`. Ana renk mor, tema telefona uyar, alt menu Bugun/Dersler/Takvim/F.T. time. |
| Takvime yerlestirme | Iki yol da olacak: konu detayinda "Takvime ekle" (gun secilir) ve takvimde gune dokunup "+ Konu yerlestir". |
| Puan kurali | Tamamlanan odak suresi kadar puan (ornek: 1 dakika = 1 puan). Sure ayarindan bagimsiz. Yalnizca TAMAMLANAN donguler puan kazandirir (yarim birakilan puan getirmez), kullanici karari 16 Ekim 2026. **(Değişti, 25 Kasım 2026:** puan her yerde Seçenek C: 1 konu = 10, 1 soru = 1. Odak süresi puana çevrilmez, dakika olarak gösterilir.) |
| F.T. time varsayilan sureler | 25 dk calisma, 5 dk kisa mola, 15 dk uzun mola, her 4 dongude bir uzun mola. Ayrica rapora uygun tek dokunusla **"Derin blok (50/10/20 dk)"** ve **"Klasik (25/5/15 dk)"** hazir secim cipleri eklendi (3 Kasim 2026). Kullanici degistirebilir. |
| Firebase projesi | Ad: mytus, Spark plani, Google hesabi: kullanicinin kendi hesabi. Google Analytics ACIK (kullanici karari, 16 Ekim 2026). |
| Analytics sonucu | Analytics, cihaz/kullanim verisi toplar. Uygulamaya eklendiginde aydinlatma metnine yazilmali ve ilk giriste onay alinmali. KARAR (16 Ekim 2026): Analytics SDK'si Surum 2'de, Google girisi ve KVKK ekranlariyla birlikte eklenecek. Surum 1 hicbir veriyi cihazdan cikarmaz. |

## Teknik kararlar (kullanici teknik secimleri bana birakti, 16 Ekim 2026)
| Konu | Karar ve neden |
|---|---|
| F.T. time sayac mantigi | Saniye saymak yerine BITIS SAATI saklanir; kalan sure her seferinde saatten hesaplanir (`lib/features/ft_time/ft_timer.dart`). Uygulama kapansa veya telefon uyusa bile sure dogru kalir. Duvar saati (DateTime.now) kullanilir, cunku Android alarmi da duvar saatine baglidir; kullanici telefonun saatini elle degistirirse sayac sapar (kabul edildi). |
| Sure bitince uyari | `AlarmManager.setAlarmClock` (Android'in "saat alarmi" turu): pil tasarrufundan en az etkilenen alarm turu, ayrica "tam zamanli alarm" izni istemez. Bildirim + titresim (bildirim kanalindan), kilit ekraninda gorunur, ses yok (kullanici karari 2-a). |
| Calisirken bildirim | Geri sayimli (chronometer) kalici bildirim; sistem kendisi gosterir, uygulama calismasa da akar. On plan servisi (foreground service) prototipte KULLANILMADI; olcum yetersizse eklenecek. |
| Ek paket kullanmama (Parca 1) | Bildirim/alarm/kayit icin ucuncu taraf paket kullanilmadi, kucuk Kotlin kodu yazildi (`android/.../TimerNotifier.kt`, `TimerAlarmReceiver.kt`, `MainActivity.kt`). Neden: kod yerelde derlenemiyor (yalnizca Actions'ta); paketlerin surum/Gradle uyumsuzluklari (ornegin bazi bildirim paketleri ek Gradle ayari ister) kor calisirken risk. Android'in kendi siniflari sabit ve bilinen. Kalici veri depolama secimi (Parca 2) ayri karar. |
| Prototip kapsami | Tek test ekrani (1/5/25 dk, baslat/duraklat/sifirla). Amac: arka plan guvenilirligini realme GT 2'de olcmek. Ekranda "Alarm olcumu" paneli: alarm gercekten ne zaman tetiklendi, kac sn gecikti, hic tetiklenmedi mi. |
| Pil rehberi | Ilk acilista ve istenince "Pil ayarlarini ac" rehberi (kullanici karari 3-a): bildirim izni, pil kisitlamasi yok, arka planda calismaya izin / otomatik baslatma. Menu adlari markaya gore degisebilir; realme icin yollar DOGRULANMADI. |
| Bilinen sinirlar | Telefon yeniden baslarsa alarm silinir (sayac acilinca bitis saatine bakilip "bitti" gosterilir). Zorla durdurulan (Force stop) uygulamada alarm calismaz. |
| Veri saklama (Parca 2 & Web) | Android'de telefonun uygulama klasorunde (`mytus_data.json`), Web ortaminda ise tarayicinin `localStorage` alaninda saklanir (`lib/core/veri_kaydi.dart`). Yazma once gecici dosyaya, sonra yer degistirme (yazarken kapanirsa eski veri bozulmaz). Ek paket yok (Android'de Kotlin kanali `com.mytus.app/storage`, Web'de yerel browser storage). Dosya bozuksa/okunamazsa uygulama ustune yazmaz, "Tekrar dene" ekrani gosterir. |
| Not yazma kaydi | Yazarken her tusta degil, 500 ms sessizlikten sonra veya sayfa kapanirken/uygulama arka plana giderken kaydedilir. |
| Flutter surumu | (`build-apk.yml` 6 Kasım 2026'da kaldırıldı; sürüm artık yalnız `deploy-web.yml` içinde.) `build-apk.yml` ve `deploy-web.yml` icinde 3.47.7'ye SABITLENDI (17 Ekim 2026). Neden: kod yerelde derlenemiyor, "stable" kaydiginda otomatik surum atlarsa gecen gun yesil olan derleme bozulabilir. Surum yukseltme bilincli yapilir ve once Actions'ta denenir. **(Değişti, 2 Ocak 2027:** 3.50.4; neden: "iPhone Uyumu" bölümü.) |
| On plan servisi (17 Ekim 2026) | KULLANICI TESTI 6: pil ayari YAPILMADAN sure bitince bildirim GELMEDI (uygulamada sayac dogru bitmis gorunuyordu, bildirim izni aciktı). Karar (kullanici 3-a): sayac calisirken `TimerService` (on plan servisi, tur: specialUse) calisir ve "calisan sayac" bildirimini tutar; boylece sistem uygulama surecini oldurup alarmi silemez. Sure takibi yine `setAlarmClock` ile; sure bitince alici servisi durdurur ve "Sure bitti" bildirimini gosterir. Servis baslatilamazsa duz bildirime donulur. Sayac ekraninda pil kisitlamasi varsa kapatilabilir uyari + "Pil ayarlarini ac" dugmesi. SONUC (17 Ekim 2026): servisle de bildirim GELMEDI; neden olculmedi, sorun kullanici karariyla NOTA ALINDI (HANDOFF.md > Bilinen sorunlar). Servis dalda duruyor, ama calistigi kanitlanmadi. |
| Ek Flutter paketi | Yalnizca `flutter_localizations` (Flutter'in kendi paketi): tarih secici ve sistem yazilari Turkce. |
| Karsilama (Parca 2) | Sinav tarihi `22 Agustos 2027` sabit. Hazir dersler tek liste olarak baslangicta secili; istenmeyenin cipi kaldirilir; "+ Kendi dersimi ekle" ile ders eklenir. Temel/Klinik ayrimi yoktur. **(Değişti:** 3 Kasım 2026'dan beri iki müfredat var, yukarıdaki "Hazir icerik ve Mufredat" satırı; Klasik Branşlar'da Temel/Klinik ayrımı vardır. 25 Kasım 2026'dan beri sınav tarihi iki dönemden biri seçilir.) |
| Konu ekleme (Parca 2) | Hazir dersler kendi iclerindeki zengin alt konularla birlikte otomatik gelir; ayrica ders detayinda hizli ekleme kutusuyla kullanici kendi konusunu da ekleyebilir. |
| Not bicimi (Parca 2) | Duz yazi, konu basina tek not alani (kullanici karari 4-a). |
| Ders/konu kurallari | Ad bosluklari temizlenir, bos olamaz, en fazla 80 karakter. Ayni adli ders tekrar eklenemez (buyuk/kucuk harf ayirt edilmez, tum liste tekildir). Ayni derste ayni adli konu eklenemez. Ders silinince konulari ve notlari da silinir (onay sorulur). Ders ve konu adi degistirilebilir. |
| Ders detayi ekrani | Onayli tasarimda yoktu; Dersler -> konu listesi icin ayni gorsel dille EKLENDI. |
| "Calisildi" sayisi | Bir konuda en az bir yerlestirme "Calistim" ile isaretlenince konu "calisildi" sayilir (Parca 3'te baglandi). |

## Takvim ve tekrar motoru (Parca 3, 16 Ekim 2026 & Rapor guncellemesi 3 Kasim 2026)
Kullanici onayli kurallar ve TUS Birincilik ve Maksimum Bilissel Performans Raporu guncellemeleri:

| Konu | Karar |
|---|---|
| Her yerlestirme kendi serisi | Bir konu birden fazla gune yerlestirilebilir; her yerlestirme ("Calisma") kendi tekrar serisine sahiptir ("Tur 1/3, Tur 2/3, Tur 3/3"). Tur numarasi = ayni konunun yerlestirmeleri arasinda tarih sirasi. (ONAYLI) |
| "Calistim" | Yerlestirmenin gunu bugune cekilir ve tekrar zinciri BUGUNDEN baslar. Geri alinabilir (yapilan tekrar kayitlari da silinir). (ONAYLI) **(Değişti, 1 Aralık 2026:** konunun ya da genel tekrar planı kapalıysa tekrar zinciri kurulmaz; bkz. en son bölüm.) |
| R0 (Aksam tekrari) | Bugun en az 1 konu "Calistim" olarak isaretlendiginde Bugun ekraninda **"R0 · Aksam uyku oncesi beyaz sayfa tekrari"** hatirlatma karti gosterilir (uyku sirasinda hipokampal-neokortikal pekistirme oncesi 15-20 dk). (ONAYLI - 3 Kasim 2026) **(Değişti, 25 Kasım 2026:** uyku/beyin açıklaması kaldırıldı; kart "R0 · Akşam beyaz sayfa tekrarı" adıyla kalır.) |
| Tekrar gunleri (R1–R4) | Asagidaki R1–R4 tablosu; sinava kalan gun, ilk calismanin gununden hesaplanir. Tablodaki satirlar arasi degerlerde en yakin ALT satir kullanilir; 7 gunden azda 7 gunluk satir. (ONAYLI - 3 Kasim 2026) |
| Gecikme kaymasi | Bir tekrar gec yapilirsa sonrakiler ayni gun sayisi kadar kayar (ornek: 1. tekrar 2 gun gec yapilirsa sonrakiler de 2 gun gecikir). Tekrarlar saklanmaz, taban tarih + birikmis gecikmeden TURETILIR. (ONAYLI) |
| Sinav siniri | Hicbir tekrar sinavdan sonraya kalmaz; en gec sinavdan 1 gun once. (ONAYLI) |
| Gunluk sinir | Varsayilan 10 tekrar/gun; fazlasi ertesi gune kayar. Yapilan ve geciken tekrarlar sinira sayilmaz. |
| Siralama | Tekrar yalnizca konu "Calistim" yapildiktan sonra ve yalnizca SIRADAKI tekrar yapilabilir; sonrakiler gorunur ama kapali. |
| Gecikenler | Bugun ekraninda "Geciken": gunu gecmis ama yapilmamis yerlestirmeler + gunu gecmis, sirasi gelmis tekrarlar. |
| Yerlestirme sinirlari | Gecmis gune ve sinav gunu/sonrasina yerlestirilemez. Sinav tarihi yoksa 1 yila kadar. |
| Tur sayisi | Varsayilan **3** (Rapor Bolum 6: "3 faz, 3 tur, R0–R4"; 3 Kasim 2026 kullanici onayi). Ayarlardan 1-5 arasi degistirilebilir. |
| Kod yeri | `lib/features/takvim/` (motor saf fonksiyon: `tekrar_motoru.dart`, birim testli). Tum veri hala tek JSON dosyasinda (`calismalar` anahtari). |

## Ayarlar, F.T. time ve puan (Parca 4a, 16 Ekim 2026)
| Konu | Karar |
|---|---|
| F.T. time blok presetleri | Rapordaki 50/10/20 dk "Derin blok" ve 25/5/15 dk "Klasik Pomodoro" ayarlardan veya sayactan tek dokunusla secilebilir (3 Kasim 2026). |

## Deneme Sınavı & Bilişsel Hata Analizi (Modül 1, 3 Kasım 2026)
| Konu | Karar ve Neden |
|---|---|
| Soru ve Süre Formatı | 200 soru (100 Temel TTBT + 100 Klinik KTBT; oturum başına 135 dk). Net hesabı: Doğru - Yanlış/4. |
| Ağırlıklı Puanlar | Klinik Ağırlıklı K = 0.4 TTBT + 0.6 KTBT; Temel Ağırlıklı T = 0.6 TTBT + 0.4 KTBT. |
| ÖSYM 85 EBAP Puanlama | Sınav Puanı = 55 + 30 * [7(AP - X) - S] / [7(EBAP - X) - S] formülü ile 85 tavanına göre ölçeklenir. |
| A–F Hata Sınıfları | A: Bilgi kusuru, B: Yanlış biliyordum (Emin + Yanlış), C: Okuma/kurgu, D: Mantık/halka, E: Süre/yorgunluk, F: Form/dikkat. |
| Hiperdüzeltme Alarmı | "Emin + Yanlış" hücresindeki hatalar yanlış inanç olduğundan AYNI GÜN düzeltilmelidir uyarısı verilir. |
| Kalibrasyon Farkı | Ortalama Güven - Doğruluk (hedef mutlak değer <= %5). +%8 üzeri aşırı güven alarmı üretir. |

## Özel Defterler & Akıllı Havuz (Modül 2, 3 Kasım 2026)
| Konu | Karar ve Neden |
|---|---|
| Hata Defteri & Çeldirici Bankası | Denemelerden ve soru çözümlerinden gelen hatalar toplanır. Her yanlış için 3 zorunlu alan: karışan çeldirici, ayıran tek kriter ve adayın kendi kuralı. "Pekiştirildi" takibi vardır. |
| Sınıflama & Skor Defteri (Tuzak Sınıfı 8) | Mantıkla türetilemeyen ezber skorlar için 10+ hazır TUS skoru (Hinchey, Hodgkin IPS, Child-Pugh, Wells, CURB-65, Ranson vb.) kütüphanesi ve kullanıcının özel skor ekleme imkanı. |
| Mekanizma Zincirleri (Illness Script) | 6 branş için 5 halkalı şablonlar (Dahiliye, Farmakoloji, Biyokimya, Mikrobiyoloji, Fizyoloji, Anatomi). Ayıran özellik ve "Neden?" açıklaması zorunlu. |
| 3 Dakikalık Vaka Kartı | Klinisyen/intörn adayların nöbet ve servisteki hastaları 3 dakikada TUS formatına dönüştürme aracı. |

## Sınav Anı, Panik Protokolü & Provalar (Modül 4, 4 Kasım 2026)
**(Değişti, 25 Kasım 2026:** panik/nefes protokolü ve ara dinlenme protokolü kaldırıldı; prova ve beklenen değer kalır.)

| Konu | Karar ve Neden |
|---|---|
| 90 sn Panik / Nefes Protokolü | Huberman Lab 84 sn (7 döngü x 12 sn) Döngüsel İç Çekme (Cyclic Sighing) animasyonlu rehberi + Jamieson bilişsel yeniden değerlendirme kartı. **(Kaldırıldı, 25 Kasım 2026.)** |
| Gerçek Saat Sınav Provası (135 Dk) | 100 soru, 135 dk geri sayım, çeyrek dilim tempo kontrolü (25., 50., 75., 100. sorular), doğrudan Deneme Kaydetme ekranına aktarım. |
| Ara Dinlenme Protokolü (135 Dk) | TTBT ve KTBT oturumları arasında cevap tartışmasını engelleyen sıfırlama rehberi. **(Kaldırıldı, 25 Kasım 2026.)** |
| Beklenen Değer (EV) & Cevap Değiştirme | 2 şık elendiğinde işaretlemenin beklenen net kazancı (+0.167 net) ve cevap değiştirme kuralları. |

## Master Yönetim Kokpiti & "Eğer–O Zaman" Algoritmaları (Modül 5, 4 Kasım 2026)
**(Kaldırıldı, 25 Kasım 2026:** Kokpit, bilişsel göstergeler ve %70 Kurtarma Modu kaldırıldı; yoğun günler için "Zor gün / nöbetteyim" kalır. Aşağıdaki satırlar yalnız geçmiş kayıttır.)

| Konu | Karar ve Neden |
|---|---|
| Master Yönetim Kokpiti | Haftalık 8 Bilişsel + 4 Sınav Göstergesini ve 0-100 Kompozit Bilişsel Sağlık Skorunu tek ekranda birleştirir. |
| 8 Bilişsel Gösterge | 1. Kalibrasyon Farkı, 2. Aşırı Güven Alarmı, 3. Uyku Süresi & Sirkadiyen Sapma, 4. Prefrontal Korteks & C Tipi Hata Oranı, 5. Test Kaygı Puanı, 6. R1 Tekrar Geçiş Oranı, 7. R3 Tekrar Geçiş Oranı, 8. Odak Puanı & Ağır Analitik Tavan. |
| 4 Sınav Göstergesi | Temel Net (TTBT), Klinik Net (KTBT), Klinik Ağırlıklı K Puanı (0.4 TTBT + 0.6 KTBT), Tahmini ÖSYM 85 EBAP Puanı. |
| Otomatik "Eğer–O Zaman" Motoru | C hatası > %15 ➔ %70 Kurtarma Modu; Kalibrasyon > +%8 ➔ Çeldiriciye tersini düşün; Son çeyrek hatası > 1.5x ➔ Tempo & mikro nefes molası; Kaygı ≥ 7 ➔ 90 sn panik provaları; R1 < %75 ➔ Yeni konuyu %20 kıs; Uyku sapması > 30 dk ➔ Sirkadiyen sabitleme; EV ➔ 2 şık elendiğinde boş bırakma yasağı. |

## Kullanım Rehberi & Görsel Tanıtım Turu (4 Kasım 2026 - Kullanıcı Kararı: Seçenek 1 Hibrit Model)
| Konu | Karar ve Neden |
|---|---|
| Görsel Tanıtım Turu (TanitimTuruEkrani) | 5 tematik slayt (1. Planlama & R0-R4 Tekrarlar, 2. F.T. time & 3-4 Saat Tavanı, 3. Denemeler & Özel Defterler, 4. Sınav Anı & 90 sn Nefes, 5. Master Kokpit). Karşılama ekranında, Bugün ekranında, Rehberde ve Ayarlarda tek dokunuşla izlenebilir. **(Değişti, 25 Kasım 2026:** 2., 4. ve 5. slaytlar kaldırılan özelliklere göre yeniden yazıldı: "F.T. Time (Odak Sayacı)", "Sınav Provası & Stratejiler", "İlerleme, Çalışma Grubu & Bulut".) |
| Kullanım Rehberi & SSS (RehberEkrani) | 6 ana kategoride pratik soru-cevap rehberi: İlk gün adımları, R0-R4 tekrar formülleri, gecikme kayması, kafein kesilme alarmı, %70 kurtarma modu, A-F hata kodlaması, 90 sn panik protokolü, Beklenen Değer (EV) kuralı ve Master Kokpit göstergeleri. **(Değişti, 25 Kasım 2026:** kafein, uyku, %70 kurtarma modu ve 90 sn panik maddeleri kaldırıldı; 6. kategori çıkarıldı.) |


## Sadelestirme ve Rakip Analizi Kararlari (6 Kasim 2026 - Kullanici Karari)
Kaynak: pazar analizi ve ozellik budama raporu (4 Kasim 2026). Plan ayrintilari `docs/sadelestirme-plani.md` icinde.

| Konu | Karar |
|---|---|
| Budama yontemi | Ozellikler SILINMEZ, arayuzden GIZLENIR. Mevcut JSON verisi ve kullanici notlari korunur. |
| Hazir tibbi referans | Hazir skor listesi ve mekanizma sablonlari salt-okunur kucuk "Referans" olarak kalir. Yukaridaki "Tibbi icerik yok" karari buna gore guncellendi. |
| Grup motivasyonu (Surum 2) | Iki secenek de olacak: haftalik siralama VE ortak haftalik hedef. Kullanici hangisini gorecegini secebilir. |
| Gunluk limit | Iki sinir birlikte: gunde en fazla 4 YENI konu + en fazla 10 TEKRAR. (Eski "10 tekrar/gun" karari yeni konu siniriyla tamamlandi.) |
| Bildirim sorunu | Planlamanin DISINDA. Kullanici ozel bir zamanda kendisi ilgilenecek. Yeni gorevlerde bu soruna bagimlilik kurulmaz. Sorun HANDOFF > Bilinen sorunlar'da kalir. |
| Hata kodu esleme (S5) | Kullanici karari devretti (6 Kasim 2026), model karar verdi: A ve D -> Bilgi, B -> Yanlis biliyordum, C, E, F -> Dikkat-Sure. Neden: D (mantik/halka hatasi) neden-sonuc zincirinde eksik bilgiden kaynaklanir; dikkat veya sure sorunu degildir. Eski kayitlar silinmez, yalnizca gosterimde eslenir. |

## Kütüphane Modülü ve F.T. Time Geçici Kaldırma (6 Kasım 2026)
| Konu | Karar |
|---|---|
| F.T. Time Modülü | Geçici olarak projeden kaldırıldı/gizlendi (`ftTimeAcik = false`). Kodlar silinmedi; düzenleme yapıldıktan sonra yeniden açılacak. |
| Alt Menü Dönüşümü | 4. sekme olan F.T. time yerine **Kütüphane** sekmesi yerleştirildi (Bugün · Dersler · Takvim · Kütüphane). |
| Kütüphane Modülü | Sürüm 1 için kitap ekleme, içindekiler/bölüm yerleştirme, çalışma işaretleme ve ilerleme takibi. |
| İçindekiler Girişi | 1) Toplu Yapıştırma: alt alta yapıştırılan veya telefon kamerasından (Google Lens / Canlı Metin) kopyalanan içindekiler metnini otomatik bölümlere ayırma. 2) Tek tek bölüm ekleme. İsteğe bağlı sayfa aralığı desteği. |
| İlerleme Takibi | Kitap bazında (% ve bölüm sayısı) ve genel kütüphane bazında tamamlama oranı; sıradaki çalışılacak bölümün öne çıkarılması. |
| Veri Saklama | Kitap ve bölüm verileri yerel `PlanDeposu` JSON yapısına entegre edildi. |

## Kütüphane Bölüm Notları ve Fotoğraf Ekleme (6 Kasım 2026 - Kullanıcı Kararı)
| Konu | Karar |
|---|---|
| Bölüm Notları | Her kitabın her bölümüne birden fazla fotoğraflı veya metinli not kartı eklenebilir. İstendiğinde sadece fotoğraf, sadece metin veya her ikisi birlikte kullanılabilir. |
| Fotoğraf Kaynağı | Hem cihaz kamerası (anında çekim) hem de galeri (ekran görüntüleri) desteklenir (`image_picker`). |
| Fotoğraf Görüntüleme & Zoom | Eklenen fotoğrafa dokunulduğunda tam ekran açılır ve iki parmakla yakınlaştırma (pinch-to-zoom) yapılabilir (`InteractiveViewer`). |
| Veri & Optimizasyon | Fotoğraflar okunabilirlik korunarak optimize edilir ve yerel JSON içinde Base64 olarak saklanır; böylece harici dosya kaybı riski olmadan yedeklenebilir. |
| Test Soyutlaması | `ResimSecici` soyut arayüzü sayesinde testler `SahteResimSecici` ile çalışır; platform/kamera bağımlılığı testleri etkilemez. |
| Örnek Kitap Desteği | İlk kurulumda veya kütüphane boşken/menüden tek dokunuşla yüklenebilen zengin TUSDATA Patoloji Konu Kitabı (6 bölüm, 260 sayfa, 2 tamamlanmış bölüm ve örnek klinik not). **(Kaldırıldı, 25 Kasım 2026:** örnek kitap eklenmez ve mevcut kütüphanelerden de silinir.) |

## Web Mobil Uygulamaya Geçiş ve APK Derlemesinin Kaldırılması (6 Kasım 2026 - Kullanıcı Kararı)
| Konu | Karar |
|---|---|
| Platform Stratejisi | Android APK derlemesi ve dağıtımı (`build-apk.yml`) planlardan ve iş akışlarından kaldırıldı. Proje tamamen **Web Mobil Uygulama** (PWA: Progressive Web App) olarak devam eder. |
| Hedef Kitle & Cihazlar | Hem iPhone (iOS / Safari) hem de Android (Chrome / diğer) mobil tarayıcılardan doğrudan çalışır. "Ana Ekrana Ekle" seçeneğiyle tam ekran, adres çubuğu olmadan yerel uygulama gibi kullanılır. |
| Dağıtım & Canlı Adres | GitHub Pages: `https://sirfurkansahin.github.io/mytus/` |
| CI / CD İş Akışı | `.github/workflows/deploy-web.yml`: Kod analizi, tüm birim/widget/uçtan uca testler ve Flutter Web derlemesi tek akışta çalışır, her başarılı gönderimde otomatik olarak yayına alınır. **(Değişti, 25 Kasım 2026:** testler her dalda çalışır, yayına yalnız `main` alınır.) |
| Veri Saklama | Tarayıcı yerel belleği (`window.localStorage`) üzerinden tam veri kalıcılığı ve güvenlik sağlanır (`lib/core/veri_kaydi.dart`). |

## Hesap ve Bulut Esitleme (6 Kasim 2026 - Kullanici Karari)
Not: Bu bolum, yukaridaki "Surum 2: Google girisi" ifadesini su an icin gunceller. Google girisi ve Analytics daha sonra ayrica ele alinacak.

| Konu | Karar |
|---|---|
| Giris zorunlulugu | Esnek Giriş ve Misafir Modu (13 Kasım 2026 kullanıcı kararı): İlk açılışta zorunlu giriş barajı yerine 'Hesap Açmadan Devam Et (Misafir Modu)' seçeneği sunulur. Hekim dilediği zaman Ayarlar ekranındaki 'Bulut Hesabına Bağlan' kartından veya Çalışma Grubu ekranından tek dokunuşla hesabına giriş yapabilir; yerel veriler otomatik olarak yeni bulut hesabına aktarılır (göç). |
| Giris yontemi | E-posta + sifre (Firebase Authentication). Profilde ayrica takma ad. Kullanici adiyla giris YOK. |
| Sifre sifirlama | E-posta ile sifirlama baglantisi. |
| Google girisi | Ilk asamada YOK, ileride eklenebilir. |
| Fotograflar | Ilk asamada yalnizca cihazda kalir, buluta gitmez. Cikis yapildiginda fotograflar silinmez; cihazda o hesaba ozel alanda saklanir ve ayni hesapla tekrar girildiginde geri gelir. |
| Firebase yapilandirmasi | Depoya yazilmaz; GitHub Actions gizli degiskenlerinde (Secrets) tutulur, derlemede `--dart-define` ile eklenir. |
| Cikis yapinca | Cihazdaki calisma verisi silinir (bulutta durur), fotograflar hesaba ozel alanda korunur. Gonderilemeyen degisiklik varsa once uyari verilir. |
| Bulut verisi | Firestore: `kullanicilar/{uid}` altinda bolumlere ayrilmis belgeler. Herkes yalnizca kendi verisini okur/yazar (guvenlik kurallari). |
| Ilk giriste yerel veri | Cihazda veri var, bulut bos: buluta aktarilir. Ikisinde de varsa kullaniciya sorulur; secilmeyen taraf cihazda yedek olarak saklanir. |
| Cakisma kurali | Bolum bazinda en son degistiren kazanir. |
| Analytics | Bu ise dahil degil. |

## Çalışma Grubu ve Haftalık Puan Tablosu (8 Kasım 2026 - Kullanıcı Kararı)
| Konu | Karar |
|---|---|
| Grup Modeli | 2-10 kişilik arkadaş/çalışma grubu. 6 karakterlik davet koduyla (`davetKoduUret()`, kafa karıştırmayan harf/sayılar) katılma. |
| Puanlama Modeli | **Seçenek C (Konu ve Soru Modeli):** 1 Çözülen Soru = 1 Puan, 1 Tamamlanan Konu = 10 Puan. Süre sayılmaksızın hesaplanır. |
| Puanlama Periyodu | Haftalık periyot (Pazartesi 00:00 - Pazar 23:59). Her hafta başında sıralama ve hedef sıfırdan başlar. |
| Gizlilik Kuralı | Kişisel notlar, defterler ve detaylı çalışma içerikleri ASLA grupta paylaşılmaz; grupta yalnızca takma ad, haftalık puan, çözülen soru ve biten konu sayısı görünür. **(Değişti, 25 Kasım 2026:** son çalışılan ders adı da yalnız kullanıcı Ayarlar'dan açarsa görünür; varsayılan kapalı.) |
| Ortak Hedef Modu | Grubun ortak haftalık soru ve konu hedefine göre kümülatif ilerleme çubuğu ve yüzde hesabı (`GrupHedefDurumu`). |
| Güvenlik Kuralları | Cloud Firestore Security Rules (`firestore.rules`): `gruplar/{grupId}`, `gruplar/{grupId}/uyeler/{uid}`, `davetKodlari/{kod}` koleksiyonları sıkı tip denetimi ve yetkilendirmeyle korundu. |

## Kütüphane Modülü İyileştirmeleri (8 Kasım 2026 - Kullanıcı Kararı)
| Konu | Karar |
|---|---|
| Kitap İçi Arama & Filtre | `KitapDetayEkrani` içine anlık başlık ve sayfa araması eklendi. Canlı filtre çipleri: Tümü, Kalanlar, Bitenler ve Notlular (`notluBolumSayisi`). |
| Hızlı Not Alt Penceresi | Bölüm kartından tam ekrana gitmeye gerek kalmadan alttan açılan modal alt pencere (`DraggableScrollableSheet`) ile notları okuma, silme ve tek dokunuşla yeni not ekleme ergonomisi sağlandı. |
| Kütüphane Kitap Arama | `KutuphaneEkrani` ana sayfasında kitap adı, ders adı veya klasör adına göre anlık filtreleme ve temizleme çubuğu bağlandı. |
| Dokunmatik Alan Standardı | Bölüm listelerinde en az 44x44 dp dokunma alanı ve `MaterialTapTargetSize.padded` kuralı uygulandı. |
| Hazır Klasör Kartının Kaldırılması | Kütüphane ekranında dikeyde çok yer kaplayan "Hazır Klasörler — İstediğini Seç, Hesabına İndir" kartı ekrandan kaldırıldı (9 Kasım 2026). Hazır klasörlere erişim AppBar bulut indirme ikonu ve açılır menü üzerinden korundu. |

## Takvim Çoklu Ders Ekleme (9 Kasım 2026 - Kullanıcı Kararı)
| Konu | Karar |
|---|---|
| Çoklu Ders & Konu Ekleme | Hekimlerin tek seferde birden çok dersi veya konuyu takvime yerleştirebilmesi sağlandı. Takvim gün görünümüne `+ Çoklu Ders Ekle` butonu eklendi. |
| Seçim Modeli | `KonuSecEkrani` iki sekmeli yapıya kavuşturuldu: 1) "Konular" (tekil/çoklu konu seçimi ve anlık arama), 2) "Dersler (Toplu Ekle)" (Temel ve Klinik bilimler bazında tek dokunuşla tüm dersi veya birden çok dersi toplu seçme). |
| Geriye Dönük Uyumluluk | Tek bir konuya doğrudan dokunulduğunda anında tekil yerleştirme davranışı korunarak tüm testler ve hızlı kullanım akışı muhafaza edildi. |
| Günlük Sınır Bildirimi | Birden çok konu veya ders eklendiğinde önerilen günlük limit kontrol edilerek tek bir onay penceresinde kullanıcıya toplam sayı bildirilir. |

## Takvim, Kütüphane ve Organik Entegrasyon Geliştirmeleri (13 Kasım 2026 - Kullanıcı Kararı)
| Konu | Karar ve Neden |
|---|---|
| Telafi Planı (Catch-Up) | Nöbet veya yoğunluk sonrası geciken konular ve tekrarlar "yapıldı" sayılmadan, günlük sınırları (yeni konu ve tekrar) aşmayacak şekilde önümüzdeki günlere dengeli olarak yayılır (`telafi_plani.dart` ve `telafi_dialogu.dart`). |
| Tekrar ve Konu Erteleme | Takvimdeki ve Bugün ekranındaki tekrarlar tek dokunuşla yarına ertelenebilir veya ileri bir tarihe taşınabilir (`calisma.dart` ertelemeler). Ertelenen tekrarın sonraki tekrarları da gecikme kayması kuralıyla aynı gün kadar kayar. |
| Haftalık Odak Görünümü | Takvim sekmesine Ay / Hafta SegmentedButton görünüm seçicisi eklendi. Hafta modunda 7 gün başparmak hizasında ferah kartlar olarak yönetilebilir. |
| Fotoğraflı Not Etiketleri | Bölüm notlarına 4 kritik TUS etiketi seçimi eklendi: `Tablo`, `Spot`, `Hoca notu`, `Şema / Algoritma`. Bölüm notları ekranında bu etiketlerle filtreleme desteği sağlandı. |
| Kalan Sayfa & Bitiş Tahmini | Hibrit model uygulandı: Kullanıcı isterse kitaba özel günlük sayfa hedefi belirleyebilir; hedef yoksa son 14 günün tamamlanan bölümlerine göre hesaplanan otomatik günlük hız kullanılır. Kalan sayfa ve tahmini bitiş tarihi kitap kartında gösterilir. |
| Kütüphane ⟷ Takvim Köprüsü | Kitap bölümü üzerinden doğrudan "Takvime Planla" veya "Bugün Çalıştım & Tekrar Başlat" eylemleri bağlandı. Kullanıcı tercihi doğrultusunda dersteki mevcut konulardan biri seçilir veya yeni konu üretilir; "Çalıştım" dendiğinde R0-R4 tekrar zinciri bugünden başlatılır ve bölüm tamamlanır. Takvimden de konunun ilişkili olduğu kitap notlarına tek dokunuşla geçilebilir. |




## Denetim Sonrası Kararlar (25 Kasım 2026 - Kullanıcı Kararı)
Denetim raporundaki karar sorularına kullanıcının cevapları. Bu bölüm, aşağıda sayılan önceki kararların yerini alır.

| Konu | Karar |
|---|---|
| Sınav tarihi | 27 Mart 2027 ile 22 Ağustos 2027 (ÖSYM 2027 TUS 1. ve 2. dönem) arasında seçim yapılır. "22 Ağustos 2027 sabit" kararının yerini alır. |
| Bilişsel, uyku, kafein, nefes içerikleri | Bölümlerin tamamı kaldırılır (Bilişsel & Uyku ekranı, nefes/panik aracı, uyku-kafein kuralları ve bunları anlatan Rehber metinleri). İlk "tıbbi içerik yok" kararına dönülür. |
| %70 Kurtarma Modu | Kaldırılır. Yoğun günler için "Zor gün / nöbetteyim" düğmesi kalır. |
| Canlı yayın | Siteyi yalnız `main` yayınlar. Önce A1–A3 ayrı dallarda düzeltilir, sonra zincir kullanıcının açık onayıyla `main`'e alınır. `github-pages` ortamı yalnız `main`'e kısıtlanır. |
| Tekrar tablosu (R1–R4) | Koddaki (3 Kasım 2026) tablo kalır. Kullanıcı "sen öner" dedi; Claude'un önerisine itiraz etmedi. Tablo (sınava kalan gün: tekrar günleri): 7: 1, 3, 6 · 14: 1, 4, 7, 12 · 30: 1, 7, 15, 25 · 60: 1, 7, 21, 45 · 120: 1, 7, 30, 60 · 180: 1, 7, 30, 75 · 300: 1, 7, 30, 90. Kanıtlanmış kesin değerler değildir (16 Ekim'deki ilk tablo da ara değerlemeydi). |
| "Tekrarları affet & dağıt" | Geciken tekrarlar "yapıldı" sayılmaz; önümüzdeki günlere dağıtılır. |
| Son çalışılan ders paylaşımı | İsteğe bağlı: Ayarlar'dan açılır, varsayılan KAPALI. |
| Puan | Her yerde Seçenek C (1 soru = 1, 1 konu = 10 puan). "1 dakika = 1 puan" ifadesi kaldırılır. |
| Örnek kitap (TUSDATA Patoloji) | Özellik kaldırılır ve mevcut kütüphanelerden de silinir (kullanıcı geri alınamayacağını bilerek seçti). |
| Dal temizliği | İçeriği `main`'de olan 14 dal ve `claude/s2-giris-yedek` silinir; kanıt dalları düzeltmeler bitince silinir. |
| Diğer bulgular | A4, A5, A6, A8, C4, B1, B2, B5, A9, A11 düzeltilir; B4 (Bugün ekranı simgeleri) için önce taslak gösterilir. |
| Kayıt sürümü | Kayıt biçimi sürüm 2: tanınmayan alanlar korunur (eski/yeni sürüm geçişinde veri silinmesin diye). |
| Bulut eşitleme | Gönderilemeyen bölümler cihazda saklanır; bulut okunamazsa "boş" sayılmaz; cihazda ve hesapta farklı veri varsa sorulur, seçilmeyen taraf yedeklenir ve Ayarlar > hesap kartından geri getirilebilir. Aktif çalışma grubu hesapla birlikte eşitlenir. |

## Tekrar Planı İsteğe Bağlı (1 Aralık 2026 - Kullanıcı Kararı)
| Konu | Karar |
|---|---|
| Tekrar planı | İsteğe bağlı. İki anahtar birlikte: Ayarlar > Plan > "Tekrar planı" (tümü) ve her konunun ekranında "Bu konu için tekrar planı". İkisi de başta açık; mevcut kullanıcılarda da açık kalır. |
| Kapatınca | O konunun (ya da tüm konuların) R0–R4 tekrarları hiçbir yerde oluşmaz ve görünmez (Bugün, Takvim, konu ekranı, telafi planı); günlük tekrar sınırına sayılmaz. |
| Eski kayıtlar | Yapılmış tekrar kayıtları silinmez, gizlenir; yeniden açınca plan kaldığı yerden döner (o arada günü geçen tekrarlar "geciken" görünür). İlerleme'deki geçmiş tekrar sayıları yapılmış tekrarları saymaya devam eder. |

## Odak Modülü (1 Ocak 2027 - Kullanıcı Kararı)
Kullanıcının Claude'da kullandığı "Odak" sayfası MY TUS'a modül olarak eklendi (gizli F.T. time yerine). Kararlar tek tek soruldu:

| Konu | Karar |
|---|---|
| Sayaç | Serbest sayaç: Başlat'a basınca sayar, Durdur'a basınca süre konuya yazılır. Mola döngüsü yok. Eski F.T. time kodu silinmedi, gizli kalır (`ftTimeAcik = false`). |
| Yer | Alt menüde 5. sekme "Odak" (Bugün · Dersler · Takvim · Kütüphane · Odak); diğer sekmeler yerinde kalır. |
| Video bitince | Konu kendiliğinden "Çalıştım" olur (bugüne yazılır, 10 puan, tekrar başlar). Odak ekranında "Bitti" ve "Sıradaki derse geç" konuyu bitirir; "Durdur" yalnız süreyi yazar. |
| Canlı çizimleri | `flutter_svg` paketiyle, Odak'taki 40 canlının çizimleri aynen (5 yaşam alanı, 4 büyüme aşaması: 5 / 15 / 25 dk). Her dersin bir canlısı var; ilk açılışta rastgele ve farklı atanır, elle değiştirilebilir. Kuyruk sallama hareketi yok; canlı bütün olarak yüzer ve süzülür. |
| İstatistik | Odak sekmesinde (bugün/hafta süresi, haftalık akvaryum, Test görünümü, derslere ve konulara göre süre). İlerleme ekranındaki gizli odak kutuları da açıldı (`odakIstatistigiAcik`). "Biten döngü" kutusu gizli kalır. |
| Tekrar aralıkları | MY TUS'un mevcut tablosu kalır (kullanıcı Odak için seçtiği sabit 1/7/30/60 aralığından vazgeçti). |
| Önceden biten videolar | "Önceden bitirdiklerini işaretle": son bitirilen video seçilir, ders sırasıyla öncekilerin hepsi bitti sayılır (`Konu.oncedenBitti`). Puan gelmez, tekrar açılmaz, takvime yazılmaz. **(Değişti, 1 Ocak 2027:** kullanıcı aktarımı yaptıktan sonra ekranın kaldırılmasını istedi. Düğme ve ekran kaldırıldı; yapılmış işaretler (`Konu.oncedenBitti`) kayıtta kalır ve konular bitti sayılmaya devam eder.) |
| Renk | Uygulamanın tamamı Odak'ın mavi-turuncu renklerinde (ana renk `#1F63D8`, vurgu `#FF8A1C`). Önceki "ana renk mor" kararının yerini alır. |
| Puan | Değişmedi: odak süresi puana çevrilmez (Seçenek C). |

## İlerleme Paylaşımı (1 Ocak 2027 - Kullanıcı Kararı)
- Kullanıcı "Paylaşım kodu" yolunu seçti: video ilerlemesi Claude'un "Kontrol et" ile okuyabileceği gizli bir kayda yazılır.
- Ayarlar > Hesap ve Bulut > "İlerlememi gizli adresle paylaş" (varsayılan kapalı, yalnız oturum açıkken görünür). Açınca 32 karakterlik rastgele kod üretilir, `ayarlar` bölümüyle tüm cihazlara eşitlenir; ekranda okuma adresi ve "Adresi kopyala" çıkar.
- Kayıt: Firestore `ilerlemePaylasim/{kod}` (`uid`, `veri`, `guncellemeZamani`). `veri` yalnız ders/video adları, bitti bilgisi, ilk "Çalıştım" günü ve sıradaki video; notlar ve diğer veriler girmez. Depo değişince 3 sn gecikmeyle yazılır, değişmediyse yazılmaz.
- Okuma giriş gerektirmez, yalnız kodu bilen tek belgeyi okur; listeleme yasak. Kapatınca kayıt silinir.
- Kod: `lib/features/paylasim/`. Kural: `firestore.rules`. Kurallar GitHub Actions ile yayınlanmaz; Firebase konsolundan elle yayınlanmalı.

## SpeeTUS Kitap Eşleştirmesi (1 Ocak 2027 - Kullanıcı Kararı)
- SpeeTUS video konuları, SpeeTUS 5. baskı ders kitaplarının bölümleriyle eşleşir; bir video "Çalıştım" olunca bağlı kitap bölümü işaretlenir. Eşleşme `lib/features/kutuphane/speetus_eslesme_verisi.dart` içinde (anahtar "Branş · Başlık"); 266 videonun 255'i bölümle aynı adı taşıyor, 8'i farklı adla açıkça eşleşiyor.
- Birden çok videosu olan bölüm, ona bağlı tüm videolar bitince işaretlenir.
- Kitapta ayrı bölümü olmayan 3 video en yakın bölüme bağlı: Anatomi Duyu Organları Kulak ve Göz → Sinir Sistemi Anatomisi; Sıvı Elektrolit Dengesi ve Asit Baz Bozuklukları → Dahiliye Nefroloji.
- Kitap kütüphanede yoksa bir şey olmaz; SpeeTUS klasörü eklendiği an videoları bitmiş bölümler işaretlenir. Kitaplar kendiliğinden eklenmez.
- Odak'tan "önceden bitti" diye aktarılan videolar da sayılır (puan ve tekrar yine yok). Açılışta da tarama yapılır: videoları bitmiş ama işaretsiz bölümler işaretlenir (eski kayıtlar için); işaretlenecek bölüm yoksa veri değişmez.
- İşaret kendiliğinden kaldırılmaz: "Çalıştım" geri alınsa da bölüm işaretli kalır. Tüm videoları bitmiş bir bölümün işareti elle kaldırılırsa bir sonraki açılışta geri gelir.

## Tek Seferlik Ocak Planı (2 Ocak 2027 - Kullanıcı Kararı)
| Konu | Karar |
|---|---|
| Kapsam | Kullanıcının SpeeTUS Ocak 2027 video planı (207 video, 1–31 Ocak) yalnız onun hesabına, tek seferlik yüklenir ("Sadece bana yüklensin tek seferlik olsun"). Uygulamada düğme yok. |
| Yol | Gizli bağlantı: `https://sirfurkansahin.github.io/mytus/?plan=ocak2027`. Açılınca onay penceresi; "Yükle" videoları planlanan günlere yerleştirir. |
| Kurallar (Claude varsayılanı) | Günü geçen video yükleme gününe gelir (planın kuralı: yapılamayan ertesi güne kayar). Bitmiş veya takvimde bekleyen yerleştirmesi olan video atlanır. Günlük yeni konu sınırı sorulmaz. |
| Kaldırma | **(Değişti, 2 Ocak 2027:** kullanıcı planı yükledikten sonra kodun kaldırılmasını istedi; bağlantı artık çalışmaz, yerleşen videolar takvimde kalır.) |

## iPhone Uyumu (2 Ocak 2027 - Kullanıcı Bildirimi: "Butonlara tıklanmıyor yada donuyor")
Nedenler GitHub Actions'taki gerçek iOS 18.6, 26.5 ve 27.2 simülatörlerinde ölçüldü; gerçek iPhone'da denenmedi.

| Konu | Neden ve karar |
|---|---|
| Kayan dokunma | Ana ekran simgesinden açılınca dokunuşlar göründüğü yerin 59–62 nokta altına düşüyordu (Ayarlar'a basınca Grup açılıyordu); klavye açılıp kapanınca düzeliyordu. Flutter 3.47 açılışta sayfanın `viewport-fit=cover` ayarını siliyor, Safari sayfayı kaymış bırakıyordu. Safari sekmesinde sorun yoktu. |
| Flutter sürümü | 3.47.7 → **3.50.4**: bu ayarı koruyor, saat ve alt çizgi payını uygulamaya bildiriyor. 3.50 her dosyada "material ayrı pakete taşınacak" uyarısı verdiği için `deprecated_member_use` analizde kapatıldı. |
| `web/index.html` | `viewport-fit=cover` yalnız iPhone/iPad'de eklenir (Android değişmez). Durum çubuğu `default`; `black-translucent` KULLANMA. Kaymış kalan sayfa yerine alınır. Yükleme yazısı ilk çizime kadar kalır, 20 sn sonra "Yeniden dene" çıkar. |
| Kopan çizim bağlantısı | iOS, uygulama arkadayken çizim sürecini kapatabiliyor; Flutter erken davranıp çok yavaş yedek çizime düşüyor ve öyle kalıyordu. Kopma haberi Flutter'a uygulama öndeyken ve bağlantı kurulabildiğinde verilir. Tam açılırken koparsa sayfa kendini yeniler (en çok 2 kez). |
| Firebase gelmeden açılış (kullanıcı kararı) | Firebase'in `gstatic.com` adresindeki 3 dosyasından biri ya da kimlik adımının `apis.google.com` dosyası gelmezse `Firebase.initializeApp` ne bitiyor ne hata veriyordu; uygulama hiç açılmıyordu. Artık en çok 5 sn beklenir (`firebaseBeklemeSuresi`), gelmezse yerel veriyle açılır ve Firebase arkada bağlanır (`gecBaglanti`). O arada değişen bölümler cihazda "bekleyen" işaretlenir (`mytus_senkron_durumu`); bağlanınca buluttaki eski hâl üzerlerine yazılmaz. |
| Geç bağlanma (Claude varsayılanı) | Açık ekran değişmez. Çalışma verisi olan kullanıcı oturumu yoksa giriş ekranına atılmaz, giriş sonraki açılışta sorulur; verisi olmayan telefonda giriş ekranı hemen gelir. Grup ekranı bağlantı gelene kadar kısa bir açıklama gösterir. Dosya o açılışta hiç gelmezse bağlantı sonraki açılışta kurulur. |
| Sayfa zemini | iPhone'da sayfanın zemini ve üst çubuk uygulamanın zemin rengine boyanır (`lib/core/sayfa_zemini_web.dart`). |
| Canlandırma | Odak'taki canlılar görünmeyen sekmede durur (`TickerMode`), saniyede 30 kareyle ve tam piksele yuvarlanarak yüzer. Önceden Odak > İstatistik bir kez açılınca her sekmede arkada çizilmeye devam ediyordu. |
| Eski simgeler | Ana ekrandaki simgeyi yeniden eklemek gerekmez. Yeniden eklenmezse alt menünün altında boş bir şerit kalır. |
| Deneme düzeneği | `claude/ios-deneme-duzenegi` dalında; `main`'e alınmadı. `claude/ios-` ile başlayan dala gönderilince simülatörlerde çalışır. |
