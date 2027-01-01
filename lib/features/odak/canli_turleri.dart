// Odak modülü: canlı türleri ve büyüme aşamaları (Odak sayfasından, 1 Ocak 2027).

/// Canlıların gruplandığı yaşam alanı (ör. "Tatlı su").
class CanliKategorisi {
  const CanliKategorisi(this.anahtar, this.ad);

  final String anahtar;
  final String ad;
}

/// Bir derse atanabilen canlı türü. [asamalar] 4 SVG parçasıdır
/// (yavru, genç, yetişkin, parlayan); hepsi aynı görünüm kutusuna çizilir.
class CanliTuru {
  const CanliTuru({
    required this.anahtar,
    required this.kategori,
    required this.ad,
    required this.bilimselAd,
    required this.kelime,
    required this.koyuRenk,
    required this.asamalar,
  });

  /// Kayıtlarda tutulan kısa ad (ör. "palyaco").
  final String anahtar;
  final String kategori;
  final String ad;
  final String bilimselAd;

  /// Aşama adında kullanılan kelime (ör. "balık", "ahtapot").
  final String kelime;

  /// Canlının koyu tonu (odak ekranında Durdur düğmesinin rengi).
  final int koyuRenk;
  final List<String> asamalar;
}

/// 25 dakikada canlı "parlayan" aşamaya gelir (saniye).
const int tamBoySaniye = 1500;

/// Aşama sınırları (saniye): 5 dk genç, 15 dk yetişkin, 25 dk parlayan.
const List<int> asamaSinirlari = [300, 900, 1500];

/// Geçen süreye göre aşama: 0 yavru, 1 genç, 2 yetişkin, 3 parlayan.
int asamaNo(int saniye) {
  if (saniye < asamaSinirlari[0]) return 0;
  if (saniye < asamaSinirlari[1]) return 1;
  if (saniye < asamaSinirlari[2]) return 2;
  return 3;
}

const List<String> _asamaKelimeleri = ['Yavru', 'Genç', 'Yetişkin', 'Parlayan'];

/// Ör. "Genç balık", "Yavru ahtapot".
String asamaAdi(CanliTuru tur, int asama) =>
    '${_asamaKelimeleri[asama.clamp(0, 3)]} ${tur.kelime}';

/// Bir sonraki aşamaya kalan dakika (parlayanda null).
int? sonrakiAsamayaDakika(int saniye) {
  final a = asamaNo(saniye);
  if (a >= 3) return null;
  final kalan = asamaSinirlari[a] - saniye;
  return (kalan / 60).ceil();
}

/// SVG görünüm kutusu: canlılar bu alana sığar.
const String canliGorunumKutusu = '-64 -48 128 96';

/// Tek canlıyı tam bir SVG belgesi olarak verir.
String canliSvg(CanliTuru tur, int asama) =>
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="$canliGorunumKutusu">'
    '${tur.asamalar[asama.clamp(0, tur.asamalar.length - 1)]}</svg>';

/// Metnin kararlı özeti (Odak'taki hash ile aynı): kayıtsız, rastgele olmayan
/// konum ve seçimler için.
int kararliOzet(String metin) {
  var h = 7;
  for (final c in metin.codeUnits) {
    h = (h * 31 + c) & 0xFFFFFFFF;
  }
  return h;
}
