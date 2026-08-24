import 'dart:convert';
import 'dart:io';

import 'package:lhp_interpretation_engine/lhp_interpretation_engine.dart';
import 'package:test/test.dart';

void main() {
  test('every recommendation object has an image and descriptions', () {
    final manifest =
        jsonDecode(
              File(
                '../../assets/recommendations/manifest.json',
              ).readAsStringSync(),
            )
            as Map<String, Object?>;
    final assets = manifest['assets']! as List<Object?>;
    expect(assets, hasLength(103));

    final objectIds = <String>{};
    for (final raw in assets) {
      final item = raw! as Map<String, Object?>;
      final objectId = item['objectId']! as String;
      objectIds.add(objectId);
      final file = File('../../${item['path']! as String}');
      expect(file.existsSync(), isTrue, reason: objectId);
      expect(_hasWebpHeader(file), isTrue, reason: objectId);
      expect((item['nameId']! as String).trim(), isNotEmpty, reason: objectId);
      expect((item['nameEn']! as String).trim(), isNotEmpty, reason: objectId);
      expect(
        (item['descriptionId']! as String).trim(),
        isNotEmpty,
        reason: objectId,
      );
      expect(
        (item['descriptionEn']! as String).trim(),
        isNotEmpty,
        reason: objectId,
      );
      expect(
        NutritionObjectCatalog2026.objects[objectId]!.imageAsset,
        item['path'],
        reason: objectId,
      );
    }
    expect(objectIds, NutritionObjectCatalog2026.objects.keys.toSet());
  });
}

bool _hasWebpHeader(File file) {
  final bytes = file.readAsBytesSync();
  return bytes.length >= 12 &&
      String.fromCharCodes(bytes.sublist(0, 4)) == 'RIFF' &&
      String.fromCharCodes(bytes.sublist(8, 12)) == 'WEBP';
}
