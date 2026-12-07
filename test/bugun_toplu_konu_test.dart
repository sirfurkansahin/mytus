import 'package:app/core/tarih.dart';
import 'package:app/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'yardimci.dart';

void main() {
  testWidgets(
      'Bugün ekranında kutucuklarla birden çok konu seçilip Takvime Ekle ile eklenir',
      (tester) async {
    tester.view.physicalSize = const Size(800, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final depo = await doluDepo(tester);
    final ilkDers = depo.tumDersler.first;
    final konular = depo.konular(ilkDers.id);
    expect(konular.length, greaterThanOrEqualTo(2));

    await tester.pumpWidget(MyTusApp(deposu: depo, ftNative: SahteNative()));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('+ Bugüne konu yerleştir'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('+ Bugüne konu yerleştir'));
    await tester.pumpAndSettle();

    await tester.tap(find.text(ilkDers.ad));
    await tester.pumpAndSettle();

    // İlk konunun kutucuğunu işaretle, ardından ikinci konuyu seç.
    final ilkSatirKutusu = find.descendant(
      of: find.widgetWithText(ListTile, konular[0].ad),
      matching: find.byType(Checkbox),
    );
    await tester.tap(ilkSatirKutusu);
    await tester.pumpAndSettle();

    await tester.tap(find.text(konular[1].ad));
    await tester.pumpAndSettle();

    expect(find.text('Takvime Ekle'), findsOneWidget);
    await tester.tap(find.text('Takvime Ekle'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    final bugun = gunBasi(DateTime.now());
    final eklenen = depo.calismalarGun(bugun);
    expect(
      eklenen.map((c) => c.konuId).toList(),
      [konular[0].id, konular[1].id],
    );
    expect(find.text('Bugünün planı'), findsOneWidget);
    expect(
      find.text('2 konu (${ilkDers.ad}) bugüne yerleştirildi.'),
      findsOneWidget,
    );

    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets(
      'Bugün ekranında Dersler (Toplu Ekle) sekmesinden dersler seçilip eklenir',
      (tester) async {
    tester.view.physicalSize = const Size(800, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final depo = await doluDepo(tester);
    final d1 = depo.tumDersler[0];
    final d2 = depo.tumDersler[1];
    final beklenenSayi =
        depo.konular(d1.id).length + depo.konular(d2.id).length;

    await tester.pumpWidget(MyTusApp(deposu: depo, ftNative: SahteNative()));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('+ Bugüne konu yerleştir'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('+ Bugüne konu yerleştir'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Dersler (Toplu Ekle)'));
    await tester.pumpAndSettle();

    await tester.tap(find.text(d1.ad));
    await tester.pumpAndSettle();
    await tester.tap(find.text(d2.ad));
    await tester.pumpAndSettle();

    expect(find.text('Takvime Ekle'), findsOneWidget);
    await tester.tap(find.text('Takvime Ekle'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    // Günlük yeni konu sınırı aşılınca toplam sayıyla onay sorulmalı.
    expect(find.text('Bu gün dolu görünüyor'), findsOneWidget);
    expect(
      find.textContaining('$beklenenSayi yeni konu daha eklensin mi?'),
      findsOneWidget,
    );
    await tester.tap(find.text('Yine de ekle'));
    await tester.pumpAndSettle();

    final bugun = gunBasi(DateTime.now());
    expect(depo.calismalarGun(bugun).length, beklenenSayi);
    expect(find.text('Bugünün planı'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets(
      'Bugün ekranında tek konuya doğrudan dokunulduğunda hızlı tekil ekleme çalışır',
      (tester) async {
    tester.view.physicalSize = const Size(800, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final depo = await doluDepo(tester);
    final ilkDers = depo.tumDersler.first;
    final ilkKonu = depo.konular(ilkDers.id).first;

    await tester.pumpWidget(MyTusApp(deposu: depo, ftNative: SahteNative()));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('+ Bugüne konu yerleştir'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('+ Bugüne konu yerleştir'));
    await tester.pumpAndSettle();

    await tester.tap(find.text(ilkDers.ad));
    await tester.pumpAndSettle();
    await tester.tap(find.text(ilkKonu.ad));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    final bugun = gunBasi(DateTime.now());
    final eklenen = depo.calismalarGun(bugun);
    expect(eklenen.length, 1);
    expect(eklenen.single.konuId, ilkKonu.id);

    await tester.pumpWidget(const SizedBox.shrink());
  });
}
