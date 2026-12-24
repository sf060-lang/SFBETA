import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:sfbeta/screens/pick_watch_screen.dart';
import 'package:sfbeta/services/free_movies.dart';

http.Response _json(Object o) => http.Response.bytes(
    utf8.encode(jsonEncode(o)), 200,
    headers: {'content-type': 'application/json'});

void main() {
  test('yalnızca açık lisanslı filmler istenir', () {
    final q = FreeMovies.queryFor('Şarlo: "AND" (x)', filmPeriods[1]);
    expect(q, contains('licenseurl:(*publicdomain* OR *creativecommons*)'));
    expect(q, contains('title:(şarlo and x)'));
    expect(q, contains('year:[1890 TO 1929]'));
  });

  test('arama sonucu ve oynatılacak dosya okunur', () async {
    final m = FreeMovies(client: MockClient((r) async {
      if (r.url.path == '/advancedsearch.php') {
        expect(r.url.queryParametersAll['fl[]'], contains('title'));
        return _json({
          'response': {
            'docs': [
              {'identifier': 'film_1', 'title': 'Metropolis', 'year': 1927},
              {'identifier': 'film_2'}
            ]
          }
        });
      }
      expect(r.url.path, '/metadata/film_1');
      return _json({
        'files': [
          {'name': 'a.ogv', 'size': '900'},
          {'name': 'kucuk.mp4', 'size': '100'},
          {'name': 'alt/büyük film.mp4', 'size': '500'},
          {'name': 'dev.mp4', 'size': '9000000000'},
        ]
      });
    }));
    final found = await m.search('metropolis');
    expect(found.first.label, 'Metropolis (1927)');
    expect(found.last.title, 'film_2');
    expect('${await m.streamFor(found.first)}',
        'https://archive.org/download/film_1/alt/b%C3%BCy%C3%BCk%20film.mp4');
  });

  test('platform bağlantısında arama metni kodlanır', () {
    expect('${watchPlatforms[1].link('kış uykusu')}',
        contains('search_query=k%C4%B1%C5%9F+uykusu'));
  });

  for (final size in const [Size(360, 740), Size(1280, 720)]) {
    testWidgets('SEÇ İZLE ekranı filmleri gösterir (${size.width.toInt()})',
        (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(MaterialApp(
          home: PickWatchScreen(
              movies: FreeMovies(
                  client: MockClient((_) async => _json({
                        'response': {
                          'docs': [
                            {'identifier': 'f', 'title': 'Metropolis'}
                          ]
                        }
                      }))))));
      await tester.pumpAndSettle();
      expect(find.text('YouTube'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('Metropolis'), 200,
          scrollable: find.byType(Scrollable).first);
      expect(find.text('Metropolis'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
