import 'package:flutter/foundation.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_analytics/firebase_analytics.dart';

/// TelemetryService untuk Jobsheet 14: Deployment & Monitoring
/// Bertanggung jawab untuk:
/// 1. Konfigurasi error catching global (Fatal & Non-Fatal via Firebase Crashlytics)
/// 2. Pencatatan event analytics non-sensitif (Firebase Analytics)
/// 3. Pembersihan/sanitasi parameter agar tidak ada data pribadi (PII), email, token, atau password
class TelemetryService {
  TelemetryService._();
  static final TelemetryService instance = TelemetryService._();

  bool get isFirebaseInitialized => Firebase.apps.isNotEmpty;

  /// Inisialisasi error handler global pada FlutterError dan PlatformDispatcher
  void setupErrorHandling() {
    if (!isFirebaseInitialized) {
      debugPrint(
        '[TelemetryService] Firebase belum diinisialisasi. Menggunakan handler fallback konsol.',
      );
      FlutterError.onError = (FlutterErrorDetails details) {
        FlutterError.presentError(details);
      };
      PlatformDispatcher.instance.onError = (Object error, StackTrace stack) {
        debugPrint('[Fallback ErrorHandler] Uncaught error: $error\n$stack');
        return true;
      };
      return;
    }

    // Tangkap error rendering Flutter (Fatal UI thread)
    FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;

    // Tangkap asynchronous error di luar konteks Flutter framework (PlatformDispatcher)
    PlatformDispatcher.instance.onError = (error, stack) {
      FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
      return true;
    };

    debugPrint(
      '[TelemetryService] Global crashlytics handler berhasil dikonfigurasi.',
    );
  }

  /// Mencatat event analitik non-sensitif sesuai modul Jobsheet 14
  /// Contoh: beta_feedback_sent dengan parameter screen_name
  Future<void> logBetaFeedbackSent({
    required String screenName,
    String? feedbackCategory,
  }) async {
    final sanitizedParams = <String, Object>{
      'screen_name': screenName,
      'timestamp': DateTime.now().toIso8601String(),
      'build_version': '1.2.0+21',
    };
    if (feedbackCategory != null) {
      sanitizedParams['category'] = feedbackCategory;
    }

    await logEvent(name: 'beta_feedback_sent', parameters: sanitizedParams);
  }

  /// Mencatat event umum dengan proteksi sanitasi PII (Personal Identifiable Information)
  Future<void> logEvent({
    required String name,
    Map<String, Object>? parameters,
  }) async {
    final cleanParams = sanitizeParameters(parameters);

    debugPrint(
      '[TelemetryService] Logging Event: $name | Params: $cleanParams',
    );

    if (!isFirebaseInitialized) {
      debugPrint(
        '[TelemetryService] Firebase non-aktif (Mock/Test). Event dicatat di local log.',
      );
      return;
    }

    try {
      await FirebaseAnalytics.instance.logEvent(
        name: name,
        parameters: cleanParams,
      );
    } catch (e) {
      debugPrint('[TelemetryService] Gagal mengirim event analytics: $e');
    }
  }

  /// Sanitasi parameter: Menghapus atau menyamarkan kunci atau nilai yang berpotensi memuat PII
  Map<String, Object> sanitizeParameters(Map<String, Object>? raw) {
    if (raw == null) return {};

    final sanitized = <String, Object>{};
    final forbiddenKeys = {
      'password',
      'token',
      'email',
      'phone',
      'nik',
      'authorization',
      'secret',
    };

    raw.forEach((key, value) {
      final lowerKey = key.toLowerCase();
      if (forbiddenKeys.any((forbidden) => lowerKey.contains(forbidden))) {
        sanitized[key] = '[REDACTED]';
      } else {
        sanitized[key] = value;
      }
    });

    return sanitized;
  }

  /// Mencatat error non-fatal buatan untuk verifikasi dashboard Crashlytics
  Future<void> recordNonFatalTestError({
    required String reason,
    StackTrace? stackTrace,
  }) async {
    debugPrint('[TelemetryService] Recording Non-Fatal Error: $reason');
    if (!isFirebaseInitialized) {
      debugPrint('[TelemetryService] Non-fatal error tercatat di mock/debug.');
      return;
    }

    try {
      await FirebaseCrashlytics.instance.recordError(
        Exception(reason),
        stackTrace ?? StackTrace.current,
        reason: reason,
        fatal: false,
      );
    } catch (e) {
      debugPrint('[TelemetryService] Gagal merekam non-fatal error: $e');
    }
  }

  /// Memicu crash fatal buatan untuk pengujian di perangkat uji internal
  void triggerTestFatalCrash() {
    debugPrint(
      '[TelemetryService] PERINGATAN: Mematikan aplikasi dengan test crash Crashlytics!',
    );
    if (!isFirebaseInitialized) {
      throw StateError(
        'Simulated Fatal Crash for Telemetry Verification (Local/Mock Mode)',
      );
    }
    FirebaseCrashlytics.instance.crash();
  }
}
