import 'dart:async';

import 'package:app/app/ana_iskelet.dart';
import 'package:app/app/kayit_hatasi_seridi.dart';
import 'package:app/core/firebase_ayarlari.dart';
import 'package:app/core/renkler.dart';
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
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  KimlikServisi? kimlikServisi;
  BulutSenkronServisi? senkronServisi;
  IlerlemeHedefi? ilerlemeHedefi;
  if (FirebaseAyarlari.yapilandirildiMi) {
    try {
      await Firebase.initializeApp(options: FirebaseAyarlari.webSecenekleri);
      kimlikServisi = FirebaseKimlikServisi();
      senkronServisi = BulutSenkronServisi(
        yerelKayit: const DosyaKaydi(),
        bulutKaynagi: FirestoreBulutKaynagi(),
      );
      ilerlemeHedefi = FirestoreIlerlemeHedefi();
    } catch (_) {
      kimlikServisi = null;
      senkronServisi = null;
      ilerlemeHedefi = null;
    }
  }
  runApp(
    MyTusApp(
      kimlikServisi: kimlikServisi,
      senkronServisi: senkronServisi,
      ilerlemeHedefi: ilerlemeHedefi,
    ),
  );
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
  /// [deposu], [ftNative], [kimlikServisi], [senkronServisi] ve
  /// [ilerlemeHedefi] testlerde dışarıdan verilebilir.
  const MyTusApp({
    super.key,
    this.deposu,
    this.ftNative = const FtNative(),
    this.kimlikServisi,
    this.senkronServisi,
    this.ilerlemeHedefi,
  });

  final PlanDeposu? deposu;
  final FtNative ftNative;
  final KimlikServisi? kimlikServisi;
  final BulutSenkronServisi? senkronServisi;

  /// İlerleme paylaşım kaydının yazılacağı yer (Ayarlar'da açılırsa).
  final IlerlemeHedefi? ilerlemeHedefi;

  @override
  State<MyTusApp> createState() => _MyTusAppState();
}

class _MyTusAppState extends State<MyTusApp> with WidgetsBindingObserver {
  late final PlanDeposu _deposu;
  IlerlemePaylasimi? _ilerlemePaylasimi;
  String? _sonOturumUid;
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final senkron = widget.senkronServisi;
    _deposu = widget.deposu ??
        PlanDeposu(kayit: senkron ?? const DosyaKaydi());
    senkron?.depoBagla(_deposu);
    if (_deposu.durum == YuklemeDurumu.yukleniyor) {
      _deposu.yukle();
    }
    final hedef = widget.ilerlemeHedefi;
    final kimlik = widget.kimlikServisi;
    if (hedef != null && kimlik != null) {
      _ilerlemePaylasimi = IlerlemePaylasimi(
        depo: _deposu,
        hedef: hedef,
        aktifUid: () => kimlik.aktifKullanici?.uid,
      )..baslat();
    }
    widget.kimlikServisi?.addListener(_oturumDegisti);
    widget.senkronServisi?.addListener(_senkronDegisti);
    _oturumDegisti();
  }

  final List<Timer> _uyanmaKareleri = [];

  /// Öne gelince ekran birkaç kez yeniden çizilir. iPhone, uygulama arka
  /// plandayken ekran kartı bağlantısını kesebiliyor; Flutter bağlantıyı
  /// yeniliyor ama yeni çizim istemiyor ve ekran boş ya da donuk kalıyor.
  @override
  void didChangeAppLifecycleState(AppLifecycleState durum) {
    _uyanmaKareleriniBirak();
    if (durum != AppLifecycleState.resumed) return;
    for (final ms in const [100, 500, 1500]) {
      _uyanmaKareleri.add(
        Timer(
          Duration(milliseconds: ms),
          WidgetsBinding.instance.scheduleForcedFrame,
        ),
      );
    }
  }

  void _uyanmaKareleriniBirak() {
    for (final t in _uyanmaKareleri) {
      t.cancel();
    }
    _uyanmaKareleri.clear();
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
    final kimlik = widget.kimlikServisi;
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
    WidgetsBinding.instance.removeObserver(this);
    _uyanmaKareleriniBirak();
    widget.kimlikServisi?.removeListener(_oturumDegisti);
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
            Widget icerik = DepoKapsami(
              deposu: _deposu,
              child: child ?? const SizedBox.shrink(),
            );
            final senkron = widget.senkronServisi;
            if (senkron != null) {
              icerik = SenkronKapsami(servis: senkron, child: icerik);
            }
            final kimlik = widget.kimlikServisi;
            if (kimlik != null) {
              icerik = KimlikKapsami(servis: kimlik, child: icerik);
            }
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
class _AcilisKapisi extends StatelessWidget {
  const _AcilisKapisi({required this.ftNative});

  final FtNative ftNative;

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
    if (kimlik != null) {
      if (!kimlik.hazirMi) {
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      }
      if (kimlik.aktifKullanici == null && !depo.misafirModu) {
        return const GirisEkrani();
      }
    }

    return depo.karsilamaTamam
        ? AnaIskelet(ftNative: ftNative)
        : const KarsilamaEkrani();
  }
}
