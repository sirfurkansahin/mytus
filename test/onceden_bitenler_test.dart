// "Önceden bitirdiklerini işaretle" ekranı (1 Ocak 2027): Odak sekmesinden
// açılır, KBB'deki bir video seçilince öncekilerle birlikte bitti sayılır.

import 'package:app/features/dersler/plan_deposu.dart';
import 'package:app/features/odak/odak_ekrani.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'yardimci.dart';

Future<void> _bekle(WidgetTester tester) async {
  for (var i = 0; i < 12; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  testWidgets('Odak sekmesinden açılır, KBB Patoloji 01 seçilince 59 konu bitti sayılır',
      (tester) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final depo = await doluDepo(tester);
    final kbb = depo.tumDersler.firstWhere((d) => d.ad.contains('KBB'));
    final hedef = depo.konular(kbb.id).firstWhere((k) => k.ad.startsWith('Patoloji · 01'));

    await tester.pumpWidget(
      DepoKapsami(deposu: depo, child: const MaterialApp(home: OdakEkrani())),
    );
    await _bekle(tester);

    final dugme = find.byKey(const ValueKey('odak_onceden_bitenler'));
    await tester.scrollUntilVisible(dugme, 300, scrollable: find.byType(Scrollable).first);
    await tester.tap(dugme);
    await _bekle(tester);
    expect(find.text('Önceden bitirdiklerin'), findsOneWidget);

    final ders = find.byKey(ValueKey('onceden_ders_${kbb.id}'));
    await tester.scrollUntilVisible(ders, 200, scrollable: find.byType(Scrollable).first);
    await tester.tap(ders);
    await _bekle(tester);
    final konu = find.byKey(ValueKey('onceden_konu_${hedef.id}'));
    await tester.scrollUntilVisible(konu, 100, scrollable: find.byType(Scrollable).first);
    await tester.tap(konu);
    await _bekle(tester);
    await tester.tap(find.byKey(const ValueKey('onceden_onayla')));
    await _bekle(tester);

    expect(depo.konuCalisildi(hedef.id), isTrue);
    expect(depo.siraliKonular.where((k) => k.oncedenBitti).length, 59);
    expect(find.textContaining('59 konu önceden bitti'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await _bekle(tester);
  });
}
