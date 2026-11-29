import 'package:flutter_test/flutter_test.dart';
import 'package:pencilpilot/core/errors/app_error_code.dart';

void main() {
  group('error catalogue', () {
    test('covers every named error from spec Section 14', () {
      const expected = <AppErrorCode>{
        AppErrorCode.cameraUnavailable,
        AppErrorCode.cameraPermissionDenied,
        AppErrorCode.storageFull,
        AppErrorCode.imageUnsupported,
        AppErrorCode.conversionFailed,
        AppErrorCode.conversionNoDetail,
        AppErrorCode.packDownloadFailed,
        AppErrorCode.purchaseFailed,
        AppErrorCode.purchasePending,
        AppErrorCode.restoreFoundNothing,
        AppErrorCode.databaseMigrationFailed,
      };

      expect(AppErrorCode.values.toSet(), expected);
    });

    test('every entry states what happened, what it means and what to do', () {
      for (final code in AppErrorCode.values) {
        final definition = code.definition;
        expect(definition.title.trim(), isNotEmpty, reason: '${code.code} title');
        expect(definition.whatHappened.trim(), isNotEmpty, reason: '${code.code} whatHappened');
        expect(definition.meaning.trim(), isNotEmpty, reason: '${code.code} meaning');
        expect(definition.action.trim(), isNotEmpty, reason: '${code.code} action');
        expect(definition.logDetail.trim(), isNotEmpty, reason: '${code.code} logDetail');
      }
    });

    test('user copy carries no em dashes and no generic failure text', () {
      const banned = <String>[
        'Something went wrong',
        'An error occurred',
        'Unexpected error',
        'Try again later',
      ];

      for (final code in AppErrorCode.values) {
        final definition = code.definition;
        final userFacing = [
          definition.title,
          definition.whatHappened,
          definition.meaning,
          definition.action,
        ];
        for (final line in userFacing) {
          expect(line.contains('\u2014'), isFalse, reason: '${code.code} has an em dash');
          expect(line.contains('\u2013'), isFalse, reason: '${code.code} has an en dash');
          for (final phrase in banned) {
            expect(line.contains(phrase), isFalse, reason: '${code.code} uses generic text');
          }
        }
      }
    });

    test('codes are unique and follow the PP-AREA-NNN format', () {
      final codes = AppErrorCode.values.map((code) => code.code).toList();
      expect(codes.toSet().length, codes.length);
      final pattern = RegExp(r'^PP-[A-Z]{2,4}-\d{3}$');
      for (final code in codes) {
        expect(pattern.hasMatch(code), isTrue, reason: code);
      }
    });
  });
}
