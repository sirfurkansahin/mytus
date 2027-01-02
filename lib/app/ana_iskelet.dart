import 'package:app/core/gizli_ozellikler.dart';
import 'package:app/features/auth/kimlik_servisi.dart';
import 'package:app/features/bugun/bugun_ekrani.dart';
import 'package:app/features/dersler/dersler_ekrani.dart';
import 'package:app/features/dersler/plan_deposu.dart';
import 'package:app/features/ft_time/ft_ekrani.dart';
import 'package:app/features/ft_time/ft_kontrol.dart';
import 'package:app/features/ft_time/ft_native.dart';
import 'package:app/features/kutuphane/kutuphane_ekrani.dart';
import 'package:app/features/odak/odak_ekrani.dart';
import 'package:app/features/senkronizasyon/bulut_senkron_servisi.dart';
import 'package:app/features/takvim/ocak_plani.dart';
import 'package:app/features/takvim/ocak_plani_dialogu.dart';
import 'package:app/features/takvim/takvim_ekrani.dart';
import 'package:flutter/material.dart';

/// Alt menülü ana çerçeve: Bugün · Dersler · Takvim · (Kütüphane / F.T. time) · Odak.
/// 5. sekme Odak: 1 Ocak 2027 kullanıcı kararı (diğer sekmeler yerinde kalır).
class AnaIskelet extends StatefulWidget {
  const AnaIskelet({super.key, this.ftNative = const FtNative(), this.adres});

  final FtNative ftNative;

  /// Açılış adresi (testte verilir; yoksa tarayıcının adresi). Ocak planı
  /// bağlantısını tanımak için.
  final Uri? adres;

  @override
  State<AnaIskelet> createState() => _AnaIskeletState();
}

class _AnaIskeletState extends State<AnaIskelet> with WidgetsBindingObserver {
  int _sekme = 0;
  FtKontrol? _kontrol;

  FtKontrol get _ftKontrol =>
      _kontrol ??= FtKontrol(DepoKapsami.oku(context), widget.ftNative);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (ftTimeAcik) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _ftKontrol.tazele();
      });
    }
  }

  bool _ocakPlaniSoruldu = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _ocakPlaniniDene();
  }

  /// Gizli Ocak planı bağlantısıyla açıldıysa, bulut eşitlemesi bitince bir
  /// kez sorar (2 Ocak 2027 kullanıcı kararı: yalnız kendisine, tek seferlik).
  void _ocakPlaniniDene() {
    if (_ocakPlaniSoruldu) return;
    if (!ocakPlaniBaglantisiMi(widget.adres ?? Uri.base)) return;
    final senkron = SenkronKapsami.belki(context);
    final oturum = KimlikKapsami.belki(context)?.aktifKullanici != null;
    if (oturum &&
        senkron != null &&
        (!senkron.ilkEsitlemeTamam || senkron.bekleyenCakisma != null)) {
      return; // Eşitleme bitince SenkronKapsami değişir, yeniden denenir.
    }
    _ocakPlaniSoruldu = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ocakPlaniniSor(context, DateTime.now());
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState durum) {
    if (ftTimeAcik && durum == AppLifecycleState.resumed) _ftKontrol.tazele();
  }

  final Set<int> _acilanlar = {0};

  static const int _sekmeSayisi = odakModuluAcik ? 5 : 4;

  Widget _sekmeIcerigi(int sira) {
    if (!_acilanlar.contains(sira)) return const SizedBox.shrink();
    switch (sira) {
      case 0:
        return const BugunEkrani();
      case 1:
        return const DerslerEkrani();
      case 2:
        return const TakvimEkrani();
      case 3:
        return ftTimeAcik ? FtEkrani(kontrol: _ftKontrol) : const KutuphaneEkrani();
      default:
        return const OdakEkrani();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _sekme,
        children: [for (var i = 0; i < _sekmeSayisi; i++) _sekmeIcerigi(i)],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _sekme,
        onDestinationSelected: (sira) => setState(() {
          _sekme = sira;
          _acilanlar.add(sira);
        }),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Bugün',
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book),
            label: 'Dersler',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            selectedIcon: Icon(Icons.calendar_month),
            label: 'Takvim',
          ),
          if (ftTimeAcik)
            NavigationDestination(
              icon: Icon(Icons.timer_outlined),
              selectedIcon: Icon(Icons.timer),
              label: 'F.T. time',
            )
          else
            NavigationDestination(
              icon: Icon(Icons.local_library_outlined),
              selectedIcon: Icon(Icons.local_library),
              label: 'Kütüphane',
            ),
          if (odakModuluAcik)
            NavigationDestination(
              icon: Icon(Icons.water_outlined),
              selectedIcon: Icon(Icons.water),
              label: 'Odak',
            ),
        ],
      ),
    );
  }
}
