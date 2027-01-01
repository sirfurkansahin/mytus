// Odak modülü: alt menüdeki 5. sekme (1 Ocak 2027 kullanıcı kararı).
// "Sayaç": sıradaki video, çalışan sayaç, dersler ve canlıları.
// "İstatistik": bugün/hafta süresi, haftalık akvaryum, derslere ve konulara göre süre.

import 'dart:async';

import 'package:app/core/renkler.dart';
import 'package:app/core/tarih.dart';
import 'package:app/features/dersler/modeller.dart';
import 'package:app/features/dersler/plan_deposu.dart';
import 'package:app/features/ft_time/odak_kaydi.dart';
import 'package:app/features/odak/akvaryum.dart';
import 'package:app/features/odak/canli_gorunumu.dart';
import 'package:app/features/odak/odak_kronometre.dart';
import 'package:app/features/odak/odak_sayac_ekrani.dart';
import 'package:app/features/odak/onceden_bitenler_ekrani.dart';
import 'package:app/features/odak/sahne.dart';
import 'package:app/features/takvim/konu_sec_ekrani.dart';
import 'package:flutter/material.dart';

enum _Bolum { sayac, istatistik }

enum _Aralik { bugun, hafta, tumu }

class OdakEkrani extends StatefulWidget {
  const OdakEkrani({super.key});

  @override
  State<OdakEkrani> createState() => _OdakEkraniState();
}

class _OdakEkraniState extends State<OdakEkrani> {
  _Bolum _bolum = _Bolum.sayac;
  _Aralik _aralik = _Aralik.hafta;
  bool _test = false;
  Timer? _saat;

  @override
  void initState() {
    super.initState();
    // Saat çalışırken her saniye yenilenir.
    _saat = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && DepoKapsami.oku(context).kronometre != null) setState(() {});
    });
    // Canlısı olmayan derslere bir kez rastgele canlı atanır (Odak'taki gibi).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) DepoKapsami.oku(context).dersCanlilariniDagit();
    });
  }

  @override
  void dispose() {
    _saat?.cancel();
    super.dispose();
  }

  Future<void> _baslat(PlanDeposu depo, int konuId) async {
    depo.odakBaslat(konuId, DateTime.now().millisecondsSinceEpoch);
    await odakEkraniniAc(context);
  }

  Future<void> _konuSec(PlanDeposu depo) async {
    final secim = await Navigator.of(context).push<dynamic>(
      MaterialPageRoute<dynamic>(
        builder: (_) => const KonuSecEkrani(cokluSecim: false),
      ),
    );
    if (!mounted) return;
    final id = secim is int ? secim : (secim is List<int> && secim.isNotEmpty ? secim.first : null);
    if (id == null) return;
    await _baslat(depo, id);
  }

  Future<void> _canliDegistir(PlanDeposu depo, Ders ders) async {
    final secilen = await canliSec(context, secili: depo.dersCanlisi(ders.id));
    if (secilen != null) depo.dersCanlisiAta(ders.id, secilen);
  }

  @override
  Widget build(BuildContext context) {
    final depo = DepoKapsami.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Odak', style: TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          SegmentedButton<_Bolum>(
            segments: const [
              ButtonSegment(
                value: _Bolum.sayac,
                label: Text('Sayaç'),
                icon: Icon(Icons.timer_outlined),
              ),
              ButtonSegment(
                value: _Bolum.istatistik,
                label: Text('İstatistik'),
                icon: Icon(Icons.bar_chart),
              ),
            ],
            selected: {_bolum},
            onSelectionChanged: (s) => setState(() => _bolum = s.first),
          ),
          const SizedBox(height: 16),
          if (depo.kronometre != null) _CalisanSayac(depo: depo),
          if (_bolum == _Bolum.sayac)
            ..._sayacBolumu(context, depo)
          else
            ..._istatistikBolumu(context, depo),
        ],
      ),
    );
  }

  List<Widget> _sayacBolumu(BuildContext context, PlanDeposu depo) {
    final tema = Theme.of(context);
    final siradaki = depo.siradakiKonu();
    final calisan = depo.kronometre;
    return [
      if (siradaki == null)
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              depo.tumDersler.isEmpty
                  ? 'Henüz ders yok. Dersler sekmesinden ders ve konu ekle.'
                  : 'Tüm konular çalışıldı. Başka bir konuyu yeniden çalışmak için konu seç.',
            ),
          ),
        )
      else
        _SiradakiKart(
          konu: siradaki,
          calisiyor: calisan?.konuId == siradaki.id,
          onBaslat: () => calisan?.konuId == siradaki.id
              ? odakEkraniniAc(context)
              : _baslat(depo, siradaki.id),
        ),
      const SizedBox(height: 8),
      OutlinedButton.icon(
        key: const ValueKey('odak_konu_sec'),
        onPressed: () => _konuSec(depo),
        icon: const Icon(Icons.search),
        label: const Text('Başka konu seç ve başlat'),
      ),
      // 1 Ocak 2027: ders listesinin altında gözden kaçtığı için kartın altına alındı.
      const SizedBox(height: 4),
      TextButton.icon(
        key: const ValueKey('odak_onceden_bitenler'),
        onPressed: () => Navigator.of(context).push<void>(
          MaterialPageRoute<void>(builder: (_) => const OncedenBitenlerEkrani()),
        ),
        icon: const Icon(Icons.playlist_add_check),
        label: const Text('Önceden bitirdiklerini işaretle'),
      ),
      const SizedBox(height: 20),
      Text(
        'Dersler ve canlıları',
        style: tema.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900),
      ),
      const SizedBox(height: 4),
      Text(
        'Her dersin bir canlısı var. Değiştirmek için canlıya dokun.',
        style: tema.textTheme.bodySmall?.copyWith(color: tema.colorScheme.onSurfaceVariant),
      ),
      const SizedBox(height: 8),
      for (final d in depo.tumDersler)
        _DersSatiri(
          ders: d,
          onCanli: () => _canliDegistir(depo, d),
        ),
    ];
  }

  List<Widget> _istatistikBolumu(BuildContext context, PlanDeposu depo) {
    final tema = Theme.of(context);
    final simdi = DateTime.now();
    final bugun = gunBasi(simdi);
    final hafta = haftaBasi(simdi);
    int toplam(List<OdakKaydi> l) => l.fold(0, (t, o) => t + o.sureSaniye);
    final calisanSn = depo.kronometre?.parcaSaniye(simdi.millisecondsSinceEpoch) ?? 0;
    final bugunSn = toplam(depo.odakKayitlari(bugun, gunEkle(bugun, 1))) + calisanSn;
    final haftaSn = toplam(depo.odakKayitlari(hafta, gunEkle(hafta, 7))) + calisanSn;
    final canlilar = _test ? testCanlilari() : haftaninCanlilari(depo, simdi);

    final bas = switch (_aralik) {
      _Aralik.bugun => bugun,
      _Aralik.hafta => hafta,
      _Aralik.tumu => DateTime(2000),
    };
    final kayitlar = depo.odakKayitlari(bas, gunEkle(bugun, 1));
    final dersSure = <int?, int>{};
    final konuSure = <int?, int>{};
    for (final o in kayitlar) {
      final dersId = o.konuId == null ? null : depo.konuBul(o.konuId!)?.dersId;
      dersSure[dersId] = (dersSure[dersId] ?? 0) + o.sureSaniye;
      konuSure[o.konuId] = (konuSure[o.konuId] ?? 0) + o.sureSaniye;
    }
    final dersSatirlari = [
      for (final e in dersSure.entries)
        if (e.value > 0)
          _Cubuk(
            ad: e.key == null ? 'Konusuz' : depo.dersBul(e.key!)?.ad ?? 'Silinmiş ders',
            saniye: e.value,
          ),
    ]..sort((a, b) => b.saniye.compareTo(a.saniye));
    final konuSatirlari = [
      for (final e in konuSure.entries)
        if (e.value > 0)
          _Cubuk(
            ad: e.key == null ? 'Konusuz' : depo.konuBul(e.key!)?.ad ?? 'Silinmiş konu',
            alt: e.key == null
                ? null
                : depo.dersBul(depo.konuBul(e.key!)?.dersId ?? -1)?.ad,
            saniye: e.value,
          ),
    ]..sort((a, b) => b.saniye.compareTo(a.saniye));

    return [
      Row(
        children: [
          Expanded(child: _SureKutusu(baslik: 'Bugün', saniye: bugunSn)),
          const SizedBox(width: 10),
          Expanded(child: _SureKutusu(baslik: 'Bu hafta', saniye: haftaSn)),
        ],
      ),
      const SizedBox(height: 20),
      Row(
        children: [
          Expanded(
            child: Text(
              'Bu haftanın akvaryumu',
              style: tema.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900),
            ),
          ),
          TextButton(
            key: const ValueKey('odak_test_gorunumu'),
            onPressed: () => setState(() => _test = !_test),
            style: _test
                ? TextButton.styleFrom(
                    backgroundColor: turuncuVurgu,
                    foregroundColor: Colors.white,
                  )
                : null,
            child: Text(_test ? 'Gerçeğe dön' : 'Test görünümü'),
          ),
        ],
      ),
      const SizedBox(height: 8),
      Akvaryum(canlilar: canlilar, mod: sahneModu(simdi)),
      const SizedBox(height: 8),
      AkvaryumOzeti(canlilar: canlilar, test: _test),
      const SizedBox(height: 24),
      SegmentedButton<_Aralik>(
        segments: const [
          ButtonSegment(value: _Aralik.bugun, label: Text('Bugün')),
          ButtonSegment(value: _Aralik.hafta, label: Text('Bu hafta')),
          ButtonSegment(value: _Aralik.tumu, label: Text('Tümü')),
        ],
        selected: {_aralik},
        onSelectionChanged: (s) => setState(() => _aralik = s.first),
      ),
      const SizedBox(height: 16),
      Text(
        'Derslere göre',
        style: tema.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w900),
      ),
      const SizedBox(height: 8),
      ..._cubuklar(context, dersSatirlari),
      const SizedBox(height: 16),
      Text(
        'Konulara göre',
        style: tema.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w900),
      ),
      const SizedBox(height: 8),
      ..._cubuklar(context, konuSatirlari),
    ];
  }

  List<Widget> _cubuklar(BuildContext context, List<_Cubuk> satirlar) {
    if (satirlar.isEmpty) {
      return [
        Text(
          'Bu aralıkta kayıt yok.',
          style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
        ),
      ];
    }
    final enCok = satirlar.first.saniye;
    return [
      for (final s in satirlar.take(20)) _CubukSatiri(cubuk: s, enCok: enCok),
    ];
  }
}

/// Sayaç çalışırken üstte duran turuncu şerit: konu, saat, Aç ve Durdur.
class _CalisanSayac extends StatelessWidget {
  const _CalisanSayac({required this.depo});

  final PlanDeposu depo;

  @override
  Widget build(BuildContext context) {
    final r = depo.kronometre!;
    final konu = depo.konuBul(r.konuId);
    final ders = konu == null ? null : depo.dersBul(konu.dersId);
    final sn = r.toplamSaniye(DateTime.now().millisecondsSinceEpoch);
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Material(
        color: turuncuVurgu,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          key: const ValueKey('odak_calisan'),
          borderRadius: BorderRadius.circular(18),
          onTap: () => odakEkraniniAc(context),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 8, 10),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        konu?.ad ?? 'Konu',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        ders?.ad ?? '',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Colors.white),
                      ),
                    ],
                  ),
                ),
                Text(
                  saatMetni(sn),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(width: 6),
                FilledButton(
                  key: const ValueKey('odak_serit_durdur'),
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: turuncuDerin,
                  ),
                  onPressed: () => odakDurdurVeBildir(context, depo),
                  child: const Text('Durdur'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// "Sıradaki video" kartı: konu, ders, canlı ve Başlat.
class _SiradakiKart extends StatelessWidget {
  const _SiradakiKart({
    required this.konu,
    required this.calisiyor,
    required this.onBaslat,
  });

  final Konu konu;
  final bool calisiyor;
  final VoidCallback onBaslat;

  @override
  Widget build(BuildContext context) {
    final depo = DepoKapsami.of(context);
    final tema = Theme.of(context);
    final ders = depo.dersBul(konu.dersId);
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: tema.colorScheme.primary, width: 2),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            CanliResmi(tur: dersinCanlisi(depo, konu.dersId), genislik: 56),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'SIRADAKİ VİDEO',
                    style: TextStyle(
                      color: tema.colorScheme.primary,
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  Text(
                    konu.ad,
                    key: const ValueKey('odak_siradaki_ad'),
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
                  ),
                  if (ders != null)
                    Text(
                      ders.ad,
                      style: tema.textTheme.bodySmall?.copyWith(
                        color: tema.colorScheme.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            FilledButton(
              key: const ValueKey('odak_baslat'),
              style: FilledButton.styleFrom(
                backgroundColor: calisiyor ? turuncuVurgu : null,
                minimumSize: const Size(88, 48),
              ),
              onPressed: onBaslat,
              child: Text(calisiyor ? 'Aç' : 'Başlat'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Ders satırı: canlı (dokununca değişir), ad ve turuncu ilerleme çubuğu.
class _DersSatiri extends StatelessWidget {
  const _DersSatiri({required this.ders, required this.onCanli});

  final Ders ders;
  final VoidCallback onCanli;

  @override
  Widget build(BuildContext context) {
    final depo = DepoKapsami.of(context);
    final tema = Theme.of(context);
    final toplam = depo.konuSayisi(ders.id);
    final biten = depo.calisilanSayisi(ders.id);
    final tur = dersinCanlisi(depo, ders.id);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 14, 8),
          child: Row(
            children: [
              Tooltip(
                message: '${tur.ad} · değiştir',
                child: InkWell(
                  key: ValueKey('odak_canli_${ders.id}'),
                  borderRadius: BorderRadius.circular(12),
                  onTap: onCanli,
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: CanliResmi(tur: tur, genislik: 52),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ders.ad,
                      style: const TextStyle(fontWeight: FontWeight.w900),
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(7),
                      child: LinearProgressIndicator(
                        value: toplam == 0 ? 0 : biten / toplam,
                        minHeight: 10,
                        color: turuncuVurgu,
                        backgroundColor: tema.colorScheme.outlineVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Text(
                '$biten/$toplam',
                style: tema.textTheme.bodySmall?.copyWith(
                  color: tema.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SureKutusu extends StatelessWidget {
  const _SureKutusu({required this.baslik, required this.saniye});

  final String baslik;
  final int saniye;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            Text(
              odakSuresiMetni(saniye),
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w900,
                color: tema.colorScheme.primary,
              ),
            ),
            Text(baslik, style: tema.textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}

class _Cubuk {
  const _Cubuk({required this.ad, required this.saniye, this.alt});

  final String ad;
  final String? alt;
  final int saniye;
}

class _CubukSatiri extends StatelessWidget {
  const _CubukSatiri({required this.cubuk, required this.enCok});

  final _Cubuk cubuk;
  final int enCok;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(cubuk.ad, style: const TextStyle(fontWeight: FontWeight.w800)),
                    if (cubuk.alt != null)
                      Text(
                        cubuk.alt!,
                        style: tema.textTheme.bodySmall?.copyWith(
                          color: tema.colorScheme.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                odakSuresiMetni(cubuk.saniye),
                style: const TextStyle(fontWeight: FontWeight.w900),
              ),
            ],
          ),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: enCok == 0 ? 0 : cubuk.saniye / enCok,
              minHeight: 10,
              color: anaRenk,
              backgroundColor: tema.colorScheme.outlineVariant,
            ),
          ),
        ],
      ),
    );
  }
}
