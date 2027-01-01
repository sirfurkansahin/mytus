// Odak modülü: tam ekran odak ekranı. Su altında süreyle büyüyen canlı,
// büyük saat, Küçült / Bitti / Durdur ve "Sıradaki derse geç".

import 'dart:async';

import 'package:app/features/dersler/plan_deposu.dart';
import 'package:app/features/odak/canli_gorunumu.dart';
import 'package:app/features/odak/canli_turleri.dart';
import 'package:app/features/odak/odak_kronometre.dart';
import 'package:app/features/odak/sahne.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Odak ekranını açar (sayaç çalışıyorsa).
Future<void> odakEkraniniAc(BuildContext context) {
  return Navigator.of(context).push<void>(
    MaterialPageRoute<void>(
      fullscreenDialog: true,
      builder: (_) => const OdakSayacEkrani(),
    ),
  );
}

/// Sayacı durdurur ve kısa bilgi gösterir. [bitti] ise konu "Çalıştım" olur.
void odakDurdurVeBildir(BuildContext context, PlanDeposu depo, {bool bitti = false}) {
  final r = depo.kronometre;
  if (r == null) return;
  final konu = depo.konuBul(r.konuId);
  final tur = dersinCanlisi(depo, konu?.dersId);
  final kayit = depo.odakDurdur(DateTime.now().millisecondsSinceEpoch, bitti: bitti);
  final sure = kayit == null ? '' : ' · ${odakSuresiMetni(kayit.sureSaniye)}';
  final mesaj = bitti
      ? '${konu?.ad ?? 'Konu'} çalışıldı sayıldı$sure'
      : kayit == null
          ? 'Sayaç durdu'
          : '${tur.ad} akvaryuma eklendi$sure';
  ScaffoldMessenger.maybeOf(context)?.showSnackBar(SnackBar(content: Text(mesaj)));
}

class OdakSayacEkrani extends StatefulWidget {
  const OdakSayacEkrani({super.key});

  @override
  State<OdakSayacEkrani> createState() => _OdakSayacEkraniState();
}

class _OdakSayacEkraniState extends State<OdakSayacEkrani> {
  Timer? _saat;
  bool _kapaniyor = false;

  @override
  void initState() {
    super.initState();
    _saat = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _saat?.cancel();
    super.dispose();
  }

  void _kapat() {
    if (_kapaniyor) return;
    _kapaniyor = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Navigator.of(context).maybePop();
    });
  }

  @override
  Widget build(BuildContext context) {
    final depo = DepoKapsami.of(context);
    final r = depo.kronometre;
    if (r == null) {
      _kapat();
      return const Scaffold(backgroundColor: Color(0xFF0B2746));
    }
    final simdi = DateTime.now();
    final sn = r.toplamSaniye(simdi.millisecondsSinceEpoch);
    final konu = depo.konuBul(r.konuId);
    final ders = konu == null ? null : depo.dersBul(konu.dersId);
    final tur = dersinCanlisi(depo, konu?.dersId);
    final asama = asamaNo(sn);
    final kalan = sonrakiAsamayaDakika(sn);
    final asamaMetni = kalan == null
        ? asamaAdi(tur, asama)
        : '${asamaAdi(tur, asama)} · ${asamaAdi(tur, asama + 1).toLowerCase()} '
            'olmasına $kalan dk';
    final sonraki = depo.konudanSonraki(r.konuId);
    const beyaz = Colors.white;
    final soluk = Colors.white.withValues(alpha: 0.85);

    return Scaffold(
      backgroundColor: const Color(0xFF0B2746),
      body: Stack(
        children: [
          Positioned.fill(
            child: SvgPicture.string(
              odakSahnesiSvg(sahneModu(simdi)),
              fit: BoxFit.cover,
            ),
          ),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, kutu) {
                final canliGenislik = (kutu.maxWidth * 0.62).clamp(160.0, 420.0);
                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                      child: Column(
                        children: [
                          Text(
                            konu?.ad ?? 'Konu',
                            key: const ValueKey('odak_konu'),
                            textAlign: TextAlign.center,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: beyaz,
                              fontSize: 20,
                              fontWeight: FontWeight.w900,
                              shadows: [Shadow(blurRadius: 6, color: Colors.black45)],
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${ders?.ad ?? ''} · ${tur.ad} (${tur.bilimselAd})',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: soluk, fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            saatMetni(sn),
                            key: const ValueKey('odak_saat'),
                            style: const TextStyle(
                              color: beyaz,
                              fontSize: 56,
                              fontWeight: FontWeight.w900,
                              fontFeatures: [FontFeature.tabularFigures()],
                              shadows: [Shadow(blurRadius: 8, color: Colors.black45)],
                            ),
                          ),
                          Text(
                            asamaMetni,
                            textAlign: TextAlign.center,
                            style: TextStyle(color: soluk, fontWeight: FontWeight.w800),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Center(
                        child: SizedBox(
                          width: canliGenislik + kutu.maxWidth * 0.2,
                          height: canliGenislik * 0.75,
                          child: Center(
                            child: YuzenCanli(
                              key: ValueKey('${tur.anahtar}$asama'),
                              tur: tur,
                              asama: asama,
                              genislik: canliGenislik,
                              genlik: kutu.maxWidth * 0.1,
                              sureSaniye: 9,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      child: Column(
                        children: [
                          if (sonraki != null) ...[
                            Text(
                              'Sıradaki: ${sonraki.ad}',
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(color: soluk, fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 6),
                            SizedBox(
                              width: double.infinity,
                              child: FilledButton.icon(
                                key: const ValueKey('odak_siradaki'),
                                style: FilledButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  foregroundColor: const Color(0xFF164BA8),
                                  minimumSize: const Size.fromHeight(52),
                                ),
                                onPressed: () {
                                  final n = depo.odakSiradakineGec(
                                    DateTime.now().millisecondsSinceEpoch,
                                  );
                                  if (n == null) return;
                                  ScaffoldMessenger.maybeOf(context)?.showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        '${konu?.ad ?? 'Konu'} çalışıldı sayıldı. Sıradaki başladı.',
                                      ),
                                    ),
                                  );
                                },
                                icon: const Icon(Icons.skip_next),
                                label: const Text(
                                  'Sıradaki derse geç',
                                  style: TextStyle(fontWeight: FontWeight.w900),
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                          ],
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton(
                                  key: const ValueKey('odak_kucult'),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: beyaz,
                                    side: const BorderSide(color: Colors.white70, width: 2),
                                    minimumSize: const Size.fromHeight(52),
                                  ),
                                  onPressed: () => Navigator.of(context).maybePop(),
                                  child: const Text('Küçült'),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: FilledButton(
                                  key: const ValueKey('odak_bitti'),
                                  style: FilledButton.styleFrom(
                                    backgroundColor: const Color(0xFFFF8A1C),
                                    foregroundColor: beyaz,
                                    minimumSize: const Size.fromHeight(52),
                                  ),
                                  onPressed: () => odakDurdurVeBildir(context, depo, bitti: true),
                                  child: const Text(
                                    'Bitti',
                                    style: TextStyle(fontWeight: FontWeight.w900),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: FilledButton(
                                  key: const ValueKey('odak_durdur'),
                                  style: FilledButton.styleFrom(
                                    backgroundColor: Color(tur.koyuRenk),
                                    foregroundColor: beyaz,
                                    minimumSize: const Size.fromHeight(52),
                                  ),
                                  onPressed: () => odakDurdurVeBildir(context, depo),
                                  child: const Text(
                                    'Durdur',
                                    style: TextStyle(fontWeight: FontWeight.w900),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
