import 'package:app/features/kutuphane/speetus_eslesme_verisi.dart';

/// SpeeTUS konu adı: "Branş · NN - Başlık (süre…)". Numara ve süre eki atılır.
final RegExp _speetusKonuDeseni = RegExp(r'^(.+?) · \d+ - (.+?)(?: \([^()]*\))?$');

/// SpeeTUS video konusunun bağlı olduğu kitap bölümünün id'si (yoksa null).
///
/// 1 Ocak 2027 kullanıcı kararı: SpeeTUS konuları SpeeTUS 5. baskı ders
/// kitaplarının bölümleriyle eşleşir. Klasik müfredat veya elle eklenen
/// konular eşleşmez.
String? speetusBolumId(String konuAdi) {
  final m = _speetusKonuDeseni.firstMatch(konuAdi.trim());
  if (m == null) return null;
  return speetusKonuBolumleri['${m.group(1)} · ${m.group(2)}'];
}

/// Bölüm id'sinden kitap id'si ("k_speetus_01_anatomi_b_9" → "k_speetus_01_anatomi").
String speetusKitapId(String bolumId) {
  final i = bolumId.lastIndexOf('_b_');
  return i < 0 ? bolumId : bolumId.substring(0, i);
}
