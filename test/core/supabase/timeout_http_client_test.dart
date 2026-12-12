import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:cekgizi/core/supabase/timeout_http_client.dart';

void main() {
  group('TimeoutHttpClient', () {
    test('meneruskan respons cepat apa adanya', () async {
      final inner = MockClient((request) async {
        return http.Response('halo', 200);
      });
      final client = TimeoutHttpClient(
        inner,
        timeout: const Duration(seconds: 5),
      );
      addTearDown(client.close);

      final response = await client.send(
        http.Request('GET', Uri.parse('https://contoh.invalid/')),
      );

      expect(response.statusCode, 200);
      expect(await response.stream.bytesToString(), 'halo');
    });

    test(
      'request yang menggantung berakhir sebagai TimeoutException',
      () async {
        final inner = MockClient((request) async {
          await Future<void>.delayed(const Duration(milliseconds: 200));
          return http.Response('terlambat', 200);
        });
        final client = TimeoutHttpClient(
          inner,
          timeout: const Duration(milliseconds: 20),
        );
        addTearDown(client.close);

        await expectLater(
          client.send(
            http.Request('GET', Uri.parse('https://contoh.invalid/')),
          ),
          throwsA(isA<TimeoutException>()),
        );
      },
    );
  });
}
