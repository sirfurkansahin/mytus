/// Çalışma müfredatı tarzı: Klasik Branşlar (11 branş) veya SpeeTUS (19 sistem paketi).
enum MufredatTuru {
  klasik,
  speetus;

  String get baslik =>
      this == MufredatTuru.klasik ? 'Klasik Branşlar' : 'SpeeTUS Sarmal';

  String get kisaAciklama => this == MufredatTuru.klasik
      ? '11 branş · Temel ve Klinik ayrımı'
      : '19 sistem paketi · Sarmal video takibi';
}

/// Dersler iki gruba ayrılır (onaylı karar): Temel ve Klinik.
enum DersGrubu { temel, klinik }

extension DersGrubuAdi on DersGrubu {
  String get ad => this == DersGrubu.temel ? 'Temel' : 'Klinik';
}

/// Hazır ders listesindeki bir satır (henüz kayıtlı ders değil).
class HazirDers {
  const HazirDers(this.ad, this.grup, [this.konular = const []]);

  final String ad;
  final DersGrubu grup;
  final List<String> konular;
}

class Ders {
  const Ders({required this.id, required this.ad, required this.grup});

  final int id;
  final String ad;
  final DersGrubu grup;

  Ders kopya({String? ad}) => Ders(id: id, ad: ad ?? this.ad, grup: grup);

  Map<String, Object?> toJson() => {'id': id, 'ad': ad, 'grup': grup.name};

  static Ders? fromJson(Object? veri) {
    if (veri is! Map<String, dynamic>) return null;
    final id = veri['id'];
    final ad = veri['ad'];
    final grupAdi = veri['grup'];
    if (id is! int || ad is! String || ad.isEmpty) return null;
    for (final g in DersGrubu.values) {
      if (g.name == grupAdi) return Ders(id: id, ad: ad, grup: g);
    }
    return null;
  }
}

class Konu {
  const Konu({
    required this.id,
    required this.dersId,
    required this.ad,
    this.not = '',
    this.tekrarKapali = false,
    this.oncedenBitti = false,
  });

  final int id;
  final int dersId;
  final String ad;

  /// Kullanıcının özel notu. Hiçbir zaman paylaşılmaz.
  final String not;

  /// Bu konunun tekrar planı (R0–R4) kapalı mı? (1 Aralık 2026 kararı:
  /// tekrar planı isteğe bağlı.) Kapalıyken tekrar kayıtları silinmez,
  /// yalnız gösterilmez; açınca plan kaldığı yerden döner.
  final bool tekrarKapali;

  /// Odak modülünden "buraya kadar bitirdim" ile işaretlendi mi? (1 Ocak 2027
  /// kullanıcı kararı: önceden biten videolar puansız ve tekrarsız aktarılır.)
  /// Konu çalışılmış sayılır ama takvime yazılmaz, puan ve tekrar üretmez.
  final bool oncedenBitti;

  Konu kopya({
    String? ad,
    String? not,
    bool? tekrarKapali,
    bool? oncedenBitti,
  }) =>
      Konu(
        id: id,
        dersId: dersId,
        ad: ad ?? this.ad,
        not: not ?? this.not,
        tekrarKapali: tekrarKapali ?? this.tekrarKapali,
        oncedenBitti: oncedenBitti ?? this.oncedenBitti,
      );

  Map<String, Object?> toJson() => {
        'id': id,
        'dersId': dersId,
        'ad': ad,
        'not': not,
        // Yalnız kapalıyken yazılır: mevcut kayıtların biçimi değişmesin.
        if (tekrarKapali) 'tekrarKapali': true,
        if (oncedenBitti) 'oncedenBitti': true,
      };

  static Konu? fromJson(Object? veri) {
    if (veri is! Map<String, dynamic>) return null;
    final id = veri['id'];
    final dersId = veri['dersId'];
    final ad = veri['ad'];
    final not = veri['not'];
    if (id is! int || dersId is! int || ad is! String || ad.isEmpty) {
      return null;
    }
    return Konu(
      id: id,
      dersId: dersId,
      ad: ad,
      not: not is String ? not : '',
      tekrarKapali: veri['tekrarKapali'] == true,
      oncedenBitti: veri['oncedenBitti'] == true,
    );
  }
}
