import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_providers.dart';
import '../../../core/api/dio_client.dart';
import '../../../core/storage/secure_storage.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(ref.read(dioClientProvider));
});

class AuthRepository {
  AuthRepository(this._client);
  final DioClient _client;

  /// Request an OTP for the given phone number.
  Future<void> requestOtp(String phone) async {
    try {
      await _client.raw.post('/auth/otp/request', data: {'phone': phone});
    } catch (e) {
      throw asApiException(e);
    }
  }

  /// Verify the OTP code. On success the Sanctum token is persisted and the
  /// member summary is returned.
  Future<Map<String, dynamic>> verifyOtp(String phone, String code) async {
    try {
      final res = await _client.raw.post(
        '/auth/otp/verify',
        data: {'phone': phone, 'code': code},
      );
      final data = res.data as Map<String, dynamic>;
      final token = data['token'] as String?;
      if (token == null || token.isEmpty) {
        throw asApiException(Exception('No token returned.'));
      }
      await SecureStorage.instance.saveToken(token);
      return (data['member'] as Map?)?.cast<String, dynamic>() ?? <String, dynamic>{};
    } catch (e) {
      throw asApiException(e);
    }
  }

  /// Revoke the current token server-side, then clear local storage.
  Future<void> logout() async {
    try {
      await _client.raw.delete('/auth/logout');
    } catch (_) {
      // Even if the network call fails, clear the local token below.
    } finally {
      await SecureStorage.instance.clearToken();
    }
  }
}
