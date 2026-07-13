import 'package:dio/dio.dart';
import '../../core/config/app_config.dart';

/// Real MSG91 OTP integration.
///
/// Two modes (controlled by AppConfig.useCloudFunctionsForOtp):
///  - DIRECT: calls MSG91 REST from the client (quick to test; authkey ships in app).
///  - CLOUD : calls your Cloud Function which holds the authkey (recommended for prod).
class Msg91Service {
  Msg91Service(this._dio);
  final Dio _dio;

  static const _base = 'https://control.msg91.com/api/v5';

  /// Sends an OTP to a 12-digit msisdn (e.g. 919801888417).
  /// Returns true on success.
  Future<bool> sendOtp(String mobile12) async {
    try {
      if (AppConfig.useCloudFunctionsForOtp) {
        final r = await _dio.post(
          '${AppConfig.functionsBaseUrl}/sendOtp',
          data: {'mobile': mobile12},
        );
        return r.statusCode == 200;
      }

      final r = await _dio.post(
        '$_base/otp',
        queryParameters: {
          'template_id': AppConfig.msg91TemplateId,
          'mobile': mobile12,
          'authkey': AppConfig.msg91AuthKey,
          'otp_expiry': 10,
        },
      );
      return (r.data is Map) && (r.data['type'] == 'success');
    } on DioException catch (e) {
      throw Exception('OTP send failed: ${e.response?.data ?? e.message}');
    }
  }

  /// Verifies the OTP. Returns true if MSG91 confirms.
  Future<bool> verifyOtp(String mobile12, String otp) async {
    try {
      if (AppConfig.useCloudFunctionsForOtp) {
        final r = await _dio.post(
          '${AppConfig.functionsBaseUrl}/verifyOtp',
          data: {'mobile': mobile12, 'otp': otp},
        );
        return r.statusCode == 200 && (r.data['verified'] == true);
      }

      final r = await _dio.get(
        '$_base/otp/verify',
        queryParameters: {'mobile': mobile12, 'otp': otp},
        options: Options(headers: {'authkey': AppConfig.msg91AuthKey}),
      );
      return (r.data is Map) && (r.data['type'] == 'success');
    } on DioException catch (e) {
      throw Exception('OTP verify failed: ${e.response?.data ?? e.message}');
    }
  }

  Future<bool> resendOtp(String mobile12) async {
    if (AppConfig.useCloudFunctionsForOtp) {
      final r = await _dio.post('${AppConfig.functionsBaseUrl}/resendOtp',
          data: {'mobile': mobile12});
      return r.statusCode == 200;
    }
    final r = await _dio.get('$_base/otp/retry',
        queryParameters: {'mobile': mobile12, 'retrytype': 'text'},
        options: Options(headers: {'authkey': AppConfig.msg91AuthKey}));
    return (r.data is Map) && (r.data['type'] == 'success');
  }
}
