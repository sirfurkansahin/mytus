// Odak modülü: canlıyı çizen parçalar (hareketsiz resim, yüzen canlı, canlı seçici).

import 'dart:async';
import 'dart:math' as math;

import 'package:app/features/dersler/plan_deposu.dart';
import 'package:app/features/odak/canli_cizimleri.dart';
import 'package:app/features/odak/canli_turleri.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:vector_graphics/vector_graphics_compat.dart'
    show RenderingStrategy;

/// Anahtarı verilen canlı türü; yoksa [yedek] metninden kararlı biçimde seçilir.
CanliTuru canliBul(String? anahtar, {String yedek = ''}) {
  for (final t in canliTurleri) {
    if (t.anahtar == anahtar) return t;
  }
  return canliTurleri[kararliOzet(yedek) % canliTurleri.length];
}

/// Dersin canlısı (atanmamışsa ders kimliğinden kararlı seçim).
CanliTuru dersinCanlisi(PlanDeposu depo, int? dersId) =>
    canliBul(dersId == null ? null : depo.dersCanlisi(dersId), yedek: 'd$dersId');

/// Hareketsiz canlı resmi. [genislik] verilir, yükseklik orana göre hesaplanır.
class CanliResmi extends StatelessWidget {
  const CanliResmi({
    super.key,
    required this.tur,
    this.asama = 3,
    this.genislik = 48,
    this.hareketli = false,
  });

  final CanliTuru tur;
  final int asama;
  final double genislik;

  /// Resim sürekli yer değiştiriyorsa bir kez resme çevrilir, sonra hazır resim
  /// kaydırılır. Yoksa onlarca parçası her karede baştan çizilir.
  final bool hareketli;

  @override
  Widget build(BuildContext context) {
    return SvgPicture.string(
      canliSvg(tur, asama),
      width: genislik,
      height: genislik * 0.75,
      fit: BoxFit.contain,
      semanticsLabel: tur.ad,
      renderingStrategy:
          hareketli ? RenderingStrategy.raster : RenderingStrategy.picture,
    );
  }
}

/// Yüzen canlıların ortak saati: saniyede 30 kare. Canlılar ağır hareket ettiği
/// için fark görünmez. Önceden her canlı ekranın kendi hızına (saniyede 60 ya da
/// 120 kare) bağlıydı; telefon ısınıyor, iPhone'da düğmeler geç tepki veriyordu
/// (2 Ocak 2027).
class _YuzmeSaati extends ChangeNotifier {
  static const Duration _adim = Duration(milliseconds: 33);

  Timer? _zamanlayici;
  int _tik = 0;

  double get saniye => _tik * _adim.inMilliseconds / 1000;

  @override
  void addListener(VoidCallback listener) {
    super.addListener(listener);
    _zamanlayici ??= Timer.periodic(_adim, (_) {
      _tik++;
      notifyListeners();
    });
  }

  @override
  void removeListener(VoidCallback listener) {
    super.removeListener(listener);
    if (hasListeners) return;
    _zamanlayici?.cancel();
    _zamanlayici = null;
  }
}

final _YuzmeSaati _yuzmeSaati = _YuzmeSaati();

/// Kendi şeridinde sağa sola yüzen, hafifçe süzülen canlı (Odak'taki hareket).
/// Kuyruk hareketi yok: çizim tek parça olarak kaydırılır. Sekme görünmüyorsa
/// ya da telefonda "hareketi azalt" açıksa durur.
class YuzenCanli extends StatelessWidget {
  const YuzenCanli({
    super.key,
    required this.tur,
    required this.asama,
    required this.genislik,
    required this.genlik,
    this.sureSaniye = 12,
    this.gecikmeSaniye = 0,
  });

  final CanliTuru tur;
  final int asama;
  final double genislik;

  /// Sağa ve sola en fazla kaç piksel gidileceği.
  final double genlik;
  final double sureSaniye;
  final double gecikmeSaniye;

  /// Odak'taki "swim" hareketi: %0–47 sağa, %50'de döner, %50–97 sola, sonra döner.
  (double, double) _konum(double t) {
    double yumusak(double x) => 0.5 - math.cos(x * math.pi) / 2;
    if (t < 0.47) return (-1 + 2 * yumusak(t / 0.47), 1);
    if (t < 0.5) return (1, 1 - 2 * yumusak((t - 0.47) / 0.03));
    if (t < 0.97) return (1 - 2 * yumusak((t - 0.5) / 0.47), -1);
    return (-1, -1 + 2 * yumusak((t - 0.97) / 0.03));
  }

  @override
  Widget build(BuildContext context) {
    final dursun = !TickerMode.valuesOf(context).enabled ||
        (MediaQuery.maybeDisableAnimationsOf(context) ?? false);
    return AnimatedBuilder(
      animation: dursun ? const AlwaysStoppedAnimation(0) : _yuzmeSaati,
      child: CanliResmi(
        tur: tur,
        asama: asama,
        genislik: genislik,
        hareketli: true,
      ),
      builder: (context, child) {
        final an = _yuzmeSaati.saniye + gecikmeSaniye;
        final (x, yon) = _konum(an / sureSaniye % 1.0);
        // 2,6 sn'de yukarı, 2,6 sn'de aşağı süzülür.
        final suzulme = (an / 2.6 % 2 - 1).abs();
        final y = (suzulme * 2 - 1) * 1.5 * genislik / 48;
        return Transform.translate(
          offset: Offset(x * genlik, y),
          child: Transform(
            alignment: Alignment.center,
            transform: Matrix4.diagonal3Values(yon == 0 ? 0.01 : yon, 1, 1),
            child: child,
          ),
        );
      },
    );
  }
}

/// Canlı seçme penceresi: yaşam alanına göre sekmeler. Seçilen türün anahtarını döner.
Future<String?> canliSec(BuildContext context, {String? secili}) {
  return showDialog<String>(
    context: context,
    builder: (_) => _CanliSecici(secili: secili),
  );
}

class _CanliSecici extends StatefulWidget {
  const _CanliSecici({this.secili});

  final String? secili;

  @override
  State<_CanliSecici> createState() => _CanliSeciciState();
}

class _CanliSeciciState extends State<_CanliSecici> {
  late String _kategori;

  @override
  void initState() {
    super.initState();
    _kategori = canliBul(widget.secili).kategori;
    if (widget.secili == null) _kategori = canliKategorileri.first.anahtar;
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final liste = [
      for (final t in canliTurleri)
        if (t.kategori == _kategori) t,
    ];
    return AlertDialog(
      title: const Text('Canlı seç'),
      contentPadding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      content: SizedBox(
        width: 360,
        height: 420,
        child: Column(
          children: [
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final k in canliKategorileri)
                    Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: ChoiceChip(
                        label: Text(k.ad),
                        selected: k.anahtar == _kategori,
                        onSelected: (_) => setState(() => _kategori = k.anahtar),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                childAspectRatio: 1.15,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                children: [
                  for (final t in liste)
                    InkWell(
                      key: ValueKey('canli_${t.anahtar}'),
                      borderRadius: BorderRadius.circular(14),
                      onTap: () => Navigator.of(context).pop(t.anahtar),
                      child: Ink(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            width: 2,
                            color: t.anahtar == widget.secili
                                ? tema.colorScheme.primary
                                : tema.colorScheme.outlineVariant,
                          ),
                        ),
                        padding: const EdgeInsets.all(6),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CanliResmi(tur: t, genislik: 64),
                            Text(
                              t.ad,
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontWeight: FontWeight.w800),
                            ),
                            Text(
                              t.bilimselAd,
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: tema.textTheme.bodySmall?.copyWith(
                                fontStyle: FontStyle.italic,
                                color: tema.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Vazgeç'),
        ),
      ],
    );
  }
}
