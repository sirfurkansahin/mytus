// Odak modülü: "Önceden bitirdiklerin" (1 Ocak 2027 kullanıcı kararı).
// Odak'ta bitirilen videolar MY TUS'a puansız ve tekrarsız aktarılır: son
// bitirilen video seçilir, ondan öncekilerin hepsi bitti sayılır.

import 'package:app/features/dersler/modeller.dart';
import 'package:app/features/dersler/plan_deposu.dart';
import 'package:flutter/material.dart';

class OncedenBitenlerEkrani extends StatelessWidget {
  const OncedenBitenlerEkrani({super.key});

  Future<void> _sec(BuildContext context, PlanDeposu depo, Konu konu) async {
    final liste = depo.siraliKonular;
    final sira = liste.indexWhere((k) => k.id == konu.id) + 1;
    final onay = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Buraya kadar bitirdim'),
        content: Text(
          '"${konu.ad}" dahil ders sırasıyla ilk $sira konu bitti sayılır. '
          'Sonrakilerin işareti kalkar.\n\n'
          'Bu konulara puan gelmez, tekrar açılmaz ve takvime yazılmaz.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Vazgeç'),
          ),
          FilledButton(
            key: const ValueKey('onceden_onayla'),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('İşaretle'),
          ),
        ],
      ),
    );
    if (onay != true || !context.mounted) return;
    final sayi = depo.oncedenBitenleriAyarla(konu.id);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$sayi konu önceden bitti olarak işaretlendi.')),
    );
  }

  Future<void> _temizle(BuildContext context, PlanDeposu depo) async {
    final onay = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('İşaretleri kaldır'),
        content: const Text(
          'Önceden bitti işaretlerinin hepsi kalkar. "Çalıştım" ile '
          'işaretlediğin konular ve tekrarları değişmez.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Vazgeç'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Kaldır'),
          ),
        ],
      ),
    );
    if (onay != true || !context.mounted) return;
    depo.oncedenBitenleriAyarla(null);
  }

  @override
  Widget build(BuildContext context) {
    final depo = DepoKapsami.of(context);
    final tema = Theme.of(context);
    final liste = depo.siraliKonular;
    final isaretli = liste.where((k) => k.oncedenBitti).length;
    Konu? son;
    for (final k in liste) {
      if (k.oncedenBitti) son = k;
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Önceden bitirdiklerin')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Text(
            'Odak\'ta bitirdiğin son videoyu seç. Ders sırasıyla ondan öncekilerin '
            'hepsi bitti sayılır. Bu konulara puan gelmez, tekrar açılmaz ve takvime '
            'yazılmaz.',
            style: tema.textTheme.bodyMedium,
          ),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: const Icon(Icons.flag_outlined),
              title: Text(
                son == null ? 'Henüz işaretli konu yok' : 'Son işaretli: ${son.ad}',
              ),
              subtitle: Text('$isaretli konu önceden bitti sayılıyor'),
              trailing: isaretli == 0
                  ? null
                  : TextButton(
                      onPressed: () => _temizle(context, depo),
                      child: const Text('Kaldır'),
                    ),
            ),
          ),
          const SizedBox(height: 8),
          for (final d in depo.tumDersler)
            ExpansionTile(
              key: ValueKey('onceden_ders_${d.id}'),
              title: Text(d.ad, style: const TextStyle(fontWeight: FontWeight.w800)),
              subtitle: Text('${depo.calisilanSayisi(d.id)}/${depo.konuSayisi(d.id)} bitti'),
              children: [
                for (final k in depo.konular(d.id))
                  ListTile(
                    key: ValueKey('onceden_konu_${k.id}'),
                    dense: true,
                    leading: Icon(
                      depo.konuCalisildi(k.id)
                          ? Icons.check_circle
                          : Icons.radio_button_unchecked,
                      color: depo.konuCalisildi(k.id) ? tema.colorScheme.primary : null,
                    ),
                    title: Text(k.ad),
                    onTap: () => _sec(context, depo, k),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}
