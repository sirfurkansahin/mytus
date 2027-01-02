import 'package:app/core/tarih.dart';
import 'package:app/features/dersler/modeller.dart';
import 'package:app/features/dersler/plan_deposu.dart';
import 'package:app/features/takvim/ocak_plani_verisi.dart';

// Tek seferlik "SpeeTUS Ocak planı" yüklemesi (2 Ocak 2027 kullanıcı kararı).
//
// Yalnız gizli bağlantıyla ([ocakPlaniBaglantisiMi]) açılır; uygulamada
// düğmesi yoktur. 207 videoyu Ocak 2027'de planlanan günlerine yerleştirir.
// Kurallar:
// - Günü geçmiş videolar yükleme günü yerleşir (planın kendi kuralı:
//   yapılamayan video ertesi güne kayar).
// - Bitmiş (Çalıştım ya da önceden bitti) veya takvimde bekleyen bir
//   yerleştirmesi olan video atlanır. Böylece bağlantı ikinci kez açılsa da
//   hiçbir şey çift eklenmez; kalıcı bir bayrak gerekmez.
// - Günlük yeni konu sınırı sorulmaz (plan günleri zaten hesaplanmış).

/// Bağlantının sorgu değeri: `.../mytus/?plan=ocak2027`.
const String ocakPlaniSorguAnahtari = 'plan';
const String ocakPlaniSorguDegeri = 'ocak2027';

/// Adres Ocak planı bağlantısı mı?
bool ocakPlaniBaglantisiMi(Uri adres) =>
    adres.queryParameters[ocakPlaniSorguAnahtari] == ocakPlaniSorguDegeri;

/// Yüklemeden önceki özet (veriyi değiştirmez).
class OcakPlaniOnizleme {
  const OcakPlaniOnizleme({
    required this.yerlesecekler,
    required this.buguneGelen,
    required this.atlanan,
    required this.bulunamayan,
  });

  /// Konu id -> yerleşeceği gün.
  final List<({int konuId, DateTime gun})> yerlesecekler;

  /// Günü geçtiği için bugüne yerleşecek video sayısı.
  final int buguneGelen;

  /// Bitmiş ya da zaten takvimde olduğu için atlanan video sayısı.
  final int atlanan;

  /// Hesapta adı bulunamayan video sayısı (müfredat farklıysa).
  final int bulunamayan;

  int get eklenecek => yerlesecekler.length;
}

Konu? _konuBul(PlanDeposu depo, String dersAdi, String konuAdi) {
  final konuKucuk = konuAdi.trim().toLowerCase();
  final dersKucuk = dersAdi.trim().toLowerCase();
  final adaylar = <Konu>[];
  for (final d in depo.tumDersler) {
    for (final k in depo.konular(d.id)) {
      if (k.ad.trim().toLowerCase() != konuKucuk) continue;
      if (d.ad.trim().toLowerCase() == dersKucuk) return k;
      adaylar.add(k);
    }
  }
  // Ders adı değiştirilmişse: aynı adlı tek konu varsa onu kullan.
  return adaylar.length == 1 ? adaylar.first : null;
}

/// Ocak planının bu hesaba nasıl yerleşeceğini hesaplar.
OcakPlaniOnizleme ocakPlaniOnizle(PlanDeposu depo, DateTime bugun) {
  final g = gunBasi(bugun);
  final son = depo.enGecGun(g);
  final yerlesecekler = <({int konuId, DateTime gun})>[];
  final gorulen = <int>{};
  var buguneGelen = 0;
  var atlanan = 0;
  var bulunamayan = 0;
  for (final o in ocakPlaniOgeleri) {
    final konu = _konuBul(depo, o.ders, o.konu);
    if (konu == null) {
      bulunamayan++;
      continue;
    }
    final bekleyenVar = depo.calismalarKonu(konu.id).any((c) => !c.tamam);
    if (depo.konuCalisildi(konu.id) || bekleyenVar || !gorulen.add(konu.id)) {
      atlanan++;
      continue;
    }
    var gun = DateTime(2027, 1, o.gun);
    if (gun.isBefore(g)) {
      gun = g;
      buguneGelen++;
    }
    if (gun.isAfter(son)) {
      bulunamayan++;
      continue;
    }
    yerlesecekler.add((konuId: konu.id, gun: gun));
  }
  return OcakPlaniOnizleme(
    yerlesecekler: yerlesecekler,
    buguneGelen: buguneGelen,
    atlanan: atlanan,
    bulunamayan: bulunamayan,
  );
}

/// Ocak planını yerleştirir; yerleşen video sayısını döner.
int ocakPlaniniYukle(PlanDeposu depo, DateTime bugun) {
  final onizleme = ocakPlaniOnizle(depo, bugun);
  final gunlere = <DateTime, List<int>>{};
  for (final y in onizleme.yerlesecekler) {
    gunlere.putIfAbsent(y.gun, () => []).add(y.konuId);
  }
  var sayi = 0;
  for (final e in gunlere.entries) {
    sayi += depo.calismalariEkle(e.value, e.key).length;
  }
  return sayi;
}
