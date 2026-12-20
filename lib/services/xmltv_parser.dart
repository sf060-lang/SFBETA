import 'package:xml/xml_events.dart';

import '../models/models.dart';

/// XMLTV yayın rehberi ayrıştırıcısı. Büyük dosyalar için olay tabanlı okur.
class XmltvParser {
  /// channelId -> başlangıç saatine göre sıralı programlar.
  static Map<String, List<EpgProgram>> parse(String xml,
      {DateTime? from, DateTime? to}) {
    final result = <String, List<EpgProgram>>{};
    String? channel;
    DateTime? start;
    DateTime? stop;
    String? title;
    String? desc;
    String? currentTag;
    final buffer = StringBuffer();

    for (final event in parseEvents(xml)) {
      if (event is XmlStartElementEvent) {
        if (event.name == 'programme') {
          String? attr(String n) {
            for (final a in event.attributes) {
              if (a.name == n) return a.value;
            }
            return null;
          }

          channel = attr('channel');
          start = parseTime(attr('start'));
          stop = parseTime(attr('stop'));
          title = null;
          desc = null;
          if (event.isSelfClosing) channel = null;
        } else if (channel != null &&
            (event.name == 'title' || event.name == 'desc')) {
          currentTag = event.name;
          buffer.clear();
        }
      } else if (event is XmlTextEvent || event is XmlCDATAEvent) {
        if (currentTag != null) {
          buffer.write(event is XmlTextEvent
              ? event.value
              : (event as XmlCDATAEvent).value);
        }
      } else if (event is XmlEndElementEvent) {
        if (event.name == 'title' && currentTag == 'title') {
          title ??= buffer.toString().trim();
          currentTag = null;
        } else if (event.name == 'desc' && currentTag == 'desc') {
          desc ??= buffer.toString().trim();
          currentTag = null;
        } else if (event.name == 'programme') {
          if (channel != null && start != null && stop != null) {
            final inRange = (to == null || start.isBefore(to)) &&
                (from == null || stop.isAfter(from));
            if (inRange) {
              result.putIfAbsent(channel, () => []).add(EpgProgram(
                    channelId: channel,
                    title: title ?? '',
                    description: desc,
                    start: start,
                    stop: stop,
                  ));
            }
          }
          channel = null;
        }
      }
    }
    for (final list in result.values) {
      list.sort((a, b) => a.start.compareTo(b.start));
    }
    return result;
  }

  /// "20261220093000 +0300" biçimini UTC zamana çevirir.
  static DateTime? parseTime(String? s) {
    if (s == null) return null;
    final m = RegExp(r'^(\d{4})(\d{2})(\d{2})(\d{2})(\d{2})(\d{2})?\s*([+-]\d{4})?')
        .firstMatch(s.trim());
    if (m == null) return null;
    final t = DateTime.utc(
      int.parse(m.group(1)!),
      int.parse(m.group(2)!),
      int.parse(m.group(3)!),
      int.parse(m.group(4)!),
      int.parse(m.group(5)!),
      int.parse(m.group(6) ?? '0'),
    );
    final off = m.group(7);
    if (off == null) return t;
    final sign = off.startsWith('-') ? -1 : 1;
    final minutes =
        int.parse(off.substring(1, 3)) * 60 + int.parse(off.substring(3, 5));
    return t.subtract(Duration(minutes: sign * minutes));
  }
}
