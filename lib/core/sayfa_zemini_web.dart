// ignore_for_file: deprecated_member_use, avoid_web_libraries_in_flutter
import 'dart:html' as html;

int? _son;

/// Safari ilk theme-color etiketine bakar; Flutter'ın eklediği sonda kalır.
final html.MetaElement _ustCubukRengi = () {
  final etiket = html.MetaElement()..name = 'theme-color';
  final bas = html.document.head;
  bas?.insertBefore(etiket, bas.firstChild);
  return etiket;
}();

/// Sayfanın zeminini ve Safari'nin üst çubuğunu [renk] (ARGB) rengine boyar.
void sayfaZemininiBoya(int renk) {
  if (renk == _son) return;
  _son = renk;
  final css = '#${(renk & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';
  html.document.documentElement?.style.backgroundColor = css;
  html.document.body?.style.backgroundColor = css;
  _ustCubukRengi.content = css;
}
