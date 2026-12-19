import 'package:Gixa/Modules/predication/controller/prediction_controller.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('PredictionController.scopeCourseNamesForState', () {
    test('filters out courses not mapped for the selected PG state', () {
      final result = PredictionController.scopeCourseNamesForState(
        userCourseNames: ['Diploma', 'M.D.', 'MDS'],
        stateSelectedCourseNames: null,
        stateMappedCourseNames: ['M.D.', 'M.S.'],
        isUGUser: false,
      );

      expect(result, ['Select Course', 'M.D.']);
    });

    test('prefers state-selected courses and still intersects with state mapping', () {
      final result = PredictionController.scopeCourseNamesForState(
        userCourseNames: ['Diploma', 'M.D.', 'MDS'],
        stateSelectedCourseNames: ['Diploma', 'MDS'],
        stateMappedCourseNames: ['M.D.', 'MDS'],
        isUGUser: false,
      );

      expect(result, ['Select Course', 'MDS']);
    });

    test('keeps all state-selected courses when state has no master PG mapping', () {
      final result = PredictionController.scopeCourseNamesForState(
        userCourseNames: ['MBBS', 'BDS'],
        stateSelectedCourseNames: ['MBBS'],
        stateMappedCourseNames: null,
        isUGUser: true,
      );

      expect(result, ['Select Course', 'MBBS']);
    });

    test('deduplicates course names case-insensitively', () {
      final result = PredictionController.scopeCourseNamesForState(
        userCourseNames: ['M.D.', 'm.d.', 'MDS'],
        stateSelectedCourseNames: null,
        stateMappedCourseNames: ['M.D.', 'MDS'],
        isUGUser: false,
      );

      expect(result, ['Select Course', 'M.D.', 'MDS']);
    });
  });
}
