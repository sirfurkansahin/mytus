// Odak modülü: bu haftanın akvaryumu. Her odak parçası bir canlı; canlı sayısı
// arttıkça akvaryum büyür (Odak sayfasındaki "haftalık akvaryum").

import 'dart:math' as math;

import 'package:app/core/tarih.dart';
import 'package:app/features/dersler/plan_deposu.dart';
import 'package:app/features/ft_time/odak_kaydi.dart';
import 'package:app/features/odak/canli_cizimleri.dart';
import 'package:app/features/odak/canli_gorunumu.dart';
import 'package:app/features/odak/canli_turleri.dart';
import 'package:app/features/odak/odak_kronometre.dart';
import 'package:app/features/odak/sahne.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:vector_graphics/vector_graphics_compat.dart'
    show RenderingStrategy;

/// Akvaryumda çizilecek tek canlı.
class AkvaryumCanlisi {
  const AkvaryumCanlisi({
    required this.kimlik,
    required this.tur,
    required this.saniye,
    this.dersId,
  });

  final String kimlik;
  final CanliTuru tur;
  final int saniye;
  final int? dersId;
}

/// Bu haftanın (Pazartesi başlangıçlı) odak parçaları, eskiden yeniye.
List<AkvaryumCanlisi> haftaninCanlilari(PlanDeposu depo, DateTime bugun) {
  final bas = haftaBasi(bugun);
  final kayitlar = depo.odakKayitlari(bas, gunEkle(bas, 7))
    ..sort((a, b) => a.tarihMs.compareTo(b.tarihMs));
  return [
    for (final OdakKaydi o in kayitlar)
      if (o.sureSaniye > 0)
        () {
          final dersId = o.konuId == null ? null : depo.konuBul(o.konuId!)?.dersId;
          return AkvaryumCanlisi(
            kimlik: o.anahtar,
            tur: dersinCanlisi(depo, dersId),
            saniye: o.sureSaniye,
            dersId: dersId,
          );
        }(),
  ];
}

/// Test görünümü: 40 canlının hepsi, kayıtlara bir şey eklenmez.
List<AkvaryumCanlisi> testCanlilari() {
  const sureler = [240, 600, 1200, 1800, 2400];
  return [
    for (var i = 0; i < canliTurleri.length; i++)
      AkvaryumCanlisi(
        kimlik: 'tst$i',
        tur: canliTurleri[i],
        saniye: sureler[kararliOzet('d${canliTurleri[i].anahtar}') % 5],
      ),
  ];
}

/// Akvaryum çizimi: arka plan SVG, üstünde yüzen canlılar.
class Akvaryum extends StatelessWidget {
  const Akvaryum({super.key, required this.canlilar, required this.mod});

  final List<AkvaryumCanlisi> canlilar;
  final SahneModu mod;

  static const double _genislik = 340;
  static const int _sutun = 4;

  @override
  Widget build(BuildContext context) {
    final n = canlilar.length;
    final satir = math.max(2, (n / _sutun).ceil());
    final yukseklik = 78.0 + satir * 44;
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: AspectRatio(
        aspectRatio: _genislik / yukseklik,
        child: LayoutBuilder(
          builder: (context, kutu) {
            final olcek = kutu.maxWidth / _genislik;
            const serit = _genislik / _sutun;
            return Stack(
              children: [
                Positioned.fill(
                  // Üstünde canlılar yüzdüğü için arka plan da hazır resim olarak
                  // durur, her karede baştan çizilmez.
                  child: SvgPicture.string(
                    akvaryumSvg(_genislik, yukseklik, mod, n),
                    width: kutu.maxWidth,
                    fit: BoxFit.fill,
                    renderingStrategy: RenderingStrategy.raster,
                  ),
                ),
                if (n == 0)
                  const Center(
                    child: Text(
                      'Bu hafta henüz canlı yok. Bir konu başlat.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
                    ),
                  ),
                for (var i = 0; i < n; i++)
                  () {
                    final c = canlilar[i];
                    final r = i ~/ _sutun, s = i % _sutun;
                    final cx = serit * s + serit / 2 + ((kararliOzet(c.kimlik) % 20) - 10);
                    final cy = 42 + r * 44 + ((kararliOzet('y${c.kimlik}') % 10) - 5);
                    // Odak'taki 0,7 ölçek: canlı kutusu 128 x 96 birim.
                    final g = 128 * 0.7 * olcek;
                    return Positioned(
                      left: cx * olcek - g / 2,
                      top: cy * olcek - g * 0.375,
                      width: g,
                      height: g * 0.75,
                      child: YuzenCanli(
                        tur: c.tur,
                        asama: asamaNo(c.saniye),
                        genislik: g,
                        genlik: serit * 0.35 * olcek,
                        sureSaniye: 10.0 + (kararliOzet(c.kimlik) % 8),
                        gecikmeSaniye: i * 1.7,
                      ),
                    );
                  }(),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Akvaryumun altındaki özet: toplam ve ders başına canlı sayısı ve süre.
class AkvaryumOzeti extends StatelessWidget {
  const AkvaryumOzeti({super.key, required this.canlilar, required this.test});

  final List<AkvaryumCanlisi> canlilar;
  final bool test;

  @override
  Widget build(BuildContext context) {
    final depo = DepoKapsami.of(context);
    final tema = Theme.of(context);
    if (test) {
      return Text(
        'Test görünümü: ${canlilar.length} canlı · kayıtlarına eklenmedi',
        style: const TextStyle(fontWeight: FontWeight.w800),
      );
    }
    if (canlilar.isEmpty) return const SizedBox.shrink();
    final toplam = canlilar.fold<int>(0, (t, c) => t + c.saniye);
    final dersler = <int?, (int, int)>{};
    for (final c in canlilar) {
      final v = dersler[c.dersId] ?? (0, 0);
      dersler[c.dersId] = (v.$1 + 1, v.$2 + c.saniye);
    }
    return Wrap(
      spacing: 10,
      runSpacing: 6,
      children: [
        Text(
          'Bu hafta ${canlilar.length} canlı · ${odakSuresiMetni(toplam)}',
          style: const TextStyle(fontWeight: FontWeight.w900),
        ),
        for (final e in dersler.entries)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              CanliResmi(tur: dersinCanlisi(depo, e.key), genislik: 28),
              const SizedBox(width: 4),
              Text(
                '${e.key == null ? 'Konusuz' : depo.dersBul(e.key!)?.ad ?? 'Silinmiş ders'}'
                ' · ${e.value.$1} canlı, ${odakSuresiMetni(e.value.$2)}',
                style: tema.textTheme.bodySmall,
              ),
            ],
          ),
      ],
    );
  }
}
