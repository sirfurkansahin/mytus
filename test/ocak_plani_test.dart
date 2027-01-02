// Tek seferlik SpeeTUS Ocak planı yüklemesi (2 Ocak 2027 kullanıcı kararı):
// gizli bağlantıyla açılır, 207 video planlanan günlere yerleşir, günü geçenler
// bugüne gelir, bitmiş/takvimde olan atlanır, ikinci açılış bir şey eklemez.

import 'package:app/app/ana_iskelet.dart';
import 'package:app/core/veri_kaydi.dart';
import 'package:app/features/dersler/hazir_dersler.dart';
import 'package:app/features/dersler/plan_deposu.dart';
import 'package:app/features/takvim/ocak_plani.dart';
import 'package:app/features/takvim/ocak_plani_verisi.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'yardimci.dart';

Future<PlanDeposu> _depo() async {
  final d = PlanDeposu(kayit: BellekKaydi(), kayitGecikmesi: Duration.zero);
  await d.yukle();
  await d.karsilamayiTamamla(
    sinavTarihi: DateTime(2027, 8, 22),
    secilenDersler: speetusDersler,
  );
  return d;
}

void main() {
  test('plan verisi: 207 video, 1–31 Ocak, hepsi SpeeTUS konusu', () async {
    expect(ocakPlaniOgeleri.length, 207);
    expect(ocakPlaniOgeleri.map((o) => '${o.ders}|${o.konu}').toSet().length, 207);
    expect(ocakPlaniOgeleri.every((o) => o.gun >= 1 && o.gun <= 31), isTrue);
    final d = await _depo();
    final o = ocakPlaniOnizle(d, DateTime(2027, 1, 1));
    expect(o.bulunamayan, 0);
    expect(o.eklenecek, 207);
    expect(o.buguneGelen, 0);
  });

  test('bağlantı tanıma', () {
    expect(
      ocakPlaniBaglantisiMi(
          Uri.parse('https://sirfurkansahin.github.io/mytus/?plan=ocak2027')),
      isTrue,
    );
    expect(
      ocakPlaniBaglantisiMi(Uri.parse('https://sirfurkansahin.github.io/mytus/')),
      isFalse,
    );
  });

  test('günlere yerleşir, geçmiş günler bugüne gelir, ikinci yükleme eklemez',
      () async {
    final d = await _depo();
    final bugun = DateTime(2027, 1, 2);
    final sayi = ocakPlaniniYukle(d, bugun);
    expect(sayi, 207);
    // 1 Ocak'ın 4 videosu + 2 Ocak'ın 10 videosu bugün.
    expect(d.calismalarGun(bugun).length, 14);
    expect(d.calismalarGun(DateTime(2027, 1, 12)).length, 11);
    expect(d.calismalarGun(DateTime(2027, 1, 31)).length, 2);
    expect(ocakPlaniniYukle(d, bugun), 0);
  });

  test('bitmiş ve takvimde bekleyen videolar atlanır', () async {
    final d = await _depo();
    final bugun = DateTime(2027, 1, 2);
    final ilkler = [for (final k in d.siraliKonular.take(59)) k.id];
    d.oncedenBitenleriAyarla(ilkler.last);
    // Plandaki bir video zaten 20 Ocak'ta takvimde.
    final planli = d.siraliKonular[100];
    d.calismaEkle(planli.id, DateTime(2027, 1, 20));
    final o = ocakPlaniOnizle(d, bugun);
    expect(o.atlanan, 1);
    expect(o.eklenecek, 206);
    ocakPlaniniYukle(d, bugun);
    expect(d.calismalarKonu(planli.id).length, 1);
    for (final id in ilkler) {
      expect(d.calismalarKonu(id), isEmpty);
    }
  });

  testWidgets('gizli bağlantıyla açılınca sorar, Yükle yerleştirir',
      (tester) async {
    final depo = await doluDepo(tester);
    await tester.pumpWidget(
      DepoKapsami(
        deposu: depo,
        child: MaterialApp(
          home: AnaIskelet(
            ftNative: SahteNative(),
            adres: Uri.parse('https://x.test/mytus/?plan=ocak2027'),
          ),
        ),
      ),
    );
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('SpeeTUS Ocak planı yüklensin mi?'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('ocak_plani_yukle')));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    var toplam = 0;
    for (final o in ocakPlaniOgeleri) {
      final ders = depo.tumDersler.firstWhere((d) => d.ad == o.ders);
      final k = depo.konular(ders.id).firstWhere((k) => k.ad == o.konu);
      toplam += depo.calismalarKonu(k.id).length;
    }
    expect(toplam, 207);
    expect(find.textContaining('video takvime yerleşti'), findsOneWidget);
  });

  testWidgets('bağlantı yoksa sormaz', (tester) async {
    final depo = await doluDepo(tester);
    await tester.pumpWidget(
      DepoKapsami(
        deposu: depo,
        child: MaterialApp(
          home: AnaIskelet(
            ftNative: SahteNative(),
            adres: Uri.parse('https://x.test/mytus/'),
          ),
        ),
      ),
    );
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('SpeeTUS Ocak planı yüklensin mi?'), findsNothing);
  });
}
