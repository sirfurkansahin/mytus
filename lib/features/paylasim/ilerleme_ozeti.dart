import 'package:app/core/tarih.dart';
import 'package:app/features/dersler/plan_deposu.dart';

/// Paylaşılan ilerleme özeti (1 Ocak 2027 kullanıcı kararı: "Paylaşım kodu").
/// Yalnız ders ve konu (video) adları, konunun bitip bitmediği ve ilk
/// "Çalıştım" günü girer. Notlar, süreler, denemeler ve diğer veriler GİRMEZ.
/// Zaman bilgisi yoktur; böylece değişmeyen ilerleme aynı metni üretir.
Map<String, Object?> ilerlemeOzeti(PlanDeposu depo) {
  var toplam = 0;
  var biten = 0;
  final dersler = <Map<String, Object?>>[];
  for (final d in depo.tumDersler) {
    final konular = depo.konular(d.id);
    final bitenler = <Map<String, Object?>>[];
    for (final k in konular) {
      if (!depo.konuCalisildi(k.id)) continue;
      final ilk = depo.ilkCalisma(k.id);
      bitenler.add({
        'ad': k.ad,
        // Önceden bitti işaretlenenlerde gün yoktur.
        'tarih': ilk == null ? null : tarihAnahtari(ilk),
      });
    }
    toplam += konular.length;
    biten += bitenler.length;
    dersler.add({
      'ad': d.ad,
      'toplam': konular.length,
      'biten': bitenler.length,
      'bitenler': bitenler,
    });
  }
  return {
    'surum': 1,
    'toplamKonu': toplam,
    'bitenKonu': biten,
    'siradaki': depo.siradakiKonu()?.ad,
    'dersler': dersler,
  };
}
