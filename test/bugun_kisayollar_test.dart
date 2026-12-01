// B4 (27 Kasım 2026 kullanıcı kararı, "A · Kısayol şeridi"): Bugün ekranının
// üstünde yalnız Rehber ve Ayarlar simgesi; altında adı yazan dört kısayol.

import 'package:app/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'yardimci.dart';

void main() {
  testWidgets('320 px ekranda üst satır taşmaz, kısayollar adıyla görünür',
      (tester) async {
    tester.view.physicalSize = const Size(320, 760);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final depo = await doluDepo(tester);
    await tester.pumpWidget(MyTusApp(deposu: depo, ftNative: SahteNative()));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    // Rehber ve Ayarlar aynı satırda, kısayollar onların altında.
    final ayarlar = tester.getCenter(find.byTooltip('Ayarlar'));
    final rehber = tester.getCenter(find.byTooltip('Kullanım Rehberi & SSS'));
    expect((ayarlar.dy - rehber.dy).abs(), lessThan(1));
    for (final ad in ['Denemeler', 'Defterler', 'İlerleme', 'Grup']) {
      expect(find.text(ad), findsOneWidget, reason: ad);
      expect(tester.getCenter(find.text(ad)).dy, greaterThan(ayarlar.dy));
    }

    await tester.tap(find.text('İlerleme'));
    await tester.pumpAndSettle();
    expect(find.text('Bu hafta'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
  });
}
