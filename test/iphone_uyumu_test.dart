// iPhone düzeltmeleri (2 Ocak 2027): üst ve alt kenar payı, gizli sekmede duran
// canlandırma, öne gelince yeniden çizim ve giriş sayfasının iPhone ayarları.

import 'dart:io';

import 'package:app/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'yardimci.dart';

Future<void> _bekle(WidgetTester tester) async {
  for (var i = 0; i < 12; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// iPhone 17 ekranı: üstte 62, altta 34 nokta sistem payı.
void _iphoneEkrani(WidgetTester tester) {
  tester.view.devicePixelRatio = 3;
  tester.view.physicalSize = const Size(402 * 3, 874 * 3);
  const pay = FakeViewPadding(top: 62 * 3, bottom: 34 * 3);
  tester.view.padding = pay;
  tester.view.viewPadding = pay;
  addTearDown(tester.view.reset);
}

void main() {
  testWidgets('Çentikli telefonda düğmeler saatin ve alt çizginin altında kalmaz',
      (tester) async {
    _iphoneEkrani(tester);
    final depo = await doluDepo(tester);
    await tester.pumpWidget(MyTusApp(deposu: depo, ftNative: SahteNative()));
    await tester.pumpAndSettle();

    expect(tester.getRect(find.byTooltip('Ayarlar')).top, greaterThanOrEqualTo(62));
    final menu = find.descendant(
      of: find.byType(NavigationBar),
      matching: find.text('Dersler'),
    );
    expect(tester.getRect(menu).bottom, lessThanOrEqualTo(874 - 34));

    await tester.tap(find.byTooltip('Ayarlar'));
    await tester.pumpAndSettle();
    expect(tester.getRect(find.byType(BackButton)).top, greaterThanOrEqualTo(62));

    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('Odak sekmesinden çıkınca akvaryum çizilmez, dönünce yeniden yüzer',
      (tester) async {
    _iphoneEkrani(tester);
    final depo = await doluDepo(tester);
    final simdi = DateTime.now().millisecondsSinceEpoch;
    depo.odakBaslat(depo.siradakiKonu()!.id, simdi - 600000);
    depo.odakDurdur(simdi);
    await tester.pumpWidget(MyTusApp(deposu: depo, ftNative: SahteNative()));
    await _bekle(tester);

    Finder sekme(String ad) => find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text(ad),
        );
    await tester.tap(sekme('Odak'));
    await _bekle(tester);
    await tester.tap(find.text('İstatistik'));
    await _bekle(tester);
    expect(tester.binding.transientCallbackCount, greaterThan(0));

    await tester.tap(sekme('Bugün'));
    await _bekle(tester);
    expect(tester.binding.transientCallbackCount, 0);
    expect(tester.binding.hasScheduledFrame, isFalse);

    await tester.tap(sekme('Odak'));
    await _bekle(tester);
    expect(tester.binding.transientCallbackCount, greaterThan(0));

    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('Uygulama öne gelince ekran yeniden çizilir', (tester) async {
    final depo = await doluDepo(tester);
    await tester.pumpWidget(MyTusApp(deposu: depo, ftNative: SahteNative()));
    await tester.pumpAndSettle();
    expect(tester.binding.hasScheduledFrame, isFalse);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    // Süre ilerleyince (kare çizilmeden) yeni kare istenmiş olmalı.
    await tester.binding.delayed(const Duration(milliseconds: 600));
    expect(tester.binding.hasScheduledFrame, isTrue);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpWidget(const SizedBox.shrink());
  });

  test('Giriş sayfası iPhone ayarlarını taşır', () {
    final html = File('web/index.html').readAsStringSync();
    final gorunum =
        RegExp('<meta name="viewport" content="([^"]*)">').firstMatch(html);
    expect(gorunum?.group(1), contains('viewport-fit=cover'));
    final cubuk = RegExp(
      'name="apple-mobile-web-app-status-bar-style" content="([^"]*)"',
    ).firstMatch(html);
    expect(cubuk?.group(1), 'default');
    // Yükleme yazısı uygulamanın ilk çizimini bekler.
    expect(html, contains("'flutter-first-frame'"));
  });
}
