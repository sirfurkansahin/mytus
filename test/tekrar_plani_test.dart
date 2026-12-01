// Tekrar planı isteğe bağlı (1 Aralık 2026 kullanıcı kararı): Ayarlar'da genel
// anahtar + konu konu anahtar. Kapatınca tekrarlar hiçbir yerde görünmez,
// yapılmış tekrar kayıtları silinmez; açınca plan kaldığı yerden döner.

import 'dart:convert';

import 'package:app/core/tarih.dart';
import 'package:app/core/veri_kaydi.dart';
import 'package:app/features/dersler/konu_ekrani.dart';
import 'package:app/features/dersler/modeller.dart';
import 'package:app/features/dersler/plan_deposu.dart';
import 'package:app/features/senkronizasyon/bolum_ayirici.dart';
import 'package:app/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'yardimci.dart';

/// Sınavı 300 gün sonra olan, iki konusu 5 gün önce çalışılmış bir depo.
Future<({PlanDeposu depo, BellekKaydi kayit, Konu a, Konu b, DateTime bugun})>
    _hazirla() async {
  final bugun = gunBasi(DateTime.now());
  final kayit = BellekKaydi();
  final depo = PlanDeposu(kayit: kayit, kayitGecikmesi: Duration.zero);
  await depo.yukle();
  await depo.karsilamayiTamamla(
    sinavTarihi: gunEkle(bugun, 300),
    secilenDersler: const [HazirDers('Patoloji', DersGrubu.temel)],
    mufredatTuru: MufredatTuru.klasik,
  );
  final dersId = depo.tumDersler.first.id;
  final a = depo.konuEkle(dersId, 'Konu A')!;
  final b = depo.konuEkle(dersId, 'Konu B')!;
  final besGunOnce = gunEkle(bugun, -5);
  for (final k in [a, b]) {
    final c = depo.calismaEkle(k.id, besGunOnce)!;
    expect(depo.calistim(c.id, besGunOnce), isTrue);
  }
  return (depo: depo, kayit: kayit, a: a, b: b, bugun: bugun);
}

Set<int> _konulari(PlanDeposu depo, DateTime bugun) =>
    {for (final t in depo.tekrarlar(bugun)) t.konuId};

void main() {
  test('başta açık: iki konunun da tekrarları var', () async {
    final h = await _hazirla();
    expect(h.depo.tekrarPlaniAcik, isTrue);
    expect(h.depo.tekrarPlaniVar(h.a.id), isTrue);
    expect(_konulari(h.depo, h.bugun), {h.a.id, h.b.id});
  });

  test('genel anahtar kapanınca tekrar yok; kayıtlar silinmez, açınca döner',
      () async {
    final h = await _hazirla();
    final r1 = h.depo
        .tekrarlar(h.bugun)
        .firstWhere((t) => t.konuId == h.a.id && t.no == 1);
    expect(h.depo.tekrarYapildi(r1.calismaId, 1, h.bugun), isTrue);

    h.depo.tekrarPlaniAyarla(false);
    expect(h.depo.tekrarlar(h.bugun), isEmpty);
    expect(h.depo.telafiPlani(h.bugun).ekErtelemeler, isEmpty);
    // Kapalıyken tekrar işaretlenemez.
    expect(h.depo.tekrarYapildi(r1.calismaId, 2, h.bugun), isFalse);

    h.depo.tekrarPlaniAyarla(true);
    final geri = h.depo
        .tekrarlar(h.bugun)
        .firstWhere((t) => t.calismaId == r1.calismaId && t.no == 1);
    expect(geri.yapildi, isTrue, reason: 'yapılmış tekrar kaydı silinmemeli');
  });

  test('konu anahtarı yalnız o konunun tekrarlarını gizler', () async {
    final h = await _hazirla();
    expect(h.depo.konuTekrarPlaniAyarla(h.a.id, false), isTrue);
    expect(h.depo.tekrarPlaniVar(h.a.id), isFalse);
    expect(_konulari(h.depo, h.bugun), {h.b.id});

    h.depo.konuTekrarPlaniAyarla(h.a.id, true);
    expect(_konulari(h.depo, h.bugun), {h.a.id, h.b.id});
  });

  test('telafi planı: konusu kapalı çalışmanın gecikmesi taşınır, tekrarı taşınmaz',
      () async {
    final h = await _hazirla();
    final dun = gunEkle(h.bugun, -1);
    final planli = h.depo.calismaEkle(h.a.id, dun)!; // yapılmamış, gecikmiş
    h.depo.konuTekrarPlaniAyarla(h.a.id, false);

    final plan = h.depo.telafiPlani(h.bugun);
    expect(plan.yeniGunler.keys, contains(planli.id));
    final konuAcalismalari = {
      for (final c in h.depo.calismalarKonu(h.a.id)) c.id,
    };
    expect(
      plan.ekErtelemeler.keys.where(konuAcalismalari.contains),
      isEmpty,
    );
  });

  test('ayarlar kayda yazılır ve yeniden açılınca korunur; eski biçim değişmez',
      () async {
    final h = await _hazirla();
    await h.depo.hemenKaydet();
    // Konu anahtarı açıkken kayıttaki konu biçimi eskisiyle aynı.
    var veri = jsonDecode(h.kayit.icerik!) as Map<String, dynamic>;
    expect((veri['konular'] as List).first, isNot(contains('tekrarKapali')));

    h.depo.konuTekrarPlaniAyarla(h.a.id, false);
    h.depo.tekrarPlaniAyarla(false);
    await h.depo.hemenKaydet();
    veri = jsonDecode(h.kayit.icerik!) as Map<String, dynamic>;
    expect(veri['tekrarPlaniAcik'], isFalse);

    final yeniden = PlanDeposu(kayit: h.kayit, kayitGecikmesi: Duration.zero);
    await yeniden.yukle();
    expect(yeniden.tekrarPlaniAcik, isFalse);
    expect(yeniden.konuBul(h.a.id)!.tekrarKapali, isTrue);
    expect(yeniden.konuBul(h.b.id)!.tekrarKapali, isFalse);

    // Genel anahtar hesap ayarlarıyla, konu anahtarı planla eşitlenir.
    final bolumler = BolumAyirici.ayir(veri).bolumler;
    expect(bolumler['ayarlar'], contains('"tekrarPlaniAcik":false'));
    expect(bolumler['plan'], contains('"tekrarKapali":true'));
  });

  testWidgets('Ayarlar ve konu ekranındaki anahtarlar çalışır', (tester) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final h = (await tester.runAsync(_hazirla))!;

    await tester.pumpWidget(
      MaterialApp(
        home: DepoKapsami(
          deposu: h.depo,
          child: KonuEkrani(konuId: h.a.id),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final konuAnahtari = find.byKey(const ValueKey('konu_tekrar_plani'));
    expect(konuAnahtari, findsOneWidget);
    await tester.tap(konuAnahtari);
    await tester.pumpAndSettle();
    expect(h.depo.tekrarPlaniVar(h.a.id), isFalse);
    expect(find.text('Tekrar planı kapalı.'), findsWidgets);

    await tester.pumpWidget(MyTusApp(deposu: h.depo, ftNative: SahteNative()));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Ayarlar'));
    await tester.pumpAndSettle();
    final genelAnahtar = find.byKey(const ValueKey('ayar_tekrar_plani'));
    await tester.scrollUntilVisible(genelAnahtar, 200);
    await tester.pumpAndSettle();
    await tester.tap(genelAnahtar);
    await tester.pumpAndSettle();
    expect(h.depo.tekrarPlaniAcik, isFalse);
    expect(h.depo.tekrarlar(h.bugun), isEmpty);

    // Genel anahtar kapalıyken konu anahtarı dokunulmaz (Ayarlar'a yönlendirir).
    await tester.pumpWidget(
      MaterialApp(
        home: DepoKapsami(
          deposu: h.depo,
          child: KonuEkrani(konuId: h.b.id),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Ayarlar\'dan tümüyle kapalı'), findsOneWidget);
    final anahtar = tester.widget<SwitchListTile>(
      find.byKey(const ValueKey('konu_tekrar_plani')),
    );
    expect(anahtar.onChanged, isNull);

    await tester.pumpWidget(const SizedBox.shrink());
  });
}
