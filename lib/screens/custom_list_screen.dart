import 'package:flutter/material.dart' hide Text;

import '../l10n/l10n.dart';
import '../state/iptv_controller.dart';
import '../theme.dart';
import '../widgets/item_tile.dart';
import '../widgets/list_sheet.dart';

/// Kullanıcının bir listesinin içeriği: sıralama, çıkarma, yeniden adlandırma.
class CustomListScreen extends StatelessWidget {
  final String listId;
  const CustomListScreen({super.key, required this.listId});

  @override
  Widget build(BuildContext context) {
    final c = IptvScope.of(context);
    final l = c.customLists.where((e) => e.id == listId).firstOrNull;
    if (l == null) {
      return const Scaffold(body: Center(child: Text('Liste bulunamadı.')));
    }
    final items = c.itemsOfList(l);
    return Scaffold(
      appBar: AppBar(
        title: Text(l.name),
        actions: [
          IconButton(
            style: tvIconStyle,
            tooltip: tr('Yeniden adlandır'),
            icon: const Icon(Icons.edit_rounded),
            onPressed: () async {
              final name = await askListName(context,
                  title: 'Listeyi yeniden adlandır', initial: l.name);
              if (name != null) await c.renameList(l, name);
            },
          ),
          IconButton(
            style: tvIconStyle,
            tooltip: tr('Listeyi sil'),
            icon: const Icon(Icons.delete_outline_rounded),
            onPressed: () async {
              final ok = await showDialog<bool>(
                context: context,
                builder: (d) => AlertDialog(
                  backgroundColor: SfColors.surface,
                  title: Text('"${l.name}" silinsin mi?'),
                  content:
                      const Text('Kanallar silinmez, yalnızca liste kalkar.'),
                  actions: [
                    TextButton(
                        onPressed: () => Navigator.pop(d, false),
                        child: const Text('Vazgeç')),
                    FilledButton(
                        onPressed: () => Navigator.pop(d, true),
                        child: const Text('Sil')),
                  ],
                ),
              );
              if (ok == true) {
                await c.deleteList(l);
                if (context.mounted) Navigator.pop(context);
              }
            },
          ),
        ],
      ),
      body: GradientBackground(
        child: items.isEmpty
            ? const Center(
                child: Padding(
                  padding: EdgeInsets.all(32),
                  child: Text(
                    'Liste boş.\nBir kanala uzun basıp "Listeye ekle"yi seçerek ekleyebilirsin.',
                    textAlign: TextAlign.center,
                  ),
                ),
              )
            : ReorderableListView.builder(
                padding: const EdgeInsets.symmetric(vertical: 8),
                itemCount: items.length,
                // ignore: deprecated_member_use
                onReorder: (from, to) =>
                    c.moveInList(l, from, to > from ? to - 1 : to),
                itemBuilder: (_, i) => ItemTile(
                  key: ValueKey(items[i].favKey),
                  item: items[i],
                  playlist: items,
                  trailingExtra: IconButton(
                    style: tvIconStyle,
                    tooltip: tr('Listeden çıkar'),
                    icon: const Icon(Icons.remove_circle_outline,
                        color: Colors.redAccent),
                    onPressed: () => c.toggleInList(l, items[i]),
                  ),
                ),
              ),
      ),
    );
  }
}
