import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../core/network/api_client.dart';
import 'models/auth_models.dart';

class AuthRepository {
  final ApiClient _apiClient;
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  AuthRepository({
    required ApiClient apiClient,
  }) : _apiClient = apiClient;

  Future<AuthResult> sendOtp(String phoneNumber) async {
    try {
      final response = await _apiClient.post<Map<String, dynamic>>(
        '/api/v1/auth/send-otp',
        data: {'phoneNumber': phoneNumber},
      );

      if (response.statusCode == 200 && response.data != null) {
        final data = response.data!;
        return AuthResult(
          isSuccess: true,
          verificationId: data['verificationId'] ?? data['verification_id'],
          attemptsRemaining: data['attemptsRemaining'] ?? data['attempts_remaining'],
          lockoutUntil: data['lockoutUntil'] != null
              ? DateTime.tryParse(data['lockoutUntil'].toString())
              : null,
        );
      } else {
        return AuthResult(
          isSuccess: false,
          message: response.data?['message'] ?? 'Failed to send OTP',
        );
      }
    } catch (e) {
      return AuthResult(
        isSuccess: false,
        message: e.toString(),
      );
    }
  }

  Future<AuthResult> verifyOtp({
    required String verificationId,
    required String otp,
  }) async {
    try {
      final response = await _apiClient.post<Map<String, dynamic>>(
        '/api/v1/auth/verify-otp',
        data: {
          'verificationId': verificationId,
          'otp': otp,
        },
      );

      if (response.statusCode == 200 && response.data != null) {
        final data = response.data!;
        if (data['success'] == true || data['user'] != null) {
          return AuthResult(
            isSuccess: true,
            user: UserModel.fromJson(data['user'] ?? data),
            attemptsRemaining: data['attemptsRemaining'] ?? data['attempts_remaining'],
          );
        } else {
          return AuthResult(
            isSuccess: false,
            message: data['message'] ?? 'Invalid OTP',
            attemptsRemaining: data['attemptsRemaining'] ?? data['attempts_remaining'],
            lockoutUntil: data['lockoutUntil'] != null
                ? DateTime.tryParse(data['lockoutUntil'].toString())
                : null,
          );
        }
      } else {
        return AuthResult(
          isSuccess: false,
          message: response.data?['message'] ?? 'Verification failed',
        );
      }
    } catch (e) {
      return AuthResult(
        isSuccess: false,
        message: e.toString(),
      );
    }
  }

  Future<AuthResult> refreshToken(String refreshToken) async {
    try {
      final response = await _apiClient.post<Map<String, dynamic>>(
        '/api/v1/auth/refresh-token',
        data: {'refreshToken': refreshToken},
      );

      if (response.statusCode == 200 && response.data != null) {
        final data = response.data!;
        if (data['success'] == true || data['user'] != null) {
          return AuthResult(
            isSuccess: true,
            user: UserModel.fromJson(data['user'] ?? data),
          );
        }
      }

      return AuthResult(
        isSuccess: false,
        message: response.data?['message'] ?? 'Token refresh failed',
      );
    } catch (e) {
      return AuthResult(
        isSuccess: false,
        message: e.toString(),
      );
    }
  }

  Future<void> logout() async {
    try {
      await _apiClient.post<Map<String, dynamic>>('/api/v1/auth/logout');
    } catch (_) {
      // Ignore logout errors
    }
  }

  Future<void> updateDeviceInfo({
    required String deviceId,
    required DateTime lastActive,
  }) async {
    try {
      await _apiClient.put<Map<String, dynamic>>(
        '/api/v1/auth/device-info',
        data: {
          'deviceId': deviceId,
          'lastActive': lastActive.toIso8601String(),
        },
      );
    } catch (_) {
      // Ignore device info update errors
    }
  }

  Future<bool> isLoggedIn() async {
    final accessToken = await _storage.read(key: 'access_token');
    return accessToken != null;
  }

  Future<String?> getAccessToken() async {
    return _storage.read(key: 'access_token');
  }

  Future<String?> getUserId() async {
    return _storage.read(key: 'user_id');
  }
}