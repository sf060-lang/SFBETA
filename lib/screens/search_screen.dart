import 'package:flutter/material.dart' hide Text;

import '../l10n/l10n.dart';
import '../state/iptv_controller.dart';
import '../widgets/item_tile.dart';
import '../widgets/tv_field.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  String _q = '';

  @override
  Widget build(BuildContext context) {
    final c = IptvScope.of(context);
    final results = c.search(_q);
    return Scaffold(
      appBar: AppBar(
        title: TvField(
          label: 'Ara',
          startEditing: true,
          builder: (context, node) => TextField(
            focusNode: node,
            decoration: InputDecoration(
              hintText: tr('Kanal, film ya da dizi ara'),
              border: InputBorder.none,
            ),
            onChanged: (v) => setState(() => _q = v),
          ),
        ),
      ),
      body: _q.trim().isEmpty
          ? const Center(child: Text('Aramak için yazmaya başla.'))
          : results.isEmpty
              ? const Center(child: Text('Sonuç bulunamadı.'))
              : ListView.builder(
                  itemCount: results.length,
                  itemBuilder: (_, i) =>
                      ItemTile(item: results[i], playlist: results),
                ),
    );
  }
}
