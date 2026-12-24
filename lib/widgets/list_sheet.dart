import 'package:flutter/material.dart' hide Text;

import '../l10n/l10n.dart';
import '../models/models.dart';
import '../state/iptv_controller.dart';
import '../theme.dart';
import 'tv_field.dart';

/// Yeni liste adı sorar.
Future<String?> askListName(BuildContext context,
    {String title = 'Yeni liste', String initial = ''}) {
  final ctrl = TextEditingController(text: initial);
  return showDialog<String>(
    context: context,
    builder: (d) => AlertDialog(
      backgroundColor: SfColors.surface,
      title: Text(title),
      content: TvField(
          label: 'Liste adı',
          startEditing: true,
          builder: (context, node) => TextField(
                controller: ctrl,
                focusNode: node,
                decoration: InputDecoration(
                    labelText: tr('Liste adı'),
                    hintText: tr('Örn. Spor, Haber, Çocuk')),
                onSubmitted: (v) =>
                    Navigator.pop(d, v.trim().isEmpty ? null : v.trim()),
              )),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(d), child: const Text('Vazgeç')),
        FilledButton(
            onPressed: () => Navigator.pop(
                d, ctrl.text.trim().isEmpty ? null : ctrl.text.trim()),
            child: const Text('Kaydet')),
      ],
    ),
  );
}

/// Bir içeriği kullanıcının listelerine ekleyip çıkarmasını sağlar.
void showAddToListSheet(BuildContext context, MediaItem item) {
  showModalBottomSheet(
    context: context,
    backgroundColor: SfColors.surface,
    showDragHandle: true,
    builder: (sheet) => IptvScope(
      controller: IptvScope.of(context),
      child: Builder(builder: (ctx) {
        final c = IptvScope.of(ctx);
        return SafeArea(
          child: ListView(
            shrinkWrap: true,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Text('"${item.name}" hangi listelerde olsun?',
                    style: Theme.of(ctx).textTheme.titleMedium),
              ),
              for (final l in c.customLists)
                CheckboxListTile(
                  value: c.isInList(l, item),
                  onChanged: (_) => c.toggleInList(l, item),
                  title: Text(l.name),
                  subtitle: Text('${l.keys.length} içerik'),
                  secondary: Icon(Icons.queue_music,
                      color: SfColors.forText(l.name).first),
                ),
              ListTile(
                leading: const Icon(Icons.add_circle, color: SfColors.pink),
                title: const Text('Yeni liste oluştur'),
                onTap: () async {
                  final name = await askListName(ctx);
                  if (name == null) return;
                  final l = await c.createList(name);
                  await c.toggleInList(l, item);
                },
              ),
              const SizedBox(height: 8),
            ],
          ),
        );
      }),
    ),
  );
}
