import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:cekgizi/core/errors/domain_exceptions.dart';
import 'package:cekgizi/features/meals/data/models/food_item_model.dart';
import 'package:cekgizi/features/meals/data/repositories/food_catalog_repository_impl.dart';
import 'package:cekgizi/features/meals/domain/entities/food_item.dart';
import 'package:cekgizi/features/meals/domain/services/dietary_diversity.dart';
import 'package:cekgizi/features/meals/domain/services/food_catalog.dart';

FoodItem food(
  String id,
  String name, {
  List<String> aliases = const [],
  List<String> groups = const ['grains_tubers'],
}) => FoodItem(id: id, name: name, aliases: aliases, groups: groups);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('FoodCatalog.search', () {
    final foods = [
      food('nasi-putih', 'Nasi Putih', aliases: ['nasi']),
      food('nasi-merah', 'Nasi Merah', aliases: ['beras merah']),
      food('nasi-tim', 'Nasi Tim'),
      food('tempe', 'Tempe', aliases: ['kedelai']),
      food('tempe-goreng', 'Tempe Goreng'),
      food('tempe-bacem', 'Tempe Bacem'),
      food('tahu', 'Tahu', aliases: ['tahu putih']),
    ];

    test('query kosong tidak menampilkan seluruh katalog', () {
      expect(FoodCatalog.search(foods, ''), isEmpty);
      expect(FoodCatalog.search(foods, '   '), isEmpty);
    });

    test('nama persis diurutkan sebelum awalan dan mengandung', () {
      final result = FoodCatalog.search(foods, 'tempe');
      expect(result.first.name, 'Tempe');
      expect(result.map((f) => f.name), containsAll(<String>[
        'Tempe Goreng',
        'Tempe Bacem',
      ]));
    });

    test('alias ikut dicari', () {
      final result = FoodCatalog.search(foods, 'kedelai');
      expect(result.single.name, 'Tempe');
      expect(FoodCatalog.search(foods, 'beras merah').single.name, 'Nasi Merah');
    });

    test('tidak peka huruf besar/kecil dan spasi berlebih', () {
      expect(FoodCatalog.search(foods, '  NASI   PUTIH ').first.name,
          'Nasi Putih');
    });

    test('hasil dibatasi limit', () {
      expect(FoodCatalog.search(foods, 'nasi', limit: 2).length, 2);
      expect(FoodCatalog.search(foods, 'nasi', limit: 100).length, 3);
    });

    test('tidak ada hasil untuk kata asing', () {
      expect(FoodCatalog.search(foods, 'sushi'), isEmpty);
    });

    test('setiap item ditemukan lewat namanya sendiri', () {
      for (final item in foods) {
        expect(
          FoodCatalog.search(foods, item.name),
          contains(item),
          reason: item.name,
        );
      }
    });
  });

  group('FoodCatalogLoader (berkas asli)', () {
    late List<FoodItem> items;

    setUpAll(() async {
      final contents = await rootBundle.loadString(
        FoodCatalogRepositoryImpl.assetPath,
      );
      items = FoodCatalogLoader.fromJsonString(contents);
    });

    test('minimal 120 pangan, id unik dan slug', () {
      expect(items.length, greaterThanOrEqualTo(120));
      expect(items.map((f) => f.id).toSet().length, items.length);
      for (final item in items) {
        expect(RegExp(r'^[a-z0-9]+(-[a-z0-9]+)*$').hasMatch(item.id), isTrue,
            reason: item.id);
      }
    });

    test('semua kelompok adalah kode resmi PRD §3.7', () {
      for (final item in items) {
        for (final code in item.groups) {
          expect(FoodGroup.fromCode(code), isNotNull, reason: item.id);
        }
      }
    });

    test('nama unik dan tidak kosong', () {
      expect(items.map((f) => f.name.toLowerCase()).toSet().length,
          items.length);
      expect(items.every((f) => f.name.trim().isNotEmpty), isTrue);
    });

    test('setiap pangan ditemukan lewat namanya (tanpa batas hasil)', () {
      for (final item in items) {
        expect(
          FoodCatalog.search(items, item.name, limit: 1000),
          contains(item),
          reason: item.name,
        );
      }
    });

    test('setiap alias menemukan pangannya', () {
      for (final item in items) {
        for (final alias in item.aliases) {
          expect(
            FoodCatalog.search(items, alias, limit: 1000),
            contains(item),
            reason: '${item.name}: $alias',
          );
        }
      }
    });

    test('belum ditinjau: penanda UI tetap diperlukan', () {
      expect(items.every((f) => f.isReviewed), isFalse);
    });

    test('pangan tanpa kelompok tetap terbaca (mis. garam)', () {
      final salt = items.where((f) => f.id == 'garam').toList();
      expect(salt, hasLength(1));
      expect(salt.single.groups, isEmpty);
    });
  });

  group('FoodCatalogLoader (berkas korup ditolak)', () {
    void rejects(String json, [String? reason]) {
      expect(
        () => FoodCatalogLoader.fromJsonString(json),
        throwsA(isA<InvalidReferenceDataException>()),
        reason: reason,
      );
    }

    String item({
      String id = 'nasi',
      String name = 'Nasi',
      String aliases = '[]',
      String groups = '["grains_tubers"]',
      String extra = '',
    }) =>
        '{"id":"$id","name":"$name","aliases":$aliases,"groups":$groups$extra}';

    test('JSON tidak valid', () => rejects('{bukan json'));
    test('akar bukan array', () => rejects('{"id":"nasi"}'));
    test('daftar kosong', () => rejects('[]'));
    test('item bukan objek', () => rejects('[1]'));
    test('field wajib hilang', () {
      rejects('[{"id":"nasi","name":"Nasi","aliases":[]}]');
    });
    test('id bukan slug', () => rejects('[${item(id: 'Nasi Putih')}]'));
    test('id duplikat', () {
      rejects('[${item()},${item(name: 'Nasi Lain')}]');
    });
    test('nama duplikat', () {
      rejects('[${item()},${item(id: 'nasi-2')}]');
    });
    test('kelompok tak dikenal', () {
      rejects('[${item(groups: '["pizza"]')}]');
    });
    test('kelompok duplikat', () {
      rejects('[${item(groups: '["eggs","eggs"]')}]');
    });
    test('alias kosong', () => rejects('[${item(aliases: '["  "]')}]'));
    test('alias duplikat', () {
      rejects('[${item(aliases: '["nasi","NASI"]')}]');
    });
    test('tanggal tinjauan tidak valid', () {
      rejects('[${item(extra: ',"reviewed_on":"2026-13-40"')}]');
    });
  });
}
