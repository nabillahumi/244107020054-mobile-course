import 'package:flutter_test/flutter_test.dart';
import 'package:campus_notify/telemetry/telemetry_service.dart';

void main() {
  group('TelemetryService - Unit & Sanitization Tests (Week 14)', () {
    late TelemetryService telemetryService;

    setUp(() {
      telemetryService = TelemetryService.instance;
    });

    test('sanitizeParameters menyamarkan kunci sensitif (password, token, email, phone, nik)', () {
      final rawParams = <String, Object>{
        'screen_name': 'home',
        'category': 'feedback',
        'user_email': 'mahasiswa@polinema.ac.id',
        'auth_token': 'secret_bearer_token_xyz',
        'user_password': 'SuperSecretPassword123',
        'user_phone': '08123456789',
        'nik_ktp': '3507112233440001',
      };

      final sanitized = telemetryService.sanitizeParameters(rawParams);

      // Kunci non-sensitif tetap utuh
      expect(sanitized['screen_name'], equals('home'));
      expect(sanitized['category'], equals('feedback'));

      // Kunci sensitif tersanitasi menjadi [REDACTED]
      expect(sanitized['user_email'], equals('[REDACTED]'));
      expect(sanitized['auth_token'], equals('[REDACTED]'));
      expect(sanitized['user_password'], equals('[REDACTED]'));
      expect(sanitized['user_phone'], equals('[REDACTED]'));
      expect(sanitized['nik_ktp'], equals('[REDACTED]'));
    });

    test(
      'sanitizeParameters menangani parameter null atau kosong secara aman',
      () {
        final emptyResult = telemetryService.sanitizeParameters(null);
        expect(emptyResult, isEmpty);

        final emptyMapResult = telemetryService.sanitizeParameters({});
        expect(emptyMapResult, isEmpty);
      },
    );

    test(
      'logBetaFeedbackSent dapat dijalankan tanpa crash pada mode test/mock',
      () async {
        await expectLater(
          telemetryService.logBetaFeedbackSent(
            screenName: 'home',
            feedbackCategory: 'general_usability',
          ),
          completes,
        );
      },
    );

    test('recordNonFatalTestError mencatat error tanpa melempar unhandled exception pada mock/test', () async {
      await expectLater(
        telemetryService.recordNonFatalTestError(
          reason: 'Test non-fatal error telemetry unit test',
        ),
        completes,
      );
    });

    test('setupErrorHandling mengkonfigurasi fallback handler saat Firebase belum aktif', () {
      expect(() => telemetryService.setupErrorHandling(), returnsNormally);
    });
  });
}
