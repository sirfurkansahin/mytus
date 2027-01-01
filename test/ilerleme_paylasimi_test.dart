// İlerleme paylaşımı (1 Ocak 2027 kullanıcı kararı: "Paylaşım kodu").

import 'dart:convert';

import 'package:app/core/veri_kaydi.dart';
import 'package:app/features/dersler/hazir_dersler.dart';
import 'package:app/features/dersler/plan_deposu.dart';
import 'package:app/features/paylasim/ilerleme_ozeti.dart';
import 'package:app/features/paylasim/ilerleme_paylasimi.dart';
import 'package:app/features/senkronizasyon/bolum_ayirici.dart';
import 'package:flutter_test/flutter_test.dart';

Future<PlanDeposu> _doluDepo([BellekKaydi? kayit]) async {
  final d =
      PlanDeposu(kayit: kayit ?? BellekKaydi(), kayitGecikmesi: Duration.zero);
  await d.yukle();
  await d.karsilamayiTamamla(
    sinavTarihi: DateTime(2030, 4, 1),
    secilenDersler: hazirDersler,
  );
  return d;
}

void main() {
  group('paylaşım kodu', () {
    test('varsayılan kapalı; açınca 32 karakterlik kod üretilir ve korunur',
        () async {
      final kayit = BellekKaydi();
      final depo = await _doluDepo(kayit);
      expect(depo.ilerlemePaylasimKodu, isNull);

      depo.ilerlemePaylasiminiAc();
      final kod = depo.ilerlemePaylasimKodu!;
      expect(RegExp(r'^[a-z0-9]{32}$').hasMatch(kod), isTrue);
      // İkinci açış kodu değiştirmez.
      depo.ilerlemePaylasiminiAc();
      expect(depo.ilerlemePaylasimKodu, kod);

      await depo.hemenKaydet();
      expect((jsonDecode(kayit.icerik!) as Map)['ilerlemePaylasimKodu'], kod);
      final yeniden = PlanDeposu(kayit: kayit, kayitGecikmesi: Duration.zero);
      await yeniden.yukle();
      expect(yeniden.ilerlemePaylasimKodu, kod);

      depo.ilerlemePaylasiminiKapat();
      expect(depo.ilerlemePaylasimKodu, isNull);
    });

    test('kod hesapla eşitlenen ayarlar bölümüne girer', () async {
      final depo = await _doluDepo();
      depo.ilerlemePaylasiminiAc();
      final bolumler =
          BolumAyirici.ayir(Map<String, dynamic>.from(depo.toJson())).bolumler;
      expect(
        (jsonDecode(bolumler['ayarlar']!) as Map)['ilerlemePaylasimKodu'],
        depo.ilerlemePaylasimKodu,
      );
    });
  });

  group('özet', () {
    test('biten konular ve sayılar doğru, not girmez', () async {
      final depo = await _doluDepo();
      final liste = depo.siraliKonular;
      depo.notYaz(liste[0].id, 'GİZLİ NOT');
      depo.oncedenBitenleriAyarla(liste[2].id);
      final ozet = ilerlemeOzeti(depo);
      expect(ozet['bitenKonu'], 3);
      expect(ozet['toplamKonu'], liste.length);
      expect(ozet['siradaki'], liste[3].ad);
      final ilkDers = (ozet['dersler'] as List).first as Map;
      final bitenler = ilkDers['bitenler'] as List;
      expect((bitenler.first as Map)['ad'], liste[0].ad);
      expect((bitenler.first as Map)['tarih'], isNull);
      expect(jsonEncode(ozet).contains('GİZLİ NOT'), isFalse);
    });
  });

  group('gönderim', () {
    test('oturum yoksa yazmaz; açınca yazar, değişmeyince tekrar yazmaz, '
        'kapatınca siler', () async {
      final depo = await _doluDepo();
      final hedef = SahteIlerlemeHedefi();
      String? uid;
      final paylasim = IlerlemePaylasimi(
        depo: depo,
        hedef: hedef,
        aktifUid: () => uid,
        gecikme: Duration.zero,
      );

      depo.ilerlemePaylasiminiAc();
      final kod = depo.ilerlemePaylasimKodu!;
      await paylasim.simdiGonder();
      expect(hedef.kayitlar, isEmpty);

      uid = 'u1';
      await paylasim.simdiGonder();
      expect(hedef.kayitlar[kod]?.uid, 'u1');
      expect(hedef.yazmaSayisi, 1);

      await paylasim.simdiGonder();
      expect(hedef.yazmaSayisi, 1);

      depo.oncedenBitenleriAyarla(depo.siraliKonular[0].id);
      await paylasim.simdiGonder();
      expect(hedef.yazmaSayisi, 2);
      final veri = jsonDecode(hedef.kayitlar[kod]!.veri) as Map;
      expect(veri['bitenKonu'], 1);

      depo.ilerlemePaylasiminiKapat();
      await paylasim.simdiGonder();
      expect(hedef.kayitlar, isEmpty);
    });

    test('bağlantı yoksa sonraki denemede gönderir', () async {
      final depo = await _doluDepo();
      final hedef = SahteIlerlemeHedefi()..hataVer = true;
      final paylasim = IlerlemePaylasimi(
        depo: depo,
        hedef: hedef,
        aktifUid: () => 'u1',
        gecikme: Duration.zero,
      );
      depo.ilerlemePaylasiminiAc();
      await paylasim.simdiGonder();
      expect(hedef.kayitlar, isEmpty);
      hedef.hataVer = false;
      await paylasim.simdiGonder();
      expect(hedef.kayitlar.length, 1);
    });
  });
}
