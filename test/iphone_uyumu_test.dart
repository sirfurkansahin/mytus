// iPhone düzeltmeleri (2 Ocak 2027): üst ve alt kenar payı, gizli sekmede duran
// canlandırma ve giriş sayfasının iPhone ayarları.

import 'dart:io';

import 'package:app/features/odak/akvaryum.dart';
import 'package:app/features/odak/canli_gorunumu.dart';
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
    expect(tester.getCenter(menu).dy, lessThan(874 - 34));

    await tester.tap(find.byTooltip('Ayarlar'));
    await tester.pumpAndSettle();
    expect(tester.getRect(find.byType(BackButton)).top, greaterThanOrEqualTo(62));

    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('Odak sekmesinden çıkınca akvaryum çizilmez, dönünce yeniden yüzer',
      (tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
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
    // Akvaryumdaki canlının 1 saniyede aldığı yol (sekme gizliyken de ölçülür).
    Future<double> yol() async {
      final canli = find.descendant(
        of: find.byType(Akvaryum, skipOffstage: false),
        matching: find.byType(CanliResmi, skipOffstage: false),
        skipOffstage: false,
      );
      final once = tester.getTopLeft(canli).dx;
      await tester.pump(const Duration(seconds: 1));
      return (tester.getTopLeft(canli).dx - once).abs();
    }

    await tester.tap(sekme('Odak'));
    await _bekle(tester);
    await tester.tap(find.text('İstatistik'));
    await _bekle(tester);
    expect(await yol(), greaterThan(1));

    await tester.tap(sekme('Bugün'));
    await _bekle(tester);
    expect(await yol(), 0);
    expect(tester.binding.hasScheduledFrame, isFalse);

    await tester.tap(sekme('Odak'));
    await _bekle(tester);
    expect(await yol(), greaterThan(1));

    await tester.pumpWidget(const SizedBox.shrink());
  });

  test('Giriş sayfası iPhone ayarlarını taşır', () {
    final html = File('web/index.html').readAsStringSync();
    // Ekranın tamamını kaplama yalnız iPhone/iPad'de açılır; Android değişmez.
    expect(
      html,
      contains('<meta name="viewport" content="width=device-width, initial-scale=1.0">'),
    );
    expect(html, contains("', viewport-fit=cover'"));
    final cubuk = RegExp(
      'name="apple-mobile-web-app-status-bar-style" content="([^"]*)"',
    ).firstMatch(html);
    expect(cubuk?.group(1), 'default');
    // Yükleme yazısı uygulamanın ilk çizimini bekler.
    expect(html, contains("'flutter-first-frame'"));
    // Kaymış kalan sayfa yerine alınır; çizim bağlantısı kopunca yeniden çizilir.
    expect(html, contains('window.scrollTo(0, 0)'));
    expect(html, contains("'webglcontextlost'"));
    // Bağlantı tam açılışta koparsa sayfa kendini en çok 2 kez yeniler.
    expect(html, contains('if (kez >= 2) return;'));
    expect(html, contains('location.reload(); }, 2000)'));
  });
}
