import 'dart:convert';

import 'package:flutter/services.dart';

/// Bir sürümde değişenler (yenilikler.json).
class Release {
  final String version;
  final List<String> changes;
  const Release(this.version, this.changes);
}

/// En yeni sürüm başta olacak şekilde okur.
List<Release> parseReleases(String source) => [
      for (final r in jsonDecode(source) as List)
        Release('${(r as Map)['surum']}',
            [for (final c in r['degisenler'] as List) '$c'])
    ];

Future<List<Release>> loadReleases() async =>
    parseReleases(await rootBundle.loadString('yenilikler.json'));

/// [seen] sürümünden sonra gelen yenilikler.
///
/// [seen] null ise uygulama bu özellikten önceki bir sürümden güncellenmiştir;
/// yalnızca kurulu sürümün yenilikleri gösterilir.
List<Release> releasesSince(
    List<Release> all, String current, String? seen) {
  if (seen == current) return const [];
  final from = all.indexWhere((r) => r.version == current);
  if (from < 0) return const [];
  final to = seen == null ? -1 : all.indexWhere((r) => r.version == seen);
  return all.sublist(from, to > from ? to : from + 1);
}
