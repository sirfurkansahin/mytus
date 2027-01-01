// SpeeTUS video konuları ↔ SpeeTUS kitap bölümleri (1 Ocak 2027 kararları):
// bölüm tüm videoları bitince işaretlenir, belirsiz 3 video en yakın bölüme
// bağlıdır, kitap yoksa eklendiği an işaretlenir, önceden bitenler sayılır.

import 'dart:convert';

import 'package:app/core/veri_kaydi.dart';
import 'package:app/features/dersler/hazir_dersler.dart';
import 'package:app/features/dersler/modeller.dart';
import 'package:app/features/dersler/plan_deposu.dart';
import 'package:app/features/kutuphane/hazir_klasorler.dart';
import 'package:app/features/kutuphane/modeller.dart';
import 'package:app/features/kutuphane/speetus_eslesme.dart';
import 'package:flutter_test/flutter_test.dart';

Future<PlanDeposu> _doluDepo([BellekKaydi? kayit]) async {
  final d = PlanDeposu(kayit: kayit ?? BellekKaydi(), kayitGecikmesi: Duration.zero);
  await d.yukle();
  await d.karsilamayiTamamla(
    sinavTarihi: DateTime(2030, 4, 1),
    secilenDersler: speetusDersler,
  );
  return d;
}

KitapBolumu _bolum(PlanDeposu d, String bolumId) {
  final kitap = d.kitaplar.firstWhere((k) => k.id == speetusKitapId(bolumId));
  return kitap.bolumler.firstWhere((b) => b.id == bolumId);
}

List<Konu> _bolumunKonulari(PlanDeposu d, String bolumId) => [
      for (final k in d.siraliKonular)
        if (speetusBolumId(k.ad) == bolumId) k,
    ];

void main() {
  final bugun = DateTime(2027, 1, 4);

  group('eşleşme verisi', () {
    test('266 SpeeTUS videosunun hepsi var olan bir bölüme bağlı', () {
      final bolumIdleri = {
        for (final k in speetusHazirKitaplariUret())
          for (final b in k.bolumler) b.id,
      };
      var sayi = 0;
      for (final h in speetusDersler) {
        for (final ad in h.konular) {
          final b = speetusBolumId(ad);
          expect(b, isNotNull, reason: ad);
          expect(bolumIdleri, contains(b), reason: ad);
          sayi++;
        }
      }
      expect(sayi, 266);
    });

    test('belirsiz ve adı farklı videolar kararlaştırılan bölümde', () {
      expect(
        speetusBolumId('Anatomi · 01 - Duyu Organları Kulak (00:40:00)'),
        'k_speetus_01_anatomi_b_9',
      );
      expect(
        speetusBolumId('Anatomi · 01 - Duyu Organları Göz (00:40:00)'),
        'k_speetus_01_anatomi_b_9',
      );
      expect(
        speetusBolumId(
          'Dahiliye / Pediatri · 01 - Sıvı Elektrolit Dengesi ve Asit Baz Bozuklukları (01:00:00)',
        ),
        'k_speetus_07_dahiliye_b_3',
      );
      expect(
        speetusBolumId('Fizyoloji · 01 - Hücre Histolojisi ve Fizyolojisi (00:55:01 • Temel Seviye)'),
        'k_speetus_02_fizyoloji_b_1',
      );
      expect(speetusBolumId('Kendi konum'), isNull);
    });
  });

  group('bölüm işaretleme', () {
    test('bölüm yalnız tüm videoları bitince işaretlenir', () async {
      final d = await _doluDepo();
      await d.hazirKlasorYukle('speetus_5_baski');
      // Birden çok videosu olan bir bölüm bul.
      final gruplar = <String, List<Konu>>{};
      for (final k in d.siraliKonular) {
        final b = speetusBolumId(k.ad);
        if (b != null) (gruplar[b] ??= []).add(k);
      }
      final bolumId = gruplar.entries.firstWhere((e) => e.value.length > 1).key;
      final konular = gruplar[bolumId]!;
      for (final k in konular.take(konular.length - 1)) {
        expect(d.konuCalistimIsaretle(k.id, bugun), isTrue);
      }
      expect(_bolum(d, bolumId).tamamlandi, isFalse);
      expect(d.konuCalistimIsaretle(konular.last.id, bugun), isTrue);
      expect(_bolum(d, bolumId).tamamlandi, isTrue);
      expect(_bolum(d, bolumId).tamamlanmaTarihi, isNotNull);
    });

    test('Odak ile bitirilen video bölümü işaretler', () async {
      final d = await _doluDepo();
      await d.hazirKlasorYukle('speetus_5_baski');
      final ilk = d.siradakiKonu()!;
      final bolumId = speetusBolumId(ilk.ad)!;
      final t0 = DateTime(2027, 1, 4, 10).millisecondsSinceEpoch;
      for (final k in _bolumunKonulari(d, bolumId)) {
        d.odakBaslat(k.id, t0);
        d.odakDurdur(t0 + 60 * 1000, bitti: true);
      }
      expect(_bolum(d, bolumId).tamamlandi, isTrue);
    });

    test('kitap yokken bir şey olmaz, eklenince bitmiş bölümler işaretlenir', () async {
      final d = await _doluDepo();
      expect(d.kitaplar, isEmpty);
      final bolumId = speetusBolumId(d.siradakiKonu()!.ad)!;
      for (final k in _bolumunKonulari(d, bolumId)) {
        d.konuCalistimIsaretle(k.id, bugun);
      }
      expect(d.kitaplar, isEmpty);
      await d.hazirKlasorYukle('speetus_5_baski');
      expect(_bolum(d, bolumId).tamamlandi, isTrue);
      // Videosu bitmemiş bölümler işaretlenmez.
      final digerleri = d.kitaplar
          .expand((k) => k.bolumler)
          .where((b) => b.id != bolumId && b.tamamlandi);
      expect(digerleri, isEmpty);
    });

    test('önceden bitti sayılan videolar bölümü tamamlar', () async {
      final d = await _doluDepo();
      await d.hazirKlasorYukle('speetus_5_baski');
      final bolumId = speetusBolumId(d.siradakiKonu()!.ad)!;
      final son = _bolumunKonulari(d, bolumId).last;
      d.oncedenBitenleriAyarla(son.id);
      expect(_bolum(d, bolumId).tamamlandi, isTrue);
      // Puan eklenmez.
      expect(d.haftalikGrupPuani(bugun), 0);
    });

    test('elle kaldırılan işaret, ilgisiz bir video bitince geri gelmez', () async {
      final d = await _doluDepo();
      await d.hazirKlasorYukle('speetus_5_baski');
      final konular = d.siraliKonular;
      final bolumId = speetusBolumId(konular.first.ad)!;
      for (final k in _bolumunKonulari(d, bolumId)) {
        d.konuCalistimIsaretle(k.id, bugun);
      }
      await d.kitapBolumDurumuDegistir(speetusKitapId(bolumId), bolumId, false);
      final baska = konular.firstWhere((k) => speetusBolumId(k.ad) != bolumId);
      d.konuCalistimIsaretle(baska.id, bugun);
      expect(_bolum(d, bolumId).tamamlandi, isFalse);
    });
  });

  group('açılış taraması', () {
    test('eski kayıtta önceden bitenlerin bölümleri açılışta işaretlenir', () async {
      final kayit = BellekKaydi();
      final d = await _doluDepo(kayit);
      await d.hazirKlasorYukle('speetus_5_baski');
      final bolumId = speetusBolumId(d.siradakiKonu()!.ad)!;
      final son = _bolumunKonulari(d, bolumId).last;
      final sira = d.siraliKonular;
      // Eski sürümün kaydı: önceden bitti işaretli, bölüm işaretsiz.
      final veri = d.toJson();
      veri['konular'] = [
        for (var i = 0; i < sira.length; i++)
          sira[i].kopya(oncedenBitti: i <= sira.indexOf(son)).toJson(),
      ];
      await kayit.yaz(jsonEncode(veri));
      final yeni = PlanDeposu(kayit: kayit, kayitGecikmesi: Duration.zero);
      await yeni.yukle();
      expect(_bolum(yeni, bolumId).tamamlandi, isTrue);
      await yeni.hemenKaydet();
      expect(kayit.icerik, contains('"tamamlandi":true'));
    });

    test('işaretlenecek bölüm yoksa açılışta veri değişmez', () async {
      final kayit = BellekKaydi();
      final d = await _doluDepo(kayit);
      await d.hazirKlasorYukle('speetus_5_baski');
      await d.hemenKaydet();
      final once = kayit.icerik;
      final yeni = PlanDeposu(kayit: kayit, kayitGecikmesi: Duration.zero);
      await yeni.yukle();
      expect(kayit.icerik, once);
      expect(yeni.kitaplar.expand((k) => k.bolumler).where((b) => b.tamamlandi), isEmpty);
    });
  });
}
