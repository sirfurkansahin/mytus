// Firebase'in dosyaları geç gelirse ya da hiç gelmezse uygulama yerel veriyle
// açılır; o arada yapılan değişiklik buluttaki eski hâlin altında kalmaz.

import 'dart:async';
import 'dart:convert';

import 'package:app/core/tarih.dart';
import 'package:app/core/veri_kaydi.dart';
import 'package:app/features/auth/giris_ekrani.dart';
import 'package:app/features/auth/kimlik_servisi.dart';
import 'package:app/features/denemeler/modeller.dart';
import 'package:app/features/dersler/modeller.dart';
import 'package:app/features/dersler/plan_deposu.dart';
import 'package:app/features/karsilama/karsilama_ekrani.dart';
import 'package:app/features/paylasim/ilerleme_paylasimi.dart';
import 'package:app/features/senkronizasyon/bulut_kaynagi.dart';
import 'package:app/features/senkronizasyon/bulut_senkron_servisi.dart';
import 'package:app/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'yardimci.dart';

const _kullanici = KullaniciBilgisi(uid: 'uid_gec', eposta: 'gec@mytus.com');

/// Uygulamanın bir açılışı: verilen cihaz kaydı üstüne eşitleme ve depo kurar.
class _Acilis {
  _Acilis(BulutKaynagi bulut, this.yerel) {
    senkron = BulutSenkronServisi(
      yerelKayit: yerel,
      bulutKaynagi: bulut,
      gonderimGecikmesi: Duration.zero,
    );
    depo = PlanDeposu(kayit: senkron, kayitGecikmesi: Duration.zero);
    senkron.depoBagla(depo);
  }

  final BellekKaydi yerel;
  late final BulutSenkronServisi senkron;
  late final PlanDeposu depo;

  Iterable<String> get dersAdlari => depo.tumDersler.map((d) => d.ad);

  Object? get bekleyen {
    final metin = yerel.ekAnahtarlar[BulutSenkronServisi.durumAnahtari];
    return metin == null ? null : (jsonDecode(metin) as Map)['bekleyen'];
  }
}

/// Hesaba bağlı, planı kurulmuş ve eşitlenmiş bir telefonun kaydı.
Future<BellekKaydi> _esitlenmisTelefon(BulutKaynagi bulut) async {
  final ilk = _Acilis(bulut, BellekKaydi());
  await ilk.depo.yukle();
  await ilk.depo.karsilamayiTamamla(
    sinavTarihi: resmiSinavTarihi,
    secilenDersler: const [HazirDers('Patoloji', DersGrubu.temel)],
    mufredatTuru: MufredatTuru.klasik,
  );
  await ilk.senkron.oturumAcildi(_kullanici);
  ilk.senkron.dispose();
  return ilk.yerel;
}

void main() {
  test('Firebase gelmeden yapılan değişiklik sonraki açılışta kaybolmaz',
      () async {
    final bulut = SahteBulutKaynagi();
    final telefon = await _esitlenmisTelefon(bulut);

    // Firebase hiç gelmedi: oturum açılmadan ders eklenir, uygulama kapanır.
    final baglantisiz = _Acilis(bulut, telefon);
    await baglantisiz.depo.yukle();
    expect(baglantisiz.bekleyen, isEmpty);
    baglantisiz.depo.dersEkle('Nöbette eklenen ders');
    await baglantisiz.depo.hemenKaydet();
    expect(baglantisiz.bekleyen, contains('plan'));
    expect(baglantisiz.bekleyen, isNot(contains('denemeler')));

    // Bu sırada aynı hesabın tabletinde deneme eklenir.
    final tablet = _Acilis(bulut, BellekKaydi());
    await tablet.depo.yukle();
    await tablet.senkron.oturumAcildi(_kullanici);
    await tablet.depo.denemeEkle(
      DenemeSinavi(
        id: 'tablet_1',
        ad: 'Tablette eklenen deneme',
        tarih: DateTime(2026, 11, 20),
        temel: const DenemeOturumu(dogru: 50, yanlis: 10, bos: 40),
      ),
    );

    // Sonraki açılışta Firebase gelir: iki değişiklik de durur.
    final sonraki = _Acilis(bulut, telefon);
    await sonraki.depo.yukle();
    await sonraki.senkron.oturumAcildi(_kullanici);
    expect(sonraki.dersAdlari, contains('Nöbette eklenen ders'));
    expect(sonraki.depo.denemeler.map((d) => d.id), contains('tablet_1'));
    expect(
      bulut.kullaniciBolumleri['uid_gec']!['plan'],
      contains('Nöbette eklenen ders'),
    );
    expect(sonraki.bekleyen, isEmpty);
  });

  test('hesabı olmayan kullanıcıda işaret tutulmaz', () async {
    final misafir = _Acilis(SahteBulutKaynagi(), BellekKaydi());
    await misafir.depo.yukle();
    misafir.depo.dersEkle('Patoloji');
    await misafir.depo.hemenKaydet();
    expect(misafir.yerel.icerik, contains('Patoloji'));
    expect(misafir.bekleyen, isNull);
  });

  Finder sekme(String ad) => find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text(ad),
      );

  testWidgets('geç gelen Firebase açık ekranı bozmadan hesaba bağlanır',
      (tester) async {
    final bulut = SahteBulutKaynagi();
    final telefon = (await tester.runAsync(() => _esitlenmisTelefon(bulut)))!;
    final acilis = _Acilis(bulut, telefon);
    final baglanti = Completer<BulutServisleri?>();
    await tester.pumpWidget(
      MyTusApp(
        deposu: acilis.depo,
        ftNative: SahteNative(),
        senkronServisi: acilis.senkron,
        gecBaglanti: baglanti.future,
      ),
    );
    await tester.pumpAndSettle();

    // Firebase daha gelmedi: yerel veriyle açık, Grup ekranı çökmez.
    await tester.tap(find.text('Grup'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Buluta henüz bağlanılamadı'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(sekme('Dersler'));
    await tester.pumpAndSettle();
    acilis.depo.dersEkle('Nöbette eklenen ders');
    await tester.pumpAndSettle();
    expect(
      bulut.kullaniciBolumleri['uid_gec']!['plan'],
      isNot(contains('Nöbette eklenen ders')),
    );

    baglanti.complete(
      BulutServisleri(
        kimlik: SahteKimlikServisi(baslangicKullanicisi: _kullanici),
        ilerlemeHedefi: SahteIlerlemeHedefi(),
      ),
    );
    await tester.pumpAndSettle();

    final menu = tester.widget<NavigationBar>(find.byType(NavigationBar));
    expect(menu.selectedIndex, 1);
    expect(acilis.dersAdlari, contains('Nöbette eklenen ders'));
    expect(
      bulut.kullaniciBolumleri['uid_gec']!['plan'],
      contains('Nöbette eklenen ders'),
    );
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('geç gelen Firebase oturum bulamazsa giriş ekranına atmaz',
      (tester) async {
    final bulut = SahteBulutKaynagi();
    final telefon = (await tester.runAsync(() => _esitlenmisTelefon(bulut)))!;
    final acilis = _Acilis(bulut, telefon);
    final kimlik = SahteKimlikServisi(baslangicKullanicisi: _kullanici);
    await kimlik.cikisYap(); // oturumu düşmüş hesap
    final baglanti = Completer<BulutServisleri?>();
    await tester.pumpWidget(
      MyTusApp(
        deposu: acilis.depo,
        ftNative: SahteNative(),
        senkronServisi: acilis.senkron,
        gecBaglanti: baglanti.future,
      ),
    );
    await tester.pumpAndSettle();
    KimlikServisi? bagliKimlik() =>
        KimlikKapsami.belki(tester.element(find.byType(NavigationBar)));
    expect(bagliKimlik(), isNull);
    baglanti.complete(
      BulutServisleri(kimlik: kimlik, ilerlemeHedefi: SahteIlerlemeHedefi()),
    );
    await tester.pumpAndSettle();
    expect(bagliKimlik(), kimlik);
    expect(find.byType(GirisEkrani), findsNothing);

    // Bu açılışta giriş yapıp çıkarsa giriş ekranı her zamanki gibi gelir.
    await kimlik.girisYap(eposta: _kullanici.eposta, sifre: '123456');
    await tester.pumpAndSettle();
    await kimlik.cikisYap();
    await tester.pumpAndSettle();
    expect(find.byType(GirisEkrani), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('verisi olmayan telefonda Firebase gelince giriş ekranı gelir',
      (tester) async {
    final acilis = _Acilis(SahteBulutKaynagi(), BellekKaydi());
    final baglanti = Completer<BulutServisleri?>();
    await tester.pumpWidget(
      MyTusApp(
        deposu: acilis.depo,
        ftNative: SahteNative(),
        senkronServisi: acilis.senkron,
        gecBaglanti: baglanti.future,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(KarsilamaEkrani), findsOneWidget);
    baglanti.complete(
      BulutServisleri(
        kimlik: SahteKimlikServisi(),
        ilerlemeHedefi: SahteIlerlemeHedefi(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(GirisEkrani), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
