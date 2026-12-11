import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'package:cekgizi/features/account/domain/entities/export_document.dart';
import 'package:cekgizi/features/account/domain/services/export_serializer.dart';

void main() {
  final exportedAt = DateTime(2026, 12, 11, 9, 30, 5);

  ExportSnapshot snapshot() => ExportSnapshot(
    exportedAt: exportedAt,
    account: const {
      'user_id': 'user-1',
      'email': 'ibu@contoh.id',
      'is_anonymous': false,
    },
    tables: {
      'children': [
        {
          'id': 'child-1',
          'nickname': 'Arka, "si kecil"',
          'birth_date': '2025-01-02',
        },
        {
          'id': 'child-2',
          'nickname': 'Bila',
          'sex': 'female',
          'extra': ['a', 'b'],
        },
      ],
      'food_logs': const [],
    },
  );

  group('ExportSerializer JSON', () {
    test('satu berkas berisi akun + semua tabel', () {
      final documents = ExportSerializer.build(snapshot(), ExportFormat.json);
      expect(documents, hasLength(1));
      final document = documents.single;
      expect(document.fileName, 'cekgizi-export-20261211-093005.json');
      expect(document.mimeType, 'application/json');

      final decoded = jsonDecode(document.content) as Map<String, dynamic>;
      expect(decoded['app'], 'CekGizi');
      expect(decoded['format_version'], 1);
      expect(decoded['exported_at'], isA<String>());
      expect(decoded['account'], containsPair('user_id', 'user-1'));
      expect(decoded['children'], hasLength(2));
      expect(decoded['food_logs'], isEmpty);
    });
  });

  group('ExportSerializer CSV', () {
    test('satu berkas per tabel dengan nama file berstempel waktu', () {
      final documents = ExportSerializer.build(snapshot(), ExportFormat.csv);
      expect(documents, hasLength(2));
      expect(
        documents.map((d) => d.fileName),
        containsAll([
          'cekgizi-children-20261211-093005.csv',
          'cekgizi-food_logs-20261211-093005.csv',
        ]),
      );
      expect(documents.every((d) => d.mimeType == 'text/csv'), isTrue);
    });

    test('kolom pilihan lebih dulu, sisa alfabetis, nilai di-escape', () {
      final children = ExportSerializer.build(
        snapshot(),
        ExportFormat.csv,
      ).firstWhere((d) => d.fileName.contains('children'));
      final lines = children.content.trimRight().split('\n');
      expect(lines.first, 'id,nickname,birth_date,sex,extra');
      expect(lines[1], 'child-1,"Arka, ""si kecil""",2025-01-02,,');
      expect(lines[2], 'child-2,Bila,,female,"[""a"",""b""]"');
    });

    test('sel dengan baris baru dan koma tetap satu baris CSV', () {
      final documents = ExportSerializer.build(
        ExportSnapshot(
          exportedAt: exportedAt,
          account: const {},
          tables: {
            'chat_messages': [
              {'id': 'm1', 'content': 'Halo,\nsayang'},
            ],
          },
        ),
        ExportFormat.csv,
      );
      final content = documents.single.content;
      expect(content.split('\n').first, 'id,content');
      expect(content, contains('"Halo,\nsayang"'));
    });

    test('tabel kosong tetap punya header yang bermakna', () {
      final food = ExportSerializer.build(
        snapshot(),
        ExportFormat.csv,
      ).firstWhere((d) => d.fileName.contains('food_logs'));
      expect(
        food.content.trim(),
        ExportSerializer.preferredColumns['food_logs']!.join(','),
      );
    });
  });
}
