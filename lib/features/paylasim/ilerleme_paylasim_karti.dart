import 'package:app/features/dersler/plan_deposu.dart';
import 'package:app/features/paylasim/ilerleme_paylasimi.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Ayarlar > Hesap ve Bulut: ilerlemeyi gizli bir adresle paylaşma anahtarı.
/// Yalnız oturum açıkken gösterilir (kayıt hesapla yazılır).
class IlerlemePaylasimKarti extends StatelessWidget {
  const IlerlemePaylasimKarti({super.key});

  @override
  Widget build(BuildContext context) {
    final depo = DepoKapsami.of(context);
    final kod = depo.ilerlemePaylasimKodu;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SwitchListTile(
          key: const ValueKey('ayar_ilerleme_paylas'),
          contentPadding: const EdgeInsets.symmetric(horizontal: 4),
          title: const Text('İlerlememi gizli adresle paylaş'),
          subtitle: const Text(
            'Açıkken yalnız ders ve video adları, bitip bitmediği ve '
            'bitirdiğin gün, yalnız adresi bilenin okuyabileceği bir kayda '
            'yazılır. Notların ve diğer verilerin gitmez. Kapatınca kayıt silinir.',
          ),
          value: kod != null,
          onChanged: (acik) {
            if (acik) {
              depo.ilerlemePaylasiminiAc();
            } else {
              depo.ilerlemePaylasiminiKapat();
            }
          },
        ),
        if (kod != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SelectableText(
                  ilerlemePaylasimAdresi(kod),
                  key: const ValueKey('ilerleme_paylasim_adresi'),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                TextButton.icon(
                  key: const ValueKey('ilerleme_paylasim_kopyala'),
                  onPressed: () async {
                    await Clipboard.setData(
                      ClipboardData(text: ilerlemePaylasimAdresi(kod)),
                    );
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(
                        const SnackBar(content: Text('Adres panoya kopyalandı.')),
                      );
                  },
                  icon: const Icon(Icons.copy, size: 18),
                  label: const Text('Adresi kopyala'),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
