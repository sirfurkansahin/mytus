library;

import 'package:app/core/gizli_ozellikler.dart';
import 'package:app/core/veri_kaydi.dart';
import 'package:app/features/dersler/plan_deposu.dart';
import 'package:app/features/karsilama/karsilama_ekrani.dart';
import 'package:app/features/rehber/rehber_ekrani.dart';
import 'package:app/features/rehber/tanitim_turu_ekrani.dart';
import 'package:app/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'yardimci.dart';

void main() {
  group('Tanıtım Turu ve Kullanım Rehberi Testleri', () {
    testWidgets('TanitimTuruEkrani: slaytlar gezilir, geri gidilir ve tamamlanır',
        (tester) async {
      tester.view.physicalSize = const Size(800, 2000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      // F.T. time gizliyken onun slaytı yok; numaralar kendiliğinden kayar.
      final basliklar = [
        'Akıllı Planlama & Tekrar Sistemi (R0–R4)',
        if (ftTimeAcik) 'F.T. Time (Odak Sayacı)',
        'Deneme Analizi & Özel Defterler',
        'Sınav Provası & Stratejiler',
        'İlerleme, Çalışma Grubu & Bulut',
      ];
      expect(TanitimTuruEkrani.slaytSayisi, basliklar.length);

      await tester.pumpWidget(
        const MaterialApp(home: TanitimTuruEkrani()),
      );
      await tester.pumpAndSettle();

      expect(find.text('1. ${basliklar[0]}'), findsOneWidget);
      expect(find.text('Atla'), findsOneWidget);
      expect(find.text('İlerle'), findsOneWidget);

      // 2. slayta ilerle, geri dön
      await tester.tap(find.text('İlerle'));
      await tester.pumpAndSettle();
      expect(find.text('2. ${basliklar[1]}'), findsOneWidget);
      expect(find.text('Geri'), findsOneWidget);
      await tester.tap(find.text('Geri'));
      await tester.pumpAndSettle();
      expect(find.text('1. ${basliklar[0]}'), findsOneWidget);

      // Sona kadar ilerle
      for (var i = 1; i < basliklar.length; i++) {
        await tester.tap(find.text('İlerle'));
        await tester.pumpAndSettle();
        expect(find.text('${i + 1}. ${basliklar[i]}'), findsOneWidget);
        if (!ftTimeAcik) expect(find.textContaining('F.T. Time'), findsNothing);
      }
      expect(find.text('Anladım, Başla!'), findsOneWidget);
      expect(find.text('Atla'), findsNothing);

      // Bitir
      await tester.tap(find.text('Anladım, Başla!'));
      await tester.pumpAndSettle();

      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('RehberEkrani: SSS kategorileri ve soru-cevap akordeonu açılır',
        (tester) async {
      tester.view.physicalSize = const Size(800, 2000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        const MaterialApp(home: RehberEkrani()),
      );
      await tester.pumpAndSettle();

      expect(find.text('Kullanım Rehberi & SSS'), findsOneWidget);
      final turDugmesi =
          'Tanıtım Turunu Başlat (${TanitimTuruEkrani.slaytSayisi} Slayt)';
      expect(find.text(turDugmesi), findsOneWidget);

      // Kategoriler (F.T. time gizliyken onun bölümü yok, numaralar kayar)
      final kategoriler = [
        'Hızlı Başlangıç & Günlük Kullanım',
        'Akıllı Tekrar Motoru (R1–R4)',
        if (ftTimeAcik) 'F.T. Time (Odak Sayacı)',
        'Deneme Analizi & Özel Defterler',
        'Sınav Anı Stratejileri',
      ];
      for (var i = 0; i < kategoriler.length; i++) {
        expect(find.text('${i + 1}. ${kategoriler[i]}'), findsOneWidget);
      }
      if (!ftTimeAcik) expect(find.textContaining('F.T.'), findsNothing);
      expect(find.textContaining('Kokpit'), findsNothing);

      // Bir soruyu tıkla ve cevabı gör
      await tester.tap(find.text('R0 Akşam Tekrarı (Beyaz Sayfa) nedir?'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Günün en son çalışma bloğudur'), findsOneWidget);

      // Tanıtım turu butonuna dokun
      await tester.tap(find.text(turDugmesi));
      await tester.pumpAndSettle();
      expect(find.text('1. Akıllı Planlama & Tekrar Sistemi (R0–R4)'), findsOneWidget);

      await tester.tap(find.text('Atla'));
      await tester.pumpAndSettle();

      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('Karşılama ekranından tanıtım turu açılır', (tester) async {
      tester.view.physicalSize = const Size(800, 2000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final depo = PlanDeposu(kayit: BellekKaydi(), kayitGecikmesi: Duration.zero);
      await depo.yukle();

      await tester.pumpWidget(
        MaterialApp(
          home: DepoKapsami(deposu: depo, child: const KarsilamaEkrani()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Uygulama Nasıl Kullanılır? (Tanıtım Turu)'), findsOneWidget);
      await tester.tap(find.text('Uygulama Nasıl Kullanılır? (Tanıtım Turu)'));
      await tester.pumpAndSettle();

      expect(find.text('1. Akıllı Planlama & Tekrar Sistemi (R0–R4)'), findsOneWidget);
      await tester.tap(find.text('Atla'));
      await tester.pumpAndSettle();

      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('Bugün ekranından Rehber ikonu ve hızlı tanıtım kartı açılır',
        (tester) async {
      tester.view.physicalSize = const Size(800, 2000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final depo = await doluDepo(tester);
      await tester.pumpWidget(MyTusApp(deposu: depo));
      await tester.pumpAndSettle();

      // Hızlı rehber kartına dokun
      expect(find.text('Kullanım Rehberi & 1 Dk Tanıtım Turu'), findsOneWidget);
      await tester.tap(find.text('Kullanım Rehberi & 1 Dk Tanıtım Turu'));
      await tester.pumpAndSettle();

      expect(find.text('Kullanım Rehberi & SSS'), findsOneWidget);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      // AppBar'daki Rehber ikonuna dokun
      await tester.tap(find.byTooltip('Kullanım Rehberi & SSS'));
      await tester.pumpAndSettle();
      expect(find.text('Kullanım Rehberi & SSS'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
    });
  });
}
