import 'dart:convert';
import 'dart:io';

import 'package:lhp_interpretation_engine/lhp_interpretation_engine.dart';

void main() {
  final sourceFile = File(
    '../../assets/recommendations/source-manifest.json',
  );
  final source =
      jsonDecode(sourceFile.readAsStringSync()) as Map<String, Object?>;
  final sourceAssets = source['assets']! as List<Object?>;
  final sourceByObject = <String, Map<String, Object?>>{};
  for (final raw in sourceAssets) {
    final item = raw! as Map<String, Object?>;
    sourceByObject[item['objectId']! as String] = item;
  }

  final assets = <Map<String, Object?>>[];
  for (final entry in NutritionObjectCatalog2026.objects.entries) {
    final objectId = entry.key;
    final object = entry.value;
    final sourceEntry = sourceByObject[objectId];
    if (sourceEntry == null) {
      throw StateError('source manifest is missing $objectId');
    }
    final path = object.imageAsset.replaceFirst(
      'assets/images/recommendations/',
      'assets/recommendations/',
    );
    if (!File('../../$path').existsSync()) {
      throw StateError('missing asset $path');
    }
    assets.add({
      'id': sourceEntry['id'],
      'objectId': objectId,
      'path': path,
      'nameId': NutritionObjectCatalog2026.nameId(objectId),
      'nameEn': NutritionObjectCatalog2026.nameEn(objectId),
      'descriptionId': NutritionObjectCatalog2026.imageDescriptionId(objectId),
      'descriptionEn': NutritionObjectCatalog2026.imageDescriptionEn(objectId),
      'imageAltKey': object.imageAltKey,
    });
  }
  assets.sort((a, b) => (a['id']! as String).compareTo(b['id']! as String));

  final output = <String, Object?>{
    'schemaVersion': 2,
    'updatedAt': '2026-08-24',
    'generator': source['generator'],
    'promptProfile': source['promptProfile'],
    'background': source['background'],
    'license': 'MIT; see ../../LICENSE and ../../ASSET_PROVENANCE.md',
    'assets': assets,
  };
  File('../../assets/recommendations/manifest.json').writeAsStringSync(
    '${const JsonEncoder.withIndent('  ').convert(output)}\n',
  );
}
