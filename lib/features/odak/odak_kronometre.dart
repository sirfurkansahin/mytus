// Odak modülü: serbest sayaç (kronometre). 1 Ocak 2027 kullanıcı kararı:
// Başlat'a basınca sayar, Durdur'a basınca süre konuya yazılır; mola döngüsü yok.

/// Çalışan sayaç. Saniye saymak yerine başlangıç anı saklanır; geçen süre her
/// seferinde saatten hesaplanır (uygulama kapansa da süre doğru kalır).
class OdakKronometre {
  const OdakKronometre({
    required this.konuId,
    required this.baslangicMs,
    required this.ilkBaslangicMs,
  });

  /// Üzerinde çalışılan konu.
  final int konuId;

  /// Şu anki konunun başladığı an. "Sıradaki derse geç" ile yenilenir.
  final int baslangicMs;

  /// Oturumun ilk başladığı an. Ekrandaki saat ve canlının büyümesi bundan sayılır.
  final int ilkBaslangicMs;

  /// Oturumun toplam saniyesi (ekrandaki saat).
  int toplamSaniye(int simdiMs) {
    final s = ((simdiMs - ilkBaslangicMs) / 1000).floor();
    return s < 0 ? 0 : s;
  }

  /// Şu anki konuya yazılacak saniye.
  int parcaSaniye(int simdiMs) {
    final s = ((simdiMs - baslangicMs) / 1000).round();
    return s < 0 ? 0 : s;
  }

  OdakKronometre yeniKonu(int konuId, int simdiMs) => OdakKronometre(
        konuId: konuId,
        baslangicMs: simdiMs,
        ilkBaslangicMs: ilkBaslangicMs,
      );

  Map<String, Object?> toJson() => {
        'konuId': konuId,
        'baslangicMs': baslangicMs,
        'ilkBaslangicMs': ilkBaslangicMs,
      };

  static OdakKronometre? fromJson(Object? veri) {
    if (veri is! Map) return null;
    final konu = veri['konuId'];
    final bas = veri['baslangicMs'];
    final ilk = veri['ilkBaslangicMs'];
    if (konu is! int || bas is! int) return null;
    return OdakKronometre(
      konuId: konu,
      baslangicMs: bas,
      ilkBaslangicMs: ilk is int && ilk <= bas ? ilk : bas,
    );
  }
}

/// Saniyeyi "1 sa 5 dk", "12 dk", "40 sn" biçiminde yazar.
String odakSuresiMetni(int saniye) {
  final h = saniye ~/ 3600;
  final m = (saniye % 3600) ~/ 60;
  if (h > 0) return '$h sa $m dk';
  if (m > 0) return '$m dk';
  return saniye > 0 ? '$saniye sn' : '0 dk';
}

/// Saniyeyi "00:12:05" saat biçiminde yazar.
String saatMetni(int saniye) {
  final s = saniye < 0 ? 0 : saniye;
  String iki(int n) => n.toString().padLeft(2, '0');
  return '${iki(s ~/ 3600)}:${iki((s % 3600) ~/ 60)}:${iki(s % 60)}';
}
