import 'package:Gixa/common/utils/institute_type_classifier.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('InstituteTypeClassifier', () {
    test('separates Deemed, Central University, and ESIC into own MCC tabs', () {
      final types = <String>[
        ...List.filled(23, 'Government'),
        ...List.filled(2, 'Deemed'),
        ...List.filled(3, 'Central University'),
        'ESIC',
      ];

      final tabs = InstituteTypeClassifier.buildPredictionTabs(
        types,
        isMcc: true,
      );

      expect(tabs, [
        {'label': 'All', 'count': 29},
        {'label': 'Government', 'count': 23},
        {'label': 'Deemed', 'count': 2},
        {'label': 'Central University', 'count': 3},
        {'label': 'ESIC', 'count': 1},
      ]);
    });

    test('keeps 3 tabs when MCC only has Government and Deemed', () {
      final types = ['Government', 'Government', 'Deemed'];

      final tabs = InstituteTypeClassifier.buildPredictionTabs(
        types,
        isMcc: true,
      );

      expect(tabs, [
        {'label': 'All', 'count': 3},
        {'label': 'Government', 'count': 2},
        {'label': 'Deemed', 'count': 1},
      ]);
    });

    test('keeps 3 tabs for non-MCC state with Government and Private', () {
      final types = ['Government', 'Private', 'Private'];

      final tabs = InstituteTypeClassifier.buildPredictionTabs(
        types,
        isMcc: false,
      );

      expect(tabs, [
        {'label': 'All', 'count': 3},
        {'label': 'Government', 'count': 1},
        {'label': 'Private', 'count': 2},
      ]);
    });

    test('does not classify Central University or ESIC as Deemed or Private', () {
      expect(
        InstituteTypeClassifier.bucketLabel('Central University'),
        'Central University',
      );
      expect(InstituteTypeClassifier.bucketLabel('ESIC'), 'ESIC');
      expect(InstituteTypeClassifier.bucketLabel('Deemed University'), 'Deemed');

      expect(
        InstituteTypeClassifier.matchesAnySelectedType(
          'Central University',
          ['Deemed'],
        ),
        isFalse,
      );
      expect(
        InstituteTypeClassifier.matchesAnySelectedType(
          'Central University',
          ['Private'],
        ),
        isFalse,
      );
      expect(
        InstituteTypeClassifier.matchesAnySelectedType('ESIC', ['Deemed']),
        isFalse,
      );
      expect(
        InstituteTypeClassifier.matchesAnySelectedType('ESIC', ['Private']),
        isFalse,
      );
      expect(
        InstituteTypeClassifier.matchesAnySelectedType(
          'Deemed University',
          ['Deemed'],
        ),
        isTrue,
      );
    });
  });
}
