import 'dart:async';
import 'dart:convert';

import 'package:app/core/firebase_ayarlari.dart';
import 'package:app/features/dersler/plan_deposu.dart';
import 'package:app/features/paylasim/ilerleme_ozeti.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

/// Paylaşım kayıtlarının tutulduğu Firestore koleksiyonu.
const String ilerlemePaylasimKoleksiyonu = 'ilerlemePaylasim';

/// Kodun okunabileceği adres (giriş gerektirmez, yalnız kodu bilen okur).
String ilerlemePaylasimAdresi(String kod) =>
    'https://firestore.googleapis.com/v1/projects/${FirebaseAyarlari.projectId}'
    '/databases/(default)/documents/$ilerlemePaylasimKoleksiyonu/$kod';

/// Özetin yazıldığı yer. Gerçekte Firestore, testlerde bellek.
abstract class IlerlemeHedefi {
  Future<void> yaz({
    required String kod,
    required String uid,
    required String veri,
  });

  Future<void> sil(String kod);
}

class FirestoreIlerlemeHedefi implements IlerlemeHedefi {
  FirestoreIlerlemeHedefi({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  @override
  Future<void> yaz({
    required String kod,
    required String uid,
    required String veri,
  }) =>
      _db.collection(ilerlemePaylasimKoleksiyonu).doc(kod).set({
        'uid': uid,
        'veri': veri,
        'guncellemeZamani': DateTime.now().toUtc().toIso8601String(),
      });

  @override
  Future<void> sil(String kod) =>
      _db.collection(ilerlemePaylasimKoleksiyonu).doc(kod).delete();
}

/// Testler için bellekte çalışan hedef.
class SahteIlerlemeHedefi implements IlerlemeHedefi {
  final Map<String, ({String uid, String veri})> kayitlar = {};
  int yazmaSayisi = 0;
  bool hataVer = false;

  @override
  Future<void> yaz({
    required String kod,
    required String uid,
    required String veri,
  }) async {
    if (hataVer) throw StateError('bağlantı yok');
    yazmaSayisi++;
    kayitlar[kod] = (uid: uid, veri: veri);
  }

  @override
  Future<void> sil(String kod) async {
    if (hataVer) throw StateError('bağlantı yok');
    kayitlar.remove(kod);
  }
}

/// Depo değiştikçe (kısa gecikmeyle) ilerleme özetini paylaşım kaydına yazar.
/// Yalnız oturum açıkken ve paylaşım kodu varken çalışır. Kod kapatılınca
/// (veya değişince) eski kayıt silinir. Gönderilemezse bir sonraki
/// değişiklikte yeniden denenir.
class IlerlemePaylasimi {
  IlerlemePaylasimi({
    required PlanDeposu depo,
    required IlerlemeHedefi hedef,
    required String? Function() aktifUid,
    Duration gecikme = const Duration(seconds: 3),
  })  : _depo = depo,
        _hedef = hedef,
        _aktifUid = aktifUid,
        _gecikme = gecikme;

  final PlanDeposu _depo;
  final IlerlemeHedefi _hedef;
  final String? Function() _aktifUid;
  final Duration _gecikme;

  Timer? _zamanlayici;
  bool _calisiyor = false;
  bool _yenidenGerekli = false;

  /// Buluta en son yazılan kod ve metin.
  String? _sonKod;
  String? _sonVeri;

  void baslat() {
    _depo.addListener(tetikle);
    tetikle();
  }

  void durdur() {
    _depo.removeListener(tetikle);
    _zamanlayici?.cancel();
  }

  /// Gönderimi gecikmeyle planlar (art arda değişiklikler tek gönderim olur).
  void tetikle() {
    _zamanlayici?.cancel();
    if (_gecikme == Duration.zero) {
      simdiGonder();
    } else {
      _zamanlayici = Timer(_gecikme, simdiGonder);
    }
  }

  Future<void> simdiGonder() async {
    if (_calisiyor) {
      _yenidenGerekli = true;
      return;
    }
    _calisiyor = true;
    try {
      do {
        _yenidenGerekli = false;
        await _gonder();
      } while (_yenidenGerekli);
    } finally {
      _calisiyor = false;
    }
  }

  Future<void> _gonder() async {
    final uid = _aktifUid();
    if (uid == null || _depo.durum != YuklemeDurumu.hazir) return;
    final kod = _depo.ilerlemePaylasimKodu;
    final eski = _sonKod;
    if (eski != null && eski != kod) {
      try {
        await _hedef.sil(eski);
        _sonKod = null;
        _sonVeri = null;
      } catch (_) {
        return;
      }
    }
    if (kod == null) return;
    final veri = jsonEncode(ilerlemeOzeti(_depo));
    if (kod == _sonKod && veri == _sonVeri) return;
    try {
      await _hedef.yaz(kod: kod, uid: uid, veri: veri);
      _sonKod = kod;
      _sonVeri = veri;
    } catch (_) {
      // Bir sonraki değişiklikte yeniden denenir.
    }
  }
}
