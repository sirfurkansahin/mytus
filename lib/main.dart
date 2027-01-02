import 'package:app/app/ana_iskelet.dart';
import 'package:app/app/kayit_hatasi_seridi.dart';
import 'package:app/core/firebase_ayarlari.dart';
import 'package:app/core/renkler.dart';
import 'package:app/core/sayfa_zemini_stub.dart'
    if (dart.library.html) 'package:app/core/sayfa_zemini_web.dart';
import 'package:app/core/veri_kaydi.dart';
import 'package:app/features/auth/giris_ekrani.dart';
import 'package:app/features/auth/kimlik_servisi.dart';
import 'package:app/features/dersler/plan_deposu.dart';
import 'package:app/features/ft_time/ft_native.dart';
import 'package:app/features/karsilama/karsilama_ekrani.dart';
import 'package:app/features/paylasim/ilerleme_paylasimi.dart';
import 'package:app/features/senkronizasyon/bulut_kaynagi.dart';
import 'package:app/features/senkronizasyon/bulut_senkron_servisi.dart';
import 'package:app/features/senkronizasyon/cakisma_dialogu.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

/// Açılışta Firebase'in gelmesi en çok bu kadar beklenir (2 Ocak 2027 kullanıcı
/// kararı). Gelmezse uygulama yerel veriyle açılır, bağlantı arkada sürer.
const Duration firebaseBeklemeSuresi = Duration(seconds: 5);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  BulutSenkronServisi? senkronServisi;
  Future<BulutServisleri?>? baglanti;
  BulutServisleri? servisler;
  if (FirebaseAyarlari.yapilandirildiMi) {
    // Firebase gelmese de kurulur: o arada yapılan değişiklikleri işaretler.
    senkronServisi = BulutSenkronServisi(
      yerelKayit: const DosyaKaydi(),
      bulutKaynagi: FirestoreBulutKaynagi(),
    );
    baglanti = _firebaseyeBaglan();
    servisler = await baglanti.timeout(
      firebaseBeklemeSuresi,
      onTimeout: () => null,
    );
  }
  runApp(
    MyTusApp(
      kimlikServisi: servisler?.kimlik,
      senkronServisi: senkronServisi,
      ilerlemeHedefi: servisler?.ilerlemeHedefi,
      gecBaglanti: servisler == null ? baglanti : null,
    ),
  );
}

/// Firebase'i başlatır ve açık oturumu okur; başlatılamazsa null döner.
/// Firebase'in gstatic.com'daki dosyalarından biri gelmezse `initializeApp` ne
/// biter ne hata verir; bu yüzden hiçbir ekran bu işi süresiz beklememelidir.
Future<BulutServisleri?> _firebaseyeBaglan() async {
  try {
    await Firebase.initializeApp(options: FirebaseAyarlari.webSecenekleri);
    final kimlik = FirebaseKimlikServisi();
    final ilerlemeHedefi = FirestoreIlerlemeHedefi();
    await kimlik.hazirOlunca;
    return BulutServisleri(kimlik: kimlik, ilerlemeHedefi: ilerlemeHedefi);
  } catch (_) {
    return null;
  }
}

/// Yalnız Firebase bağlanınca kurulabilen servisler.
class BulutServisleri {
  const BulutServisleri({required this.kimlik, required this.ilerlemeHedefi});

  /// Açık oturumu okumuş ([KimlikServisi.hazirMi]) olmalı.
  final KimlikServisi kimlik;
  final IlerlemeHedefi ilerlemeHedefi;
}

// Ana renk mavi, vurgu turuncu (1 Ocak 2027 kullanıcı kararı). Temalar bir kez
// kurulur: renk hesabı ağırdır ve eskiden her dokunuşta baştan yapılıyordu.
final ThemeData _acikTema = ThemeData(
  useMaterial3: true,
  colorScheme: ColorScheme.fromSeed(
    seedColor: anaRenk,
    surface: acikZemin,
  ).copyWith(
    primary: anaRenk,
    onPrimary: Colors.white,
    secondary: turuncuVurgu,
    onSecondary: Colors.white,
    tertiary: turuncuDerin,
    onTertiary: Colors.white,
  ),
  scaffoldBackgroundColor: acikZemin,
  cardTheme: CardThemeData(
    elevation: 0,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: BorderSide(color: Colors.black.withValues(alpha: 0.05)),
    ),
    color: Colors.white,
  ),
  navigationBarTheme: NavigationBarThemeData(
    height: 64,
    elevation: 0,
    indicatorColor: anaRenk.withValues(alpha: 0.12),
    labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
  ),
  materialTapTargetSize: MaterialTapTargetSize.padded,
);

final ThemeData _koyuTema = ThemeData(
  useMaterial3: true,
  colorScheme: ColorScheme.fromSeed(
    seedColor: anaRenk,
    brightness: Brightness.dark,
    surface: koyuZemin,
  ).copyWith(
    primary: anaRenkKoyuTema,
    onPrimary: Colors.white,
    secondary: turuncuVurgu,
    onSecondary: Colors.white,
    tertiary: turuncuVurgu,
    onTertiary: Colors.white,
  ),
  scaffoldBackgroundColor: koyuZemin,
  cardTheme: CardThemeData(
    elevation: 0,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
    ),
    color: koyuKartYuzeyi,
  ),
  navigationBarTheme: NavigationBarThemeData(
    height: 64,
    elevation: 0,
    backgroundColor: koyuZemin,
    indicatorColor: anaRenk.withValues(alpha: 0.3),
    labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
  ),
  materialTapTargetSize: MaterialTapTargetSize.padded,
);

class MyTusApp extends StatefulWidget {
  /// [deposu], [ftNative], [kimlikServisi], [senkronServisi],
  /// [ilerlemeHedefi] ve [gecBaglanti] testlerde dışarıdan verilebilir.
  const MyTusApp({
    super.key,
    this.deposu,
    this.ftNative = const FtNative(),
    this.kimlikServisi,
    this.senkronServisi,
    this.ilerlemeHedefi,
    this.gecBaglanti,
  });

  final PlanDeposu? deposu;
  final FtNative ftNative;
  final KimlikServisi? kimlikServisi;
  final BulutSenkronServisi? senkronServisi;

  /// İlerleme paylaşım kaydının yazılacağı yer (Ayarlar'da açılırsa).
  final IlerlemeHedefi? ilerlemeHedefi;

  /// Firebase zamanında gelmediyse süren bağlantı. Gelince, açık ekran
  /// değişmeden hesaba bağlanılır.
  final Future<BulutServisleri?>? gecBaglanti;

  @override
  State<MyTusApp> createState() => _MyTusAppState();
}

class _MyTusAppState extends State<MyTusApp> {
  late final PlanDeposu _deposu;
  KimlikServisi? _kimlik;
  IlerlemePaylasimi? _ilerlemePaylasimi;
  String? _sonOturumUid;
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();

  @override
  void initState() {
    super.initState();
    final senkron = widget.senkronServisi;
    _deposu = widget.deposu ??
        PlanDeposu(kayit: senkron ?? const DosyaKaydi());
    senkron?.depoBagla(_deposu);
    if (_deposu.durum == YuklemeDurumu.yukleniyor) {
      _deposu.yukle();
    }
    senkron?.addListener(_senkronDegisti);
    _hesabaBagla(widget.kimlikServisi, widget.ilerlemeHedefi);
    final gecBaglanti = widget.gecBaglanti;
    if (gecBaglanti != null) _gelinceBagla(gecBaglanti);
  }

  void _hesabaBagla(KimlikServisi? kimlik, IlerlemeHedefi? hedef) {
    _kimlik = kimlik;
    if (hedef != null && kimlik != null) {
      _ilerlemePaylasimi = IlerlemePaylasimi(
        depo: _deposu,
        hedef: hedef,
        aktifUid: () => kimlik.aktifKullanici?.uid,
      )..baslat();
    }
    kimlik?.addListener(_oturumDegisti);
    _oturumDegisti();
  }

  Future<void> _gelinceBagla(Future<BulutServisleri?> baglanti) async {
    final servisler = await baglanti;
    if (servisler == null || !mounted) return;
    // Henüz yazılmamış son değişiklik de "bekleyen" sayılsın.
    await _deposu.hemenKaydet();
    if (!mounted) return;
    setState(() => _hesabaBagla(servisler.kimlik, servisler.ilerlemeHedefi));
  }

  bool _cakismaSoruluyor = false;

  /// Girişte cihaz ile hesap arasında çakışma çıkarsa kullanıcıya sorar.
  void _senkronDegisti() {
    final senkron = widget.senkronServisi;
    final cakisma = senkron?.bekleyenCakisma;
    if (senkron == null || cakisma == null || _cakismaSoruluyor) return;
    _cakismaSoruluyor = true;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final baglam = _navigatorKey.currentContext;
      if (!mounted || baglam == null) {
        _cakismaSoruluyor = false;
        return;
      }
      final cihazdaki = await cakismaDialoguGoster(baglam, cakisma);
      await senkron.cakismayiCoz(cihazdakiKalsin: cihazdaki);
      _cakismaSoruluyor = false;
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  void _oturumDegisti() {
    final kimlik = _kimlik;
    final senkron = widget.senkronServisi;
    if (kimlik == null || senkron == null || !kimlik.hazirMi) return;
    final aktif = kimlik.aktifKullanici;
    if (aktif != null && aktif.uid != _sonOturumUid) {
      _sonOturumUid = aktif.uid;
      _deposu.misafirModunuAyarla(false);
      senkron.oturumAcildi(aktif);
      _ilerlemePaylasimi?.tetikle();
    } else if (aktif == null && _sonOturumUid != null) {
      _sonOturumUid = null;
    }
  }

  @override
  void dispose() {
    _kimlik?.removeListener(_oturumDegisti);
    widget.senkronServisi?.removeListener(_senkronDegisti);
    _ilerlemePaylasimi?.durdur();
    if (widget.deposu == null) {
      _deposu.dispose();
    }
    super.dispose();
  }

  ThemeMode _temaModu(TemaSecimi secim) {
    switch (secim) {
      case TemaSecimi.sistem:
        return ThemeMode.system;
      case TemaSecimi.acik:
        return ThemeMode.light;
      case TemaSecimi.koyu:
        return ThemeMode.dark;
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _deposu,
      builder: (context, _) {
        return MaterialApp(
          navigatorKey: _navigatorKey,
          title: 'MY TUS',
          debugShowCheckedModeBanner: false,
          // Tema kullanıcı tercihini veya telefonun ayarını izler.
          theme: _acikTema,
          darkTheme: _koyuTema,
          themeMode: _temaModu(_deposu.temaSecimi),
          locale: const Locale('tr', 'TR'),
          supportedLocales: const [Locale('tr', 'TR')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          builder: (context, child) {
            // iPhone'da saatin ve alt çizginin arkasında sayfanın zemini görünür;
            // uygulamayla aynı renkte olmazsa orada koyu bir şerit kalıyor.
            if (defaultTargetPlatform == TargetPlatform.iOS) {
              sayfaZemininiBoya(
                Theme.of(context).scaffoldBackgroundColor.toARGB32(),
              );
            }
            Widget icerik = DepoKapsami(
              deposu: _deposu,
              child: child ?? const SizedBox.shrink(),
            );
            final senkron = widget.senkronServisi;
            if (senkron != null) {
              icerik = SenkronKapsami(servis: senkron, child: icerik);
            }
            // Firebase sonradan bağlanabilir: kapsam baştan kurulur ki o an
            // açık ekranlar baştan kurulmasın.
            icerik = KimlikKapsami(servis: _kimlik, child: icerik);
            // Cihaza kaydedilemediyse (ör. tarayıcı deposu dolu) tüm ekranların
            // üstünde uyarı şeridi gösterilir; hata sessiz kalmaz.
            if (_deposu.kayitHatasi) {
              icerik = Column(
                children: [
                  KayitHatasiSeridi(
                    yenidenDene: () {
                      _deposu.kaydetmeyiYenidenDene();
                    },
                  ),
                  Expanded(
                    child: MediaQuery.removePadding(
                      context: context,
                      removeTop: true,
                      child: icerik,
                    ),
                  ),
                ],
              );
            }
            return icerik;
          },
          home: _AcilisKapisi(ftNative: widget.ftNative),
        );
      },
    );
  }
}

/// Verinin ve oturumun durumuna göre doğru ekranı açar:
/// yükleniyor, giriş ekranı (oturum yoksa), hata, karşılama veya ana ekran.
class _AcilisKapisi extends StatefulWidget {
  const _AcilisKapisi({required this.ftNative});

  final FtNative ftNative;

  @override
  State<_AcilisKapisi> createState() => _AcilisKapisiState();
}

class _AcilisKapisiState extends State<_AcilisKapisi> {
  /// Uygulama Firebase beklenmeden açıldı ve bu açılışta hiç oturum görülmedi.
  /// Çalışma verisi olan kullanıcı, Firebase sonradan gelince işinin ortasında
  /// giriş ekranına atılmaz; giriş bir sonraki açılışta sorulur. Veri yoksa (ör.
  /// yeni telefon) giriş ekranı hemen gelir: hesabı olan, verisini oradan alır.
  bool _baglanmadanAcildi = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final kimlik = KimlikKapsami.belki(context);
    if (kimlik == null) {
      _baglanmadanAcildi = true;
    } else if (kimlik.aktifKullanici != null) {
      _baglanmadanAcildi = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final depo = DepoKapsami.of(context);
    switch (depo.durum) {
      case YuklemeDurumu.yukleniyor:
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      case YuklemeDurumu.hata:
        return Scaffold(
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    depo.hataMesaji ?? 'Veriler okunamadı.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Verilerine dokunmadım. Tekrar deneyebilirsin.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: depo.yukle,
                    child: const Text('Tekrar dene'),
                  ),
                ],
              ),
            ),
          ),
        );
      case YuklemeDurumu.hazir:
        break;
    }

    final kimlik = KimlikKapsami.belki(context);
    if (kimlik != null && !(_baglanmadanAcildi && depo.karsilamaTamam)) {
      if (!kimlik.hazirMi) {
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      }
      if (kimlik.aktifKullanici == null && !depo.misafirModu) {
        return const GirisEkrani();
      }
    }

    return depo.karsilamaTamam
        ? AnaIskelet(ftNative: widget.ftNative)
        : const KarsilamaEkrani();
  }
}
