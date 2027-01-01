import 'package:flutter/material.dart';

/// Ana renk: mavi. 1 Ocak 2027 kullanıcı kararı: uygulamanın tamamı Odak'ın
/// mavi-turuncu renklerinde (önceki onaylı tasarım mordu).
const Color anaRenk = Color(0xFF1F63D8);

/// Koyu temada ana rengin açık tonu.
const Color anaRenkKoyuTema = Color(0xFF4C8BFF);

/// Ana rengin koyu tonu (düğme gölgesi, başlık şeridi).
const Color anaRenkDerin = Color(0xFF164BA8);

/// Vurgu rengi: turuncu (ilerleme çubukları, çalışan sayaç).
const Color turuncuVurgu = Color(0xFFFF8A1C);
const Color turuncuDerin = Color(0xFFD96A00);

/// Klinik dersler yeşil tonlu gösterilir (onaylı tasarım). Açık/koyu temaya uyar.
Color klinikZemin(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF0B3D35)
        : const Color(0xFFDDF1EC);

Color klinikYazi(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF9FE0D2)
        : const Color(0xFF0B5A4C);

/// Açık temada tasarımın ışıklı zemin rengi; koyu temada sistem rengi kullanılır.
const Color acikZemin = Color(0xFFF4F7FC);

/// Koyu temada göz yormayan derin lacivert zemin ve kart rengi (nöbet ve gece okuması).
const Color koyuZemin = Color(0xFF0E1626);
const Color koyuKartYuzeyi = Color(0xFF16213A);

/// Tekrar vurgusu: kehribar (onaylı tasarım). Koyu temada daha açık ton.
Color tekrarRengi(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFFF5B25F)
        : const Color(0xFFB45309);

/// F.T. time sayaç ekranı (koyu mavi; 1 Ocak 2027'ye kadar mordu).
const Color ftZemin = Color(0xFF14223D);
const Color ftVurgu = Color(0xFF4C8BFF);
const Color ftAcikYazi = Color(0xFFC9D6EE);
const Color ftIyi = Color(0xFF7EE0C3);
const Color ftUyari = Color(0xFFFFC46B);

/// Sayaç ekranında ince çizgi ve uyarı kutusu zemini (yarı saydam).
const Color ftCizgi = Color(0x66FFFFFF);
const Color ftUyariZemin = Color(0x26FFC46B);

/// Sayaç testi ekranında yarı saydam yüzeyler (kart zemini, seçili olmayan çipler).
const Color ftYuzeyHafif = Color(0x14FFFFFF);
const Color ftYuzeyOrta = Color(0x1FFFFFFF);
