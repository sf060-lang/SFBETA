import '../models/models.dart';

final _quality = RegExp(
    r'\b(4k|uhd|fhd|qhd|hd|sd|2160p?|1080p?|720p?|480p?|hevc|x26[45]|h\.?26[45]|hdr10?|hdr)\b',
    caseSensitive: false);

String _key(String name) => name
    .replaceAll(_quality, ' ')
    .toLowerCase()
    .replaceAll(RegExp(r'[^\p{L}\p{N}]+', unicode: true), ' ')
    .trim();

/// Aynı filmin listedeki başka kalitedeki kopyaları (ör. 4K ve FHD).
List<MediaItem> otherVersions(MediaItem item, Iterable<MediaItem> all) {
  final key = _key(item.name);
  if (key.isEmpty) return const [];
  return [
    for (final i in all)
      if (i.type == item.type &&
          i.url != item.url &&
          i.name != item.name &&
          _key(i.name) == key)
        i
  ];
}

/// Çözünürlüğün yaygın adı.
String resolutionLabel(int width, int height) {
  final name = width >= 3200 || height >= 2000
      ? '4K'
      : width >= 1800 || height >= 1000
          ? 'Full HD'
          : width >= 1200 || height >= 700
              ? 'HD'
              : 'SD';
  return '$name ($width×$height)';
}
