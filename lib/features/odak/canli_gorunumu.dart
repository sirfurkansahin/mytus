// Odak modülü: canlıyı çizen parçalar (hareketsiz resim, yüzen canlı, canlı seçici).

import 'dart:math' as math;

import 'package:app/features/dersler/plan_deposu.dart';
import 'package:app/features/odak/canli_cizimleri.dart';
import 'package:app/features/odak/canli_turleri.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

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
  });

  final CanliTuru tur;
  final int asama;
  final double genislik;

  @override
  Widget build(BuildContext context) {
    return SvgPicture.string(
      canliSvg(tur, asama),
      width: genislik,
      height: genislik * 0.75,
      fit: BoxFit.contain,
      semanticsLabel: tur.ad,
    );
  }
}

/// Kendi şeridinde sağa sola yüzen, hafifçe süzülen canlı (Odak'taki hareket).
/// Kuyruk hareketi yok: çizim tek parça olarak kaydırılır.
class YuzenCanli extends StatefulWidget {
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

  @override
  State<YuzenCanli> createState() => _YuzenCanliState();
}

class _YuzenCanliState extends State<YuzenCanli> with TickerProviderStateMixin {
  late final AnimationController _yuzme;
  late final AnimationController _suzulme;

  @override
  void initState() {
    super.initState();
    final sure = Duration(milliseconds: (widget.sureSaniye * 1000).round());
    _yuzme = AnimationController(vsync: this, duration: sure);
    _suzulme = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    );
    final baslangic = (widget.gecikmeSaniye / widget.sureSaniye) % 1.0;
    _yuzme.value = baslangic;
    _suzulme.value = (widget.gecikmeSaniye / 2.6) % 1.0;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final hareketsiz = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (hareketsiz) {
      _yuzme.stop();
      _suzulme.stop();
    } else {
      if (!_yuzme.isAnimating) _yuzme.repeat();
      if (!_suzulme.isAnimating) _suzulme.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _yuzme.dispose();
    _suzulme.dispose();
    super.dispose();
  }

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
    final resim = CanliResmi(
      tur: widget.tur,
      asama: widget.asama,
      genislik: widget.genislik,
    );
    return AnimatedBuilder(
      animation: Listenable.merge([_yuzme, _suzulme]),
      child: resim,
      builder: (context, child) {
        final (x, yon) = _konum(_yuzme.value);
        final y = (_suzulme.value * 2 - 1) * 1.5 * widget.genislik / 48;
        return Transform.translate(
          offset: Offset(x * widget.genlik, y),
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
