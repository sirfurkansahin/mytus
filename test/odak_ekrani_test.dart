// Odak sekmesi ekran testi (1 Ocak 2027): sıradaki video, başlat, odak ekranı, durdur.

import 'package:app/features/dersler/plan_deposu.dart';
import 'package:app/features/odak/odak_ekrani.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'yardimci.dart';

Future<void> _bekle(WidgetTester tester) async {
  // Sayfa geçişi (Android varsayılanı) 800 ms sürebilir.
  for (var i = 0; i < 12; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  testWidgets('Odak: sıradaki video başlar, odak ekranı açılır, Durdur kapatır',
      (tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final depo = await doluDepo(tester);
    final ilk = depo.siradakiKonu()!;

    await tester.pumpWidget(
      DepoKapsami(
        deposu: depo,
        child: const MaterialApp(home: OdakEkrani()),
      ),
    );
    await _bekle(tester);

    expect(find.text('SIRADAKİ VİDEO'), findsOneWidget);
    expect(find.byKey(const ValueKey('odak_siradaki_ad')), findsOneWidget);
    expect(find.text(ilk.ad), findsWidgets);
    // Canlısı olmayan derslere canlı atanır.
    expect(depo.dersCanlisi(depo.tumDersler.first.id), isNotNull);

    await tester.tap(find.byKey(const ValueKey('odak_baslat')));
    await _bekle(tester);
    expect(depo.kronometre?.konuId, ilk.id);
    expect(find.byKey(const ValueKey('odak_saat')), findsOneWidget);
    expect(find.byKey(const ValueKey('odak_durdur')), findsOneWidget);

    // Küçült: sekmeye döner, çalışan sayaç şeridi görünür.
    await tester.tap(find.byKey(const ValueKey('odak_kucult')));
    await _bekle(tester);
    expect(find.byKey(const ValueKey('odak_calisan')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('odak_calisan')));
    await _bekle(tester);
    await tester.tap(find.byKey(const ValueKey('odak_bitti')));
    await _bekle(tester);
    expect(depo.kronometre, isNull);
    expect(depo.konuCalisildi(ilk.id), isTrue);
    expect(find.byKey(const ValueKey('odak_saat')), findsNothing);
    expect(depo.siradakiKonu()!.id, isNot(ilk.id));

    // İstatistik bölümü açılır.
    await tester.tap(find.text('İstatistik'));
    await _bekle(tester);
    expect(find.text('Bu haftanın akvaryumu'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('odak_test_gorunumu')));
    await _bekle(tester);
    expect(find.textContaining('Test görünümü: 40 canlı'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await _bekle(tester);
  });
}
