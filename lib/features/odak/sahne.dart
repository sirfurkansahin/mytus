// Odak modülü: su altı sahnesi (su, ışık, kum, kaya, yosun, kabarcık, süs canlıları).
// Odak sayfasındaki çizimin Dart karşılığı; hareketsiz SVG üretir.

import 'dart:math' as math;

import 'package:app/features/odak/canli_turleri.dart';

/// Günün saatine göre sahne: gündüz, akşam ya da gece.
enum SahneModu { gunduz, aksam, gece }

SahneModu sahneModu(DateTime an) {
  final h = an.hour;
  if (h >= 20 || h < 6) return SahneModu.gece;
  if (h >= 17 || h < 8) return SahneModu.aksam;
  return SahneModu.gunduz;
}

String _f1(num v) => v.toStringAsFixed(1);

String _daire(num x, num y, num r, String dolgu, [String? opaklik]) =>
    '<circle cx="${_f1(x)}" cy="${_f1(y)}" r="${_f1(r)}" fill="$dolgu"'
    '${opaklik == null ? '' : ' opacity="$opaklik"'}/>';

String _elips(num x, num y, num rx, num ry, String dolgu, [String? opaklik]) =>
    '<ellipse cx="${_f1(x)}" cy="${_f1(y)}" rx="${_f1(rx)}" ry="${_f1(ry)}" fill="$dolgu"'
    '${opaklik == null ? '' : ' opacity="$opaklik"'}/>';

const Map<SahneModu, List<String>> _su = {
  SahneModu.gunduz: ['#7fdcff', '#1a86c7', '#0f5f99'],
  SahneModu.aksam: ['#ffb98a', '#2a8fb0', '#155e86'],
  SahneModu.gece: ['#16406b', '#0b2746', '#06172c'],
};

const Map<SahneModu, List<String>> _kum = {
  SahneModu.gunduz: ['#f2d9a0', '#d9b878'],
  SahneModu.aksam: ['#e8c48f', '#c9a06a'],
  SahneModu.gece: ['#5b5236', '#423b27'],
};

/// Su rengi geçişi, ışık hüzmeleri ve yüzey dalgası.
String suKatmani(String id, num w, num h, SahneModu m) {
  final s = _su[m]!;
  final b = StringBuffer(
    '<defs><linearGradient id="$id" x1="0" y1="0" x2="0" y2="1">'
    '<stop offset="0" stop-color="${s[0]}"/><stop offset=".45" stop-color="${s[1]}"/>'
    '<stop offset="1" stop-color="${s[2]}"/></linearGradient></defs>'
    '<rect width="$w" height="$h" fill="url(#$id)"/>',
  );
  final gece = m == SahneModu.gece;
  final isikOpaklik = gece ? '.05' : '.12';
  for (var i = 0; i < 4; i++) {
    final x = w * (0.1 + i * 0.24);
    b.write('<path d="M${_f1(x)} 0L${_f1(x + w * .08)} 0L${_f1(x + w * .2)} '
        '${_f1(h * .8)}L${_f1(x + w * .06)} ${_f1(h * .8)}Z" fill="#fff" '
        'opacity="$isikOpaklik"/>');
  }
  b.write('<path d="M0 6 Q${_f1(w * .125)} 1 ${_f1(w * .25)} 6 T${_f1(w * .5)} 6 '
      'T${_f1(w * .75)} 6 T${_f1(w)} 6 V0 H0Z" fill="#fff" '
      'opacity="${gece ? '.08' : '.25'}"/>');
  return b.toString();
}

/// Kum, yosunlar, kayalar ve kabarcıklar. [yosun]: yosun öbeği sayısı.
String deniztabani(num w, num h, SahneModu m, int yosun) {
  final sd = _kum[m]!;
  final gece = m == SahneModu.gece;
  final gr = gece ? ['#1f5a3c', '#174a31'] : ['#3fae5a', '#2a8a45'];
  final b = StringBuffer(
    '<path d="M0 ${_f1(h - 22)} Q${_f1(w * .25)} ${_f1(h - 30)} ${_f1(w * .5)} '
    '${_f1(h - 22)} T${_f1(w)} ${_f1(h - 24)} V$h H0Z" fill="${sd[0]}"/>'
    '<path d="M0 ${_f1(h - 10)} Q${_f1(w * .3)} ${_f1(h - 15)} ${_f1(w * .6)} '
    '${_f1(h - 9)} T${_f1(w)} ${_f1(h - 11)} V$h H0Z" fill="${sd[1]}"/>',
  );
  for (var i = 0; i < yosun; i++) {
    final x = w * (0.07 + i * (0.86 / math.max(1, yosun - 1))) +
        ((kararliOzet('w$i') % 14) - 7);
    final boy = math.min(h * .45, 26 + (kararliOzet('v$i') % 34));
    for (var q = -1; q <= 1; q++) {
      final hh = boy * (q != 0 ? 0.75 : 1);
      b.write('<path d="M${_f1(x + q * 4)} ${_f1(h - 14)} q${q * 3 - 5} '
          '${_f1(-hh * .3)} ${q * 2} ${_f1(-hh * .5)} t${q * 2} ${_f1(-hh * .5)}" '
          'stroke="${gr[(i + q + 2) % 2]}" stroke-width="${q != 0 ? 3.5 : 4.5}" '
          'fill="none" stroke-linecap="round"/>');
    }
  }
  const kayalar = [
    [.2, 9, 6],
    [.72, 13, 8],
    [.82, 7, 5],
  ];
  for (final k in kayalar) {
    final fx = k[0], rx = k[1], ry = k[2];
    b.write(_elips(w * fx, h - 16, rx, ry, gece ? '#3a4250' : '#8a93a3'));
    b.write(_elips(w * fx - rx * .3, h - 16 - ry * .35, rx * .5, ry * .4,
        gece ? '#4a5262' : '#b4bcc9'));
  }
  final kabarcik = math.max(4, (w / 40).round());
  for (var i = 0; i < kabarcik; i++) {
    final x = w * ((kararliOzet('b$i') % 1000) / 1000);
    final r = 1.5 + (i % 3);
    // Kabarcıklar dipten yukarı dağılmış çizilir (hareketsiz sahne).
    final y = (h - 18) - ((kararliOzet('y$i') % 1000) / 1000) * (h * .7);
    b.write('<circle cx="${_f1(x)}" cy="${_f1(y)}" r="$r" fill="none" '
        'stroke="#fff" stroke-width=".8" opacity=".5"/>');
  }
  return b.toString();
}

/// Kumda duran deniz yıldızı ve salyangoz; [karides] açıksa karides de.
String susCanlilari(num w, num h, SahneModu m, {bool karides = false}) {
  final gece = m == SahneModu.gece;
  final b = StringBuffer();
  final sx = w * .42, sy = h - 15;
  final yildiz = <String>[];
  for (var i = 0; i < 10; i++) {
    final a = -math.pi / 2 + i * math.pi / 5;
    final r = i.isOdd ? 3.2 : 8;
    yildiz.add('${_f1(math.cos(a) * r)} ${_f1(math.sin(a) * r)}');
  }
  b.write('<g transform="translate(${_f1(sx)} ${_f1(sy)}) scale(1 .7)">'
      '<path d="M${yildiz.join('L')}Z" fill="${gece ? '#b5525a' : '#ff6b6b'}"/>'
      '${_daire(0, 0, 1.6, '#ffd1c1')}${_daire(0, -4.5, .8, '#ffd1c1')}'
      '${_daire(4.3, -1.4, .8, '#ffd1c1')}${_daire(-4.3, -1.4, .8, '#ffd1c1')}</g>');
  final kabuk = gece ? '#8a8a6a' : '#d6c48e';
  b.write('<g transform="translate(${_f1(w * .68)} ${_f1(h - 17)})">'
      '<path d="M-6 3Q-8 3 -8 1L6 1Q9 1 10 -2L11 -1Q10 3 6 3Z" fill="$kabuk"/>'
      '<path d="M8 -2l1 -4M9.5 -1.5l2 -3.5" stroke="$kabuk" stroke-width=".8"/>'
      '${_daire(0, -3, 5, gece ? '#6e4b33' : '#b0703c')}'
      '<path d="M0 -3m-3 0a3 3 0 1 0 3 -3a2 2 0 1 0 1 2" '
      'stroke="${gece ? '#4a3222' : '#7a4a24'}" stroke-width=".9" fill="none"/></g>');
  if (karides) {
    final renk = gece ? '#b56a6a' : '#ff8f8f';
    b.write('<g transform="translate(${_f1(w * .25)} ${_f1(h - 20)})">'
        '<path d="M8 0Q8 -6 1 -6Q-6 -6 -8 0Q-5 -2 -3 1Q0 -2 2 1Q4 -2 8 0Z" fill="$renk"/>'
        '<path d="M-8 0l-4 -3M-8 0l-4 2" stroke="$renk" stroke-width="1.2"/>'
        '<path d="M8 -3q6 -6 10 -8M8 -2q6 -3 11 -3" stroke="$renk" '
        'stroke-width=".6" fill="none"/>${_daire(6, -4, .9, '#1b2435')}</g>');
  }
  return b.toString();
}

/// Odak ekranının arka planı (200 x 200).
String odakSahnesiSvg(SahneModu m) =>
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 200 200" '
    'preserveAspectRatio="xMidYMid slice">'
    '${suKatmani('suOdak', 200, 200, m)}${deniztabani(200, 200, m, 6)}'
    '${susCanlilari(200, 200, m)}</svg>';

/// Haftalık akvaryumun arka planı. Canlılar üstüne ayrıca çizilir.
String akvaryumSvg(num w, num h, SahneModu m, int canliSayisi) =>
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 $w $h">'
    '${suKatmani('suAkvaryum', w, h, m)}'
    '${deniztabani(w, h, m, math.min(10, 4 + canliSayisi ~/ 3))}'
    '${susCanlilari(w, h, m, karides: true)}'
    '<rect x="1.5" y="1.5" width="${w - 3}" height="${h - 3}" rx="14" fill="none" '
    'stroke="#fff" stroke-opacity=".35" stroke-width="3"/></svg>';
