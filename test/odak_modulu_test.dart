// Odak modülü (1 Ocak 2027): serbest sayaç, canlı ataması, önceden bitenler,
// kayıt biçimi ve canlı çizimleri.

import 'dart:convert';
import 'dart:math' as math;

import 'package:app/core/veri_kaydi.dart';
import 'package:app/features/dersler/hazir_dersler.dart';
import 'package:app/features/dersler/plan_deposu.dart';
import 'package:app/features/odak/canli_cizimleri.dart';
import 'package:app/features/odak/canli_turleri.dart';
import 'package:app/features/odak/odak_kronometre.dart';
import 'package:app/features/odak/sahne.dart';
import 'package:app/features/senkronizasyon/bolum_ayirici.dart';
import 'package:flutter_test/flutter_test.dart';

Future<PlanDeposu> _doluDepo([BellekKaydi? kayit]) async {
  final d = PlanDeposu(kayit: kayit ?? BellekKaydi(), kayitGecikmesi: Duration.zero);
  await d.yukle();
  await d.karsilamayiTamamla(
    sinavTarihi: DateTime(2030, 4, 1),
    secilenDersler: hazirDersler,
  );
  return d;
}

void main() {
  final t0 = DateTime(2027, 1, 4, 10).millisecondsSinceEpoch; // Pazartesi

  group('serbest sayaç', () {
    test('Durdur süreyi konuya yazar, konu çalışılmış sayılmaz', () async {
      final d = await _doluDepo();
      final konu = d.siradakiKonu()!;
      expect(d.odakBaslat(konu.id, t0), isTrue);
      expect(d.kronometre?.konuId, konu.id);
      final kayit = d.odakDurdur(t0 + 90 * 1000)!;
      expect(kayit.saniye, 90);
      expect(kayit.dakika, 2);
      expect(kayit.konuId, konu.id);
      expect(d.kronometre, isNull);
      expect(d.konuCalisildi(konu.id), isFalse);
      // Odak süresi puana çevrilmez (Seçenek C).
      expect(d.haftalikGrupPuani(DateTime.fromMillisecondsSinceEpoch(t0)), 0);
    });

    test('Bitti konuyu Çalıştım yapar (10 puan)', () async {
      final d = await _doluDepo();
      final konu = d.siradakiKonu()!;
      d.odakBaslat(konu.id, t0);
      d.odakDurdur(t0 + 60 * 1000, bitti: true);
      expect(d.konuCalisildi(konu.id), isTrue);
      expect(d.haftalikGrupPuani(DateTime.fromMillisecondsSinceEpoch(t0)), 10);
      expect(d.siradakiKonu()!.id, isNot(konu.id));
    });

    test('Sıradaki derse geç: eski konu biter, saat durmaz', () async {
      final d = await _doluDepo();
      final ilk = d.siradakiKonu()!;
      d.odakBaslat(ilk.id, t0);
      final sonraki = d.odakSiradakineGec(t0 + 600 * 1000)!;
      expect(d.konuCalisildi(ilk.id), isTrue);
      expect(d.kronometre!.konuId, sonraki.id);
      expect(d.kronometre!.ilkBaslangicMs, t0);
      expect(d.kronometre!.toplamSaniye(t0 + 900 * 1000), 900);
      final kayit = d.odakDurdur(t0 + 900 * 1000)!;
      expect(kayit.konuId, sonraki.id);
      expect(kayit.saniye, 300);
      expect(d.odaklar.length, 2);
    });

    test('başka konu başlatınca çalışan durur ve süresi yazılır', () async {
      final d = await _doluDepo();
      final konular = d.siraliKonular;
      d.odakBaslat(konular[0].id, t0);
      d.odakBaslat(konular[3].id, t0 + 120 * 1000);
      expect(d.kronometre!.konuId, konular[3].id);
      expect(d.odaklar.single.konuId, konular[0].id);
      expect(d.odaklar.single.saniye, 120);
    });

    test('konu silinince sayaç kaydedilmeden kapanır', () async {
      final d = await _doluDepo();
      final konu = d.siradakiKonu()!;
      d.odakBaslat(konu.id, t0);
      d.konuSil(konu.id);
      expect(d.kronometre, isNull);
    });
  });

  group('önceden bitenler', () {
    test('son seçilen dahil öncekiler bitti; puan ve tekrar yok', () async {
      final d = await _doluDepo();
      final liste = d.siraliKonular;
      final sayi = d.oncedenBitenleriAyarla(liste[58].id);
      expect(sayi, 59);
      expect(d.konuCalisildi(liste[0].id), isTrue);
      expect(d.konuCalisildi(liste[58].id), isTrue);
      expect(d.konuCalisildi(liste[59].id), isFalse);
      expect(d.siradakiKonu()!.id, liste[59].id);
      expect(d.haftalikGrupPuani(DateTime.now()), 0);
      expect(d.tumCalismalar(), isEmpty);
      expect(d.tekrarlar(DateTime.now()), isEmpty);
      // Geri seçmek sonrakilerin işaretini kaldırır.
      expect(d.oncedenBitenleriAyarla(liste[2].id), 3);
      expect(d.konuCalisildi(liste[3].id), isFalse);
      expect(d.oncedenBitenleriAyarla(null), 0);
      expect(d.konuCalisildi(liste[0].id), isFalse);
    });
  });

  group('canlılar', () {
    test('40 tür, 4 aşama, anahtarlar benzersiz', () {
      expect(canliTurleri.length, 40);
      expect(canliTurleri.map((t) => t.anahtar).toSet().length, 40);
      for (final t in canliTurleri) {
        expect(t.asamalar.length, 4, reason: t.anahtar);
        expect(
          canliKategorileri.any((k) => k.anahtar == t.kategori),
          isTrue,
          reason: t.anahtar,
        );
        for (final s in t.asamalar) {
          expect('<g'.allMatches(s).length, '</g>'.allMatches(s).length,
              reason: t.anahtar);
        }
      }
    });

    test('derslere farklı canlılar dağıtılır, elle değiştirilebilir', () async {
      final d = await _doluDepo();
      expect(d.dersCanlilariniDagit(math.Random(1)), isTrue);
      final atananlar = [for (final ders in d.tumDersler) d.dersCanlisi(ders.id)];
      expect(atananlar.every((a) => a != null), isTrue);
      expect(atananlar.toSet().length, d.tumDersler.length);
      expect(d.dersCanlilariniDagit(), isFalse);
      final ilk = d.tumDersler.first.id;
      d.dersCanlisiAta(ilk, 'yunus');
      expect(d.dersCanlisi(ilk), 'yunus');
    });

    test('aşamalar 5, 15 ve 25 dakikada değişir', () {
      expect(asamaNo(0), 0);
      expect(asamaNo(299), 0);
      expect(asamaNo(300), 1);
      expect(asamaNo(900), 2);
      expect(asamaNo(1500), 3);
      expect(sonrakiAsamayaDakika(240), 1);
      expect(sonrakiAsamayaDakika(1600), isNull);
    });

    test('sahne SVG metinleri üretilir', () {
      for (final m in SahneModu.values) {
        expect(odakSahnesiSvg(m), startsWith('<svg'));
        expect(akvaryumSvg(340, 166, m, 5), contains('linearGradient'));
      }
      expect(sahneModu(DateTime(2027, 1, 1, 12)), SahneModu.gunduz);
      expect(sahneModu(DateTime(2027, 1, 1, 18)), SahneModu.aksam);
      expect(sahneModu(DateTime(2027, 1, 1, 23)), SahneModu.gece);
    });
  });

  group('kayıt', () {
    test('sayaç, canlılar, önceden bitenler ve saniye kaydedilip geri yüklenir',
        () async {
      final d = await _doluDepo();
      final liste = d.siraliKonular;
      d.oncedenBitenleriAyarla(liste[1].id);
      d.dersCanlisiAta(d.tumDersler.first.id, 'palyaco');
      d.odakBaslat(liste[2].id, t0);
      d.odakSiradakineGec(t0 + 45 * 1000);
      final json = jsonEncode(d.toJson());

      final d2 = PlanDeposu(kayit: BellekKaydi(icerik: json), kayitGecikmesi: Duration.zero);
      await d2.yukle();
      expect(d2.kronometre?.konuId, d.kronometre!.konuId);
      expect(d2.kronometre?.ilkBaslangicMs, t0);
      expect(d2.dersCanlisi(d2.tumDersler.first.id), 'palyaco');
      expect(d2.konuCalisildi(liste[0].id), isTrue);
      expect(d2.konuCalisildi(liste[1].id), isTrue);
      expect(d2.odaklar.single.saniye, 45);
    });

    test('yeni alanlar buluttaki "odak" bölümüne gider', () async {
      final d = await _doluDepo();
      d.dersCanlisiAta(d.tumDersler.first.id, 'palyaco');
      d.odakBaslat(d.siradakiKonu()!.id, t0);
      final veri = jsonDecode(jsonEncode(d.toJson())) as Map<String, dynamic>;
      final odak = jsonDecode(BolumAyirici.ayir(veri).bolumler['odak']!) as Map;
      expect(odak.containsKey('kronometre'), isTrue);
      expect(odak.containsKey('odakCanlilari'), isTrue);
    });

    test('süre metinleri', () {
      expect(odakSuresiMetni(0), '0 dk');
      expect(odakSuresiMetni(40), '40 sn');
      expect(odakSuresiMetni(720), '12 dk');
      expect(odakSuresiMetni(3900), '1 sa 5 dk');
      expect(saatMetni(3725), '01:02:05');
    });
  });
}
