import 'package:app/features/dersler/plan_deposu.dart';
import 'package:app/features/takvim/ocak_plani.dart';
import 'package:flutter/material.dart';

/// Gizli bağlantıyla açılınca Ocak planını yüklemeden önce sorar.
/// Yüklenecek video yoksa (zaten yüklendiyse) hiçbir şey göstermez.
Future<void> ocakPlaniniSor(BuildContext context, DateTime bugun) async {
  final depo = DepoKapsami.oku(context);
  final onizleme = ocakPlaniOnizle(depo, bugun);
  if (onizleme.eklenecek == 0) return;
  final satirlar = <String>[
    '${onizleme.eklenecek} video takvimde planlanan günlerine yerleşecek.',
    if (onizleme.buguneGelen > 0)
      '${onizleme.buguneGelen} videonun günü geçtiği için bugüne gelecek.',
    if (onizleme.atlanan > 0)
      '${onizleme.atlanan} video bitmiş ya da zaten takvimde olduğu için atlanacak.',
    if (onizleme.bulunamayan > 0)
      '${onizleme.bulunamayan} video hesabında bulunamadı, eklenmeyecek.',
  ];
  final evet = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('SpeeTUS Ocak planı yüklensin mi?'),
      content: Text(satirlar.join('\n\n')),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: const Text('Vazgeç'),
        ),
        FilledButton(
          key: const ValueKey('ocak_plani_yukle'),
          onPressed: () => Navigator.of(ctx).pop(true),
          child: const Text('Yükle'),
        ),
      ],
    ),
  );
  if (evet != true || !context.mounted) return;
  final sayi = ocakPlaniniYukle(depo, bugun);
  ScaffoldMessenger.maybeOf(context)?.showSnackBar(
    SnackBar(content: Text('$sayi video takvime yerleşti.')),
  );
}
