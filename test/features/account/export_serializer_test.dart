import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:cekgizi/core/config/app_config.dart';
import 'package:cekgizi/core/constants/app_strings.dart';
import 'package:cekgizi/features/account/domain/entities/export_document.dart';
import 'package:cekgizi/features/account/domain/services/export_serializer.dart';

Map<String, String> _xlsxEntries(ExportDocument document) {
  final archive = ZipDecoder().decodeBytes(document.bytes!);
  return {
    for (final file in archive.files)
      if (file.isFile) file.name: utf8.decode(file.content),
  };
}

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
          'sex': 'male',
          'created_at': '2025-01-02T00:00:00',
        },
        {
          'id': 'child-2',
          'nickname': 'Bila',
          'sex': 'female',
          'extra': ['a', 'b'],
        },
      ],
      'growth_measurements': [
        {
          'id': 'm1',
          'child_id': 'child-1',
          'measured_on': '2026-12-01',
          'weight_kg': 8.2,
          'length_height_cm': 74.5,
          'measure_mode': 'lying',
          'age_months': 11,
          'haz': -0.45,
          'waz': -0.2,
          'whz': -0.1,
          'status_haz': 'normal',
          'status_waz': 'normal',
          'status_whz': 'normal',
          'note': 'Timbang pagi, "sehat"',
          'created_at': '2026-12-01T10:00:00',
        },
        {
          'id': 'm2',
          'child_id': 'child-2',
          'measured_on': '2026-11-01',
          'weight_kg': 9.0,
          'length_height_cm': 75.0,
          'measure_mode': 'standing',
          'age_months': 10,
          'haz': 0.5,
          'waz': 1.2,
          'whz': 0.8,
          'status_haz': 'normal',
          'status_waz': 'risk_overweight',
          'status_whz': 'normal',
          'created_at': '2026-11-01T10:00:00',
        },
      ],
      'food_logs': [
        {
          'id': 'f1',
          'child_id': 'child-1',
          'eaten_at': '2026-12-22T07:30:00',
          'meal_type': 'breakfast',
          'source': 'scan',
          'items': [
            {
              'name': 'Nasi putih',
              'groups': ['grains_tubers'],
              'portion': 'sedang',
            },
            {
              'name': 'Telur ayam',
              'groups': ['eggs'],
              'portion': 'habis',
            },
          ],
          'groups': ['grains_tubers', 'eggs'],
          'created_at': '2026-12-22T07:31:00',
        },
      ],
      'chat_messages': [
        {
          'id': 'c1',
          'child_id': 'child-1',
          'role': 'user',
          'content': 'Halo, anak saya susah makan',
          'safety_flag': 'none',
          'created_at': '2026-12-22T08:10:00',
        },
        {
          'id': 'c2',
          'child_id': null,
          'role': 'assistant',
          'content': 'Halo,\nsayang',
          'safety_flag': 'refer_doctor',
          'created_at': '2026-12-22T08:11:00',
        },
      ],
      'user_consents': [
        {
          'id': 'consent-1',
          'user_id': 'user-1',
          'version': '3',
          'accepted_at': '2026-12-01T09:00:00',
        },
      ],
      'ai_usage': [
        {
          'user_id': 'user-1',
          'day': '2026-12-22',
          'scan_count': 1,
          'chat_count': 2,
        },
      ],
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
      expect(decoded['food_logs'], hasLength(1));
    });
  });

  group('ExportSerializer CSV', () {
    test('selalu satu berkas laporan dengan nama berstempel waktu', () {
      final documents = ExportSerializer.build(snapshot(), ExportFormat.csv);
      expect(documents, hasLength(1));
      final document = documents.single;
      expect(document.fileName, 'cekgizi-export-20261211-093005.csv');
      expect(document.mimeType, 'text/csv');
      expect(document.content.startsWith('\uFEFF'), isTrue);
      expect(document.content, contains('\r\n'));
    });

    test('metadata laporan terbaca dan memakai versi aplikasi', () {
      final document = ExportSerializer.build(
        snapshot(),
        ExportFormat.csv,
      ).single;
      final lines = document.content.replaceFirst('\uFEFF', '').split('\r\n');
      expect(lines[0], 'Laporan Data ${AppConfig.appName}');
      expect(lines[1], 'Waktu ekspor,11 Desember 2026 09:30');
      expect(lines[2], 'Versi aplikasi,${AppConfig.appVersion}');
    });

    test('semua bagian tampil walau tabel kosong', () {
      final document = ExportSerializer.build(
        ExportSnapshot(
          exportedAt: exportedAt,
          account: const {},
          tables: const {},
        ),
        ExportFormat.csv,
      ).single;
      for (final section in [
        AppStrings.exportCsvSectionChildren,
        AppStrings.exportCsvSectionMeasurements,
        AppStrings.exportCsvSectionFoodLogs,
        AppStrings.exportCsvSectionChat,
        AppStrings.exportCsvSectionConsents,
        AppStrings.exportCsvSectionAiUsage,
      ]) {
        expect(document.content, contains('\r\n$section\r\n'));
      }
      expect(
        RegExp(r'Belum ada data\.').allMatches(document.content).length,
        6,
      );
      expect(document.content, isNot(contains('Nama panggilan')));
    });

    test('profil anak: label Indonesia, usia dihitung, kutip di-escape', () {
      final document = ExportSerializer.build(
        snapshot(),
        ExportFormat.csv,
      ).single;
      final lines = document.content.replaceFirst('\uFEFF', '').split('\r\n');
      expect(lines, contains(AppStrings.exportCsvChildrenHeaders.join(',')));
      expect(
        lines,
        contains('"Arka, ""si kecil""",2 Januari 2025,Laki-laki,23'),
      );
      expect(lines, contains('Bila,,Perempuan,'));
    });

    test('pengukuran: nama anak, cara ukur, status resmi, catatan', () {
      final document = ExportSerializer.build(
        snapshot(),
        ExportFormat.csv,
      ).single;
      final lines = document.content.replaceFirst('\uFEFF', '').split('\r\n');
      expect(lines, contains(AppStrings.exportCsvMeasurementHeaders.join(',')));
      // Diurutkan dari tanggal ukur paling awal.
      expect(
        lines,
        contains(
          'Bila,1 November 2026,10,9.0,75.0,Berdiri,'
          '0.5,Normal,1.2,Risiko berat badan lebih,0.8,Gizi baik,',
        ),
      );
      expect(
        lines,
        contains(
          '"Arka, ""si kecil""",1 Desember 2026,11,8.2,74.5,'
          'Terlentang,-0.45,Normal,-0.2,Berat badan normal,-0.1,'
          'Gizi baik,"Timbang pagi, ""sehat"""',
        ),
      );
    });

    test('catatan makan: satu baris per item dengan label terbaca', () {
      final document = ExportSerializer.build(
        snapshot(),
        ExportFormat.csv,
      ).single;
      final lines = document.content.replaceFirst('\uFEFF', '').split('\r\n');
      expect(lines, contains(AppStrings.exportCsvFoodLogHeaders.join(',')));
      expect(
        lines,
        contains(
          '"Arka, ""si kecil""",22 Desember 2026,07:30,Sarapan,'
          'Pindai foto,Nasi putih,Sedang,Makanan pokok',
        ),
      );
      expect(
        lines,
        contains(
          '"Arka, ""si kecil""",22 Desember 2026,07:30,Sarapan,'
          'Pindai foto,Telur ayam,Habis,Telur',
        ),
      );
    });

    test('chat: peran, status, nama umum, dan baris baru di dalam sel', () {
      final document = ExportSerializer.build(
        snapshot(),
        ExportFormat.csv,
      ).single;
      final lines = document.content.replaceFirst('\uFEFF', '').split('\r\n');
      expect(lines, contains(AppStrings.exportCsvChatHeaders.join(',')));
      expect(
        lines,
        contains(
          '"Arka, ""si kecil""",22 Desember 2026,08:10,Pengguna,'
          '"Halo, anak saya susah makan",Normal',
        ),
      );
      expect(
        lines,
        contains(
          'Umum,22 Desember 2026,08:11,Asisten,'
          '"Halo,\nsayang",Perlu rujukan',
        ),
      );
    });

    test('persetujuan dan pemakaian AI ikut terbaca', () {
      final document = ExportSerializer.build(
        snapshot(),
        ExportFormat.csv,
      ).single;
      final lines = document.content.replaceFirst('\uFEFF', '').split('\r\n');
      expect(lines, contains('3,1 Desember 2026 09:00'));
      expect(lines, contains('22 Desember 2026,1,2'));
    });

    test('baris diurutkan stabil berdasarkan tanggal', () {
      final document = ExportSerializer.build(
        ExportSnapshot(
          exportedAt: exportedAt,
          account: const {},
          tables: {
            'food_logs': [
              {
                'child_id': 'child-1',
                'eaten_at': '2026-12-22T18:00:00',
                'meal_type': 'dinner',
                'source': 'manual',
                'items': [
                  {
                    'name': 'Makan malam',
                    'groups': ['grains_tubers'],
                  },
                ],
              },
              {
                'child_id': 'child-1',
                'eaten_at': '2026-12-22T07:00:00',
                'meal_type': 'breakfast',
                'source': 'manual',
                'items': [
                  {
                    'name': 'Sarapan pagi',
                    'groups': ['grains_tubers'],
                  },
                ],
              },
            ],
          },
        ),
        ExportFormat.csv,
      ).single;
      expect(
        document.content.indexOf('Sarapan pagi'),
        lessThan(document.content.indexOf('Makan malam')),
      );
    });
  });

  group('ExportSerializer XLSX', () {
    test('satu berkas Excel berisi tujuh sheet dalam struktur OOXML', () {
      final documents = ExportSerializer.build(snapshot(), ExportFormat.xlsx);
      expect(documents, hasLength(1));
      final document = documents.single;
      expect(document.fileName, 'cekgizi-export-20261211-093005.xlsx');
      expect(
        document.mimeType,
        'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
      );
      expect(document.content, isEmpty);
      expect(document.isBinary, isTrue);
      expect(document.bytes, isNotNull);
      expect(document.bytes!.sublist(0, 2), [0x50, 0x4B]);

      final entries = _xlsxEntries(document);
      expect(
        entries.keys,
        containsAll([
          '[Content_Types].xml',
          '_rels/.rels',
          'docProps/core.xml',
          'docProps/app.xml',
          'xl/workbook.xml',
          'xl/_rels/workbook.xml.rels',
          'xl/styles.xml',
          for (var i = 1; i <= 7; i++) 'xl/worksheets/sheet$i.xml',
        ]),
      );
      final workbook = entries['xl/workbook.xml']!;
      for (final name in [
        AppStrings.exportXlsxSheetSummary,
        AppStrings.exportXlsxSheetChildren,
        AppStrings.exportXlsxSheetMeasurements,
        AppStrings.exportXlsxSheetFoodLogs,
        AppStrings.exportXlsxSheetChat,
        AppStrings.exportXlsxSheetConsents,
        AppStrings.exportXlsxSheetAiUsage,
      ]) {
        expect(workbook, contains('name="$name"'));
      }
    });

    test('sheet ringkasan memuat metadata dan jumlah baris tiap bagian', () {
      final entries = _xlsxEntries(
        ExportSerializer.build(snapshot(), ExportFormat.xlsx).single,
      );
      final summary = entries['xl/worksheets/sheet1.xml']!;
      expect(summary, contains('Laporan Data ${AppConfig.appName}'));
      expect(summary, contains('11 Desember 2026 09:30'));
      expect(summary, contains(AppConfig.appVersion));
      expect(summary, contains(AppStrings.exportXlsxSummarySection));
      expect(summary, contains('<v>2</v>'));
      expect(summary, contains('<v>1</v>'));
      expect(summary, isNot(contains('<autoFilter')));
    });

    test('sheet tabel: header beku, lebar kolom mengikuti isi, angka asli', () {
      final entries = _xlsxEntries(
        ExportSerializer.build(snapshot(), ExportFormat.xlsx).single,
      );
      final children = entries['xl/worksheets/sheet2.xml']!;
      expect(
        children,
        contains(
          '<pane ySplit="1" topLeftCell="A2" activePane="bottomLeft" '
          'state="frozen"/>',
        ),
      );
      expect(children, contains('<autoFilter ref="A1:D3"/>'));
      expect(children, contains('Nama panggilan'));
      expect(children, contains('Arka, &quot;si kecil&quot;'));
      expect(children, contains('Laki-laki'));
      expect(children, contains('<c r="D2" s="3"><v>23</v></c>'));
      // Kolom A mengikuti nama terpanjang (16 karakter + padding 2,5).
      expect(
        children,
        contains('<col min="1" max="1" width="18.50" customWidth="1"/>'),
      );
      // Kolom D mengikuti header "Usia saat ekspor (bulan)" (24 + 2,5).
      expect(
        children,
        contains('<col min="4" max="4" width="26.50" customWidth="1"/>'),
      );

      final measurements = entries['xl/worksheets/sheet3.xml']!;
      expect(measurements, contains('Panjang/Tinggi (cm)'));
      expect(measurements, contains('<c r="D2" s="3"><v>9.0</v></c>'));
      expect(measurements, contains('Berdiri'));
      expect(measurements, contains('Risiko berat badan lebih'));
      expect(measurements, contains('Timbang pagi, &quot;sehat&quot;'));
    });

    test('teks chat: baris baru jadi line break Excel dan label aman', () {
      final entries = _xlsxEntries(
        ExportSerializer.build(snapshot(), ExportFormat.xlsx).single,
      );
      final chat = entries['xl/worksheets/sheet5.xml']!;
      expect(chat, contains('Halo, anak saya susah makan'));
      expect(chat, contains('Halo,&#10;sayang'));
      expect(chat, contains('Perlu rujukan'));
      expect(chat, contains('Pengguna'));
      expect(chat, contains('Umum'));
    });

    test('teks panjang dibatasi lebarnya lalu dibungkus tinggi baris', () {
      final longMessage = List.filled(30, 'anak susah makan').join(' ');
      final document = ExportSerializer.build(
        ExportSnapshot(
          exportedAt: exportedAt,
          account: const {},
          tables: {
            'children': [
              {
                'id': 'child-1',
                'nickname': 'Arka',
                'birth_date': '2025-01-02',
                'sex': 'male',
              },
            ],
            'chat_messages': [
              {
                'child_id': 'child-1',
                'role': 'user',
                'content': longMessage,
                'safety_flag': 'none',
                'created_at': '2026-12-22T08:10:00',
              },
            ],
          },
        ),
        ExportFormat.xlsx,
      ).single;
      final chat = _xlsxEntries(document)['xl/worksheets/sheet5.xml']!;
      expect(
        chat,
        contains('<col min="5" max="5" width="58.00" customWidth="1"/>'),
      );
      expect(chat, contains('<row r="2" ht="153.0" customHeight="1">'));
    });

    test(
      'snapshot kosong: semua sheet tetap ada dan berisi penanda kosong',
      () {
        final document = ExportSerializer.build(
          ExportSnapshot(
            exportedAt: exportedAt,
            account: const {},
            tables: const {},
          ),
          ExportFormat.xlsx,
        ).single;
        final entries = _xlsxEntries(document);
        for (var i = 2; i <= 7; i++) {
          final sheet = entries['xl/worksheets/sheet$i.xml']!;
          expect(sheet, contains(AppStrings.exportCsvNoData));
          expect(sheet, isNot(contains('<autoFilter')));
        }
      },
    );
  });
}
