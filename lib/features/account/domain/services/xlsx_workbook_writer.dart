import 'dart:typed_data';

import 'package:archive/archive.dart';

/// Satu lembar kerja yang siap ditulis ke workbook Excel (`.xlsx`).
///
/// [rows] berisi nilai sel apa adanya: `String` ditulis sebagai teks,
/// `num` sebagai angka Excel, dan `null`/string kosong sebagai sel kosong.
final class XlsxSheet {
  const XlsxSheet({
    required this.name,
    required this.rows,
    this.headerRowIndexes = const {},
    this.titleRowIndexes = const {},
    this.boldRowIndexes = const {},
    this.freezeRows = 0,
    this.autoFilter = false,
    this.maxColumnWidth = 46,
  });

  final String name;
  final List<List<Object?>> rows;

  /// Baris header tabel (latar hijau, teks putih, dibungkus bila panjang).
  final Set<int> headerRowIndexes;

  /// Baris judul besar (dipakai sheet ringkasan).
  final Set<int> titleRowIndexes;

  /// Baris teks tebal tanpa border (subjudul sheet ringkasan).
  final Set<int> boldRowIndexes;

  /// Jumlah baris teratas yang dibekukan saat digulir.
  final int freezeRows;

  /// Pasang filter otomatis pada baris header (hanya bila ada data).
  final bool autoFilter;

  /// Batas lebar kolom (satuan karakter Excel) sebelum teks dibungkus.
  final double maxColumnWidth;
}

/// Menulis workbook Excel (Office Open XML) multi-sheet dalam satu berkas.
///
/// Fitur yang dipakai sengaja dibuat minimal agar kompatibel luas:
/// - satu workbook berisi banyak sheet (satu tabel per sheet),
/// - lebar kolom dihitung dari teks terpanjang pada tiap kolom,
/// - baris header hijau, dibekukan, dan bisa difilter,
/// - baris belang halus, border tipis, dan teks panjang di-wrap dengan
///   tinggi baris yang dihitung agar isi tidak terpotong,
/// - angka ditulis sebagai sel angka Excel, bukan teks.
abstract final class XlsxWorkbookWriter {
  const XlsxWorkbookWriter._();

  static const _xmlHeader =
      '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>';

  static const _spreadsheetNamespace =
      'http://schemas.openxmlformats.org/spreadsheetml/2006/main';
  static const _relationshipNamespace =
      'http://schemas.openxmlformats.org/officeDocument/2006/relationships';

  static Uint8List build({
    required List<XlsxSheet> sheets,
    required DateTime createdAt,
    required String creator,
  }) {
    if (sheets.isEmpty) {
      throw ArgumentError.value(sheets, 'sheets', 'minimal satu sheet');
    }
    final archive = Archive();
    archive.add(
      ArchiveFile.string('[Content_Types].xml', _contentTypes(sheets.length)),
    );
    archive.add(ArchiveFile.string('_rels/.rels', _rootRels()));
    archive.add(
      ArchiveFile.string('docProps/core.xml', _coreProps(createdAt, creator)),
    );
    archive.add(ArchiveFile.string('docProps/app.xml', _appProps(creator)));
    archive.add(ArchiveFile.string('xl/workbook.xml', _workbook(sheets)));
    archive.add(
      ArchiveFile.string(
        'xl/_rels/workbook.xml.rels',
        _workbookRels(sheets.length),
      ),
    );
    archive.add(ArchiveFile.string('xl/styles.xml', _styles));
    for (var i = 0; i < sheets.length; i++) {
      archive.add(
        ArchiveFile.string(
          'xl/worksheets/sheet${i + 1}.xml',
          _worksheet(sheets[i], index: i),
        ),
      );
    }
    return ZipEncoder().encodeBytes(archive, modified: createdAt.toUtc());
  }

  static String _contentTypes(int sheetCount) {
    final buffer = StringBuffer(_xmlHeader)
      ..write(
        '<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">',
      )
      ..write(
        '<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>',
      )
      ..write('<Default Extension="xml" ContentType="application/xml"/>')
      ..write(
        '<Override PartName="/xl/workbook.xml" '
        'ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml"/>',
      )
      ..write(
        '<Override PartName="/xl/styles.xml" '
        'ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.styles+xml"/>',
      )
      ..write(
        '<Override PartName="/docProps/core.xml" '
        'ContentType="application/vnd.openxmlformats-package.core-properties+xml"/>',
      )
      ..write(
        '<Override PartName="/docProps/app.xml" '
        'ContentType="application/vnd.openxmlformats-officedocument.extended-properties+xml"/>',
      );
    for (var i = 1; i <= sheetCount; i++) {
      buffer.write(
        '<Override PartName="/xl/worksheets/sheet$i.xml" '
        'ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/>',
      );
    }
    buffer.write('</Types>');
    return buffer.toString();
  }

  static String _rootRels() =>
      '$_xmlHeader'
      '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
      '<Relationship Id="rId1" '
      'Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" '
      'Target="xl/workbook.xml"/>'
      '<Relationship Id="rId2" '
      'Type="http://schemas.openxmlformats.org/package/2006/relationships/metadata/core-properties" '
      'Target="docProps/core.xml"/>'
      '<Relationship Id="rId3" '
      'Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/extended-properties" '
      'Target="docProps/app.xml"/>'
      '</Relationships>';

  static String _coreProps(DateTime createdAt, String creator) {
    final timestamp = createdAt.toUtc().toIso8601String();
    final name = _escapeXml(_cleanXml(creator));
    return '$_xmlHeader'
        '<cp:coreProperties '
        'xmlns:cp="http://schemas.openxmlformats.org/package/2006/metadata/core-properties" '
        'xmlns:dc="http://purl.org/dc/elements/1.1/" '
        'xmlns:dcterms="http://purl.org/dc/terms/" '
        'xmlns:dcmitype="http://purl.org/dc/dcmitype/" '
        'xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance">'
        '<dc:creator>$name</dc:creator>'
        '<cp:lastModifiedBy>$name</cp:lastModifiedBy>'
        '<dcterms:created xsi:type="dcterms:W3CDTF">$timestamp</dcterms:created>'
        '<dcterms:modified xsi:type="dcterms:W3CDTF">$timestamp</dcterms:modified>'
        '</cp:coreProperties>';
  }

  static String _appProps(String creator) {
    final name = _escapeXml(_cleanXml(creator));
    return '$_xmlHeader'
        '<Properties '
        'xmlns="http://schemas.openxmlformats.org/officeDocument/2006/extended-properties" '
        'xmlns:vt="http://schemas.openxmlformats.org/officeDocument/2006/docPropsVTypes">'
        '<Application>$name</Application>'
        '</Properties>';
  }

  static String _workbook(List<XlsxSheet> sheets) {
    final buffer = StringBuffer(_xmlHeader)
      ..write('<workbook xmlns="$_spreadsheetNamespace" ')
      ..write('xmlns:r="$_relationshipNamespace">')
      ..write(
        '<bookViews><workbookView xWindow="0" yWindow="0" '
        'windowWidth="24000" windowHeight="12000"/></bookViews>',
      )
      ..write('<sheets>');
    for (var i = 0; i < sheets.length; i++) {
      final name = _escapeXml(_cleanXml(sheets[i].name));
      buffer.write(
        '<sheet name="$name" sheetId="${i + 1}" r:id="rId${i + 1}"/>',
      );
    }
    buffer
      ..write('</sheets>')
      ..write('<calcPr calcId="191029"/>')
      ..write('</workbook>');
    return buffer.toString();
  }

  static String _workbookRels(int sheetCount) {
    final buffer = StringBuffer(_xmlHeader)
      ..write(
        '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">',
      );
    for (var i = 1; i <= sheetCount; i++) {
      buffer.write(
        '<Relationship Id="rId$i" '
        'Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet" '
        'Target="worksheets/sheet$i.xml"/>',
      );
    }
    buffer
      ..write(
        '<Relationship Id="rId${sheetCount + 1}" '
        'Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles" '
        'Target="styles.xml"/>',
      )
      ..write('</Relationships>');
    return buffer.toString();
  }

  static String _worksheet(XlsxSheet sheet, {required int index}) {
    final rows = sheet.rows;
    final rowCount = rows.length;
    final columnCount = rows.fold<int>(
      0,
      (max, row) => row.length > max ? row.length : max,
    );
    final widths = _columnWidths(sheet, columnCount);
    final lastColumn = columnCount == 0 ? 'A' : _columnName(columnCount - 1);
    final dimension = rowCount == 0 ? 'A1' : 'A1:$lastColumn$rowCount';

    final buffer = StringBuffer(_xmlHeader)
      ..write('<worksheet xmlns="$_spreadsheetNamespace">')
      ..write('<sheetPr><pageSetUpPr fitToPage="1"/></sheetPr>')
      ..write('<dimension ref="$dimension"/>')
      ..write('<sheetViews><sheetView')
      ..write(index == 0 ? ' tabSelected="1"' : '')
      ..write(' workbookViewId="0">');
    final freeze = sheet.freezeRows;
    if (freeze > 0 && freeze < rowCount) {
      final topLeft = 'A${freeze + 1}';
      buffer
        ..write(
          '<pane ySplit="$freeze" topLeftCell="$topLeft" '
          'activePane="bottomLeft" state="frozen"/>',
        )
        ..write(
          '<selection pane="bottomLeft" activeCell="$topLeft" sqref="$topLeft"/>',
        );
    } else {
      buffer.write('<selection activeCell="A1" sqref="A1"/>');
    }
    buffer
      ..write('</sheetView></sheetViews>')
      ..write('<sheetFormatPr defaultRowHeight="15"/>');
    if (columnCount > 0) {
      buffer.write('<cols>');
      for (var c = 0; c < columnCount; c++) {
        final width = widths[c].toStringAsFixed(2);
        buffer.write(
          '<col min="${c + 1}" max="${c + 1}" width="$width" customWidth="1"/>',
        );
      }
      buffer.write('</cols>');
    }

    buffer.write('<sheetData>');
    for (var r = 0; r < rowCount; r++) {
      final row = rows[r];
      if (row.every(_isBlank)) continue;
      final height = _rowHeight(sheet, r, widths);
      buffer.write('<row r="${r + 1}"');
      if (height != null) {
        buffer.write(' ht="${height.toStringAsFixed(1)}" customHeight="1"');
      }
      buffer.write('>');
      for (var c = 0; c < row.length; c++) {
        final value = row[c];
        final style = _styleForCell(sheet, r, value);
        buffer.write(
          _cellXml(
            reference: '${_columnName(c)}${r + 1}',
            value: value,
            style: style,
          ),
        );
      }
      buffer.write('</row>');
    }
    buffer.write('</sheetData>');

    if (sheet.autoFilter && rowCount > 1 && columnCount > 0) {
      buffer.write('<autoFilter ref="A1:$lastColumn$rowCount"/>');
    }
    buffer
      ..write(
        '<pageMargins left="0.4" right="0.4" top="0.5" bottom="0.5" '
        'header="0.3" footer="0.3"/>',
      )
      ..write(
        '<pageSetup orientation="landscape" paperSize="9" '
        'fitToWidth="1" fitToHeight="0"/>',
      )
      ..write('</worksheet>');
    return buffer.toString();
  }

  static List<double> _columnWidths(XlsxSheet sheet, int columnCount) {
    final widths = List<double>.filled(columnCount, 10);
    for (var c = 0; c < columnCount; c++) {
      var maxUnits = 0.0;
      for (final row in sheet.rows) {
        if (c >= row.length) continue;
        final text = _displayText(row[c]);
        for (final line in _splitLines(text)) {
          final units = _displayUnits(line);
          if (units > maxUnits) maxUnits = units;
        }
      }
      widths[c] = (maxUnits + 2.5).clamp(10.0, sheet.maxColumnWidth).toDouble();
    }
    return widths;
  }

  static double? _rowHeight(
    XlsxSheet sheet,
    int rowIndex,
    List<double> widths,
  ) {
    final row = sheet.rows[rowIndex];
    if (sheet.titleRowIndexes.contains(rowIndex)) return 26;
    if (sheet.boldRowIndexes.contains(rowIndex)) return 20;
    if (sheet.headerRowIndexes.contains(rowIndex)) {
      var maxLines = 1;
      for (var c = 0; c < row.length; c++) {
        final lines = _estimatedLines(
          _displayText(row[c]),
          c < widths.length ? widths[c] : sheet.maxColumnWidth,
        );
        if (lines > maxLines) maxLines = lines;
      }
      final height = maxLines * 15.0 + 7.0;
      if (height < 24) return 24;
      return height > 409 ? 409 : height;
    }
    var maxLines = 1;
    for (var c = 0; c < row.length; c++) {
      if (row[c] is num) continue;
      final lines = _estimatedLines(
        _displayText(row[c]),
        c < widths.length ? widths[c] : sheet.maxColumnWidth,
      );
      if (lines > maxLines) maxLines = lines;
    }
    if (maxLines <= 1) return 18;
    final height = maxLines * 15.0 + 3.0;
    return height > 409 ? 409 : height;
  }

  static int _estimatedLines(String text, double columnWidth) {
    if (text.isEmpty) return 1;
    final usable = (columnWidth - 1.5).clamp(4.0, 1000.0);
    var lines = 0;
    for (final paragraph in _splitLines(text)) {
      final units = _displayUnits(paragraph);
      lines += units == 0 ? 1 : (units / usable).ceil();
    }
    return lines < 1 ? 1 : lines;
  }

  static int _styleForCell(XlsxSheet sheet, int rowIndex, Object? value) {
    if (sheet.titleRowIndexes.contains(rowIndex)) return 4;
    if (sheet.headerRowIndexes.contains(rowIndex)) return 1;
    if (sheet.boldRowIndexes.contains(rowIndex)) return 5;
    final banded =
        sheet.headerRowIndexes.contains(0) &&
        rowIndex > 0 &&
        (rowIndex - 1).isOdd;
    if (value is num) return banded ? 7 : 3;
    return banded ? 6 : 2;
  }

  static String _cellXml({
    required String reference,
    required Object? value,
    required int style,
  }) {
    if (_isBlank(value)) {
      return style == 0 ? '' : '<c r="$reference" s="$style"/>';
    }
    if (value is num) {
      if (value is double && !value.isFinite) {
        return style == 0 ? '' : '<c r="$reference" s="$style"/>';
      }
      return '<c r="$reference" s="$style"><v>$value</v></c>';
    }
    final raw = value is DateTime ? value.toIso8601String() : value.toString();
    if (raw.isEmpty) {
      return style == 0 ? '' : '<c r="$reference" s="$style"/>';
    }
    final text = _xmlText(raw);
    return '<c r="$reference" s="$style" t="inlineStr">'
        '<is><t xml:space="preserve">$text</t></is></c>';
  }

  static bool _isBlank(Object? value) =>
      value == null || (value is String && value.isEmpty);

  static String _displayText(Object? value) {
    if (value == null) return '';
    if (value is DateTime) return value.toIso8601String();
    return value.toString();
  }

  static Iterable<String> _splitLines(String text) =>
      text.replaceAll('\r\n', '\n').replaceAll('\r', '\n').split('\n');

  static double _displayUnits(String line) {
    var units = 0.0;
    for (final rune in line.runes) {
      units += rune > 0x2E7F ? 2.0 : 1.0;
    }
    return units;
  }

  static String _columnName(int index) {
    var value = index + 1;
    final codes = <int>[];
    while (value > 0) {
      final remainder = (value - 1) % 26;
      codes.add(65 + remainder);
      value = (value - 1) ~/ 26;
    }
    return String.fromCharCodes(codes.reversed);
  }

  static String _xmlText(String value) {
    final normalized = _cleanXml(
      value,
    ).replaceAll('\r\n', '\n').replaceAll('\r', '\n');
    return _escapeXml(normalized).replaceAll('\n', '&#10;');
  }

  static String _cleanXml(String value) {
    final buffer = StringBuffer();
    for (final rune in value.runes) {
      final valid =
          rune == 0x9 ||
          rune == 0xA ||
          rune == 0xD ||
          (rune >= 0x20 && rune <= 0xD7FF) ||
          (rune >= 0xE000 && rune <= 0xFFFD) ||
          (rune >= 0x10000 && rune <= 0x10FFFF);
      if (valid) buffer.writeCharCode(rune);
    }
    return buffer.toString();
  }

  static String _escapeXml(String value) => value
      .replaceAll('&', '&amp;')
      .replaceAll('<', '&lt;')
      .replaceAll('>', '&gt;')
      .replaceAll('"', '&quot;')
      .replaceAll("'", '&apos;');

  static const _styles =
      '$_xmlHeader'
      '<styleSheet xmlns="$_spreadsheetNamespace">'
      '<fonts count="4">'
      '<font><sz val="11"/><name val="Calibri"/><family val="2"/></font>'
      '<font><b/><sz val="11"/><color rgb="FFFFFFFF"/><name val="Calibri"/><family val="2"/></font>'
      '<font><b/><sz val="15"/><color rgb="FF1F6F54"/><name val="Calibri"/><family val="2"/></font>'
      '<font><b/><sz val="11"/><color rgb="FF2B2B2B"/><name val="Calibri"/><family val="2"/></font>'
      '</fonts>'
      '<fills count="5">'
      '<fill><patternFill patternType="none"/></fill>'
      '<fill><patternFill patternType="gray125"/></fill>'
      '<fill><patternFill patternType="solid"><fgColor rgb="FF1F6F54"/><bgColor indexed="64"/></patternFill></fill>'
      '<fill><patternFill patternType="solid"><fgColor rgb="FFF7F3EA"/><bgColor indexed="64"/></patternFill></fill>'
      '<fill><patternFill patternType="solid"><fgColor rgb="FFEFE9DD"/><bgColor indexed="64"/></patternFill></fill>'
      '</fills>'
      '<borders count="2">'
      '<border><left/><right/><top/><bottom/><diagonal/></border>'
      '<border>'
      '<left style="thin"><color rgb="FFD9D3C7"/></left>'
      '<right style="thin"><color rgb="FFD9D3C7"/></right>'
      '<top style="thin"><color rgb="FFD9D3C7"/></top>'
      '<bottom style="thin"><color rgb="FFD9D3C7"/></bottom>'
      '<diagonal/>'
      '</border>'
      '</borders>'
      '<cellStyleXfs count="1"><xf numFmtId="0" fontId="0" fillId="0" borderId="0"/></cellStyleXfs>'
      '<cellXfs count="8">'
      '<xf numFmtId="0" fontId="0" fillId="0" borderId="0" xfId="0"/>'
      '<xf numFmtId="0" fontId="1" fillId="2" borderId="1" xfId="0" applyFont="1" applyFill="1" applyBorder="1" applyAlignment="1">'
      '<alignment horizontal="left" vertical="center" wrapText="1"/></xf>'
      '<xf numFmtId="0" fontId="0" fillId="0" borderId="1" xfId="0" applyBorder="1" applyAlignment="1">'
      '<alignment horizontal="left" vertical="top" wrapText="1"/></xf>'
      '<xf numFmtId="0" fontId="0" fillId="0" borderId="1" xfId="0" applyBorder="1" applyAlignment="1">'
      '<alignment horizontal="right" vertical="top"/></xf>'
      '<xf numFmtId="0" fontId="2" fillId="0" borderId="0" xfId="0" applyFont="1"/>'
      '<xf numFmtId="0" fontId="3" fillId="0" borderId="0" xfId="0" applyFont="1"/>'
      '<xf numFmtId="0" fontId="0" fillId="4" borderId="1" xfId="0" applyFill="1" applyBorder="1" applyAlignment="1">'
      '<alignment horizontal="left" vertical="top" wrapText="1"/></xf>'
      '<xf numFmtId="0" fontId="0" fillId="4" borderId="1" xfId="0" applyFill="1" applyBorder="1" applyAlignment="1">'
      '<alignment horizontal="right" vertical="top"/></xf>'
      '</cellXfs>'
      '<cellStyles count="1"><cellStyle name="Normal" xfId="0" builtinId="0"/></cellStyles>'
      '<dxfs count="0"/>'
      '<tableStyles count="0" defaultTableStyle="TableStyleMedium2" defaultPivotStyle="PivotStyleLight16"/>'
      '</styleSheet>';
}
