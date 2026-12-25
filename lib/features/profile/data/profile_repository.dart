import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/avatar/avatar_frame.dart';
import '../../../core/network/dio_provider.dart';
import '../../auth/data/auth_repository.dart';
import '../../auth/domain/auth_user.dart';
import '../domain/avatar_upload_result.dart';
import '../domain/birth_profile_form.dart';
import '../domain/saved_avatar_frame.dart';

class ProfileRepository {
  const ProfileRepository(this._dio);

  final Dio _dio;

  Future<AvatarUploadResult> uploadAvatar(String filePath) async {
    final normalizedPath = filePath.trim();
    if (normalizedPath.isEmpty) {
      throw const AuthException('Không tìm thấy ảnh cần tải lên.');
    }

    final filename = normalizedPath.split(RegExp(r'[/\\]')).last;
    try {
      final formData = FormData.fromMap({
        'avatar': await MultipartFile.fromFile(
          normalizedPath,
          filename: filename.isEmpty ? 'avatar.jpg' : filename,
        ),
      });
      final response = await _dio.post<Object?>(
        '/auth/profile/avatar/',
        data: formData,
        options: Options(
          contentType: Headers.multipartFormDataContentType,
          headers: const {'Accept': 'application/json'},
        ),
      );
      final body = response.data;
      if (body is! Map) {
        throw const AuthException('Máy chủ trả về dữ liệu ảnh không hợp lệ.');
      }
      if (body['success'] == false) {
        throw AuthException(
          _apiMessage(body) ?? 'Không thể cập nhật ảnh đại diện.',
        );
      }

      final userJson = body['user'];
      final avatarUrl =
          (body['avatarUrl'] ??
                  (userJson is Map ? userJson['avatarUrl'] : null))
              ?.toString()
              .trim();
      if (avatarUrl == null || avatarUrl.isEmpty) {
        throw const AuthException(
          'Máy chủ chưa trả về đường dẫn ảnh đại diện.',
        );
      }
      return AvatarUploadResult(
        avatarUrl: avatarUrl,
        user: userJson is Map
            ? AuthUser.fromJson(Map<String, dynamic>.from(userJson))
            : null,
        message: body['message']?.toString(),
      );
    } on DioException catch (error) {
      final data = error.response?.data;
      if (data is Map) {
        final message = _apiMessage(data);
        if (message != null) throw AuthException(message);
      }
      if (error.response?.statusCode == 413) {
        throw const AuthException('Ảnh vượt quá dung lượng máy chủ cho phép.');
      }
      throw AuthException(error.userMessage);
    }
  }

  /// Lưu khung avatar đang đeo.
  ///
  /// `PUT /v1/auth/me` chỉ nhận JWT (`access_token`, sống 30 phút), không nhận
  /// session token như các API `/auth/*`, nên trước tiên đổi session token lấy
  /// JWT qua `POST /auth/refresh/`.
  Future<SavedAvatarFrame> updateAvatarFrame(AvatarFrame frame) async {
    try {
      final refreshed = await _dio.post<Object?>('/auth/refresh/');
      final refreshBody = refreshed.data;
      final jwt = refreshBody is Map
          ? refreshBody['access_token']?.toString()
          : null;
      if (jwt == null || jwt.isEmpty) {
        throw const AuthException(
          'Không lấy được quyền cập nhật. Vui lòng đăng nhập lại.',
        );
      }
      final response = await _dio.put<Object?>(
        '/v1/auth/me',
        data: {'avatar_frame_id': frame.id},
        options: Options(headers: {'Authorization': 'Bearer $jwt'}),
      );
      final body = response.data;
      if (body is! Map) {
        throw const AuthException('Máy chủ trả về dữ liệu không hợp lệ.');
      }
      final frameId = body['avatar_frame_id']?.toString();
      final unlocked = body['has_unlocked_avatar_frames'];
      return (
        frameId: frameId == null || frameId.isEmpty ? frame.id : frameId,
        unlocked: unlocked is bool ? unlocked : null,
      );
    } on DioException catch (error) {
      final data = error.response?.data;
      if (data is Map) {
        final message = _apiMessage(data);
        if (message != null) throw AuthException(message);
      }
      if (error.response?.statusCode == 403) {
        throw const AuthException('Tài khoản chưa mở khóa bộ khung Hoàng Gia.');
      }
      throw AuthException(error.userMessage);
    }
  }

  static String? _apiMessage(Map<dynamic, dynamic> data) {
    final value = data['message'] ?? data['error'] ?? data['detail'];
    return value is String && value.trim().isNotEmpty ? value.trim() : null;
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      final response = await _dio.post<Object?>(
        '/auth/change-password/',
        data: {'currentPassword': currentPassword, 'newPassword': newPassword},
      );
      final body = response.data;
      if (body is Map && body['success'] == false) {
        throw PasswordChangeException(
          _apiMessage(body) ?? 'Không thể đổi mật khẩu.',
          field: body['field']?.toString(),
        );
      }
    } on DioException catch (error) {
      final data = error.response?.data;
      if (data is Map) {
        final message = _apiMessage(data);
        if (message != null) {
          throw PasswordChangeException(
            message,
            field: data['field']?.toString(),
          );
        }
      }
      throw AuthException(error.userMessage);
    }
  }

  /// Cập nhật hồ sơ bản mệnh. Trả về hồ sơ mới nếu máy chủ gửi kèm `user`.
  Future<AuthUser?> updateProfile(BirthProfileForm form) async {
    try {
      final response = await _dio.post<Object?>(
        '/auth/profile/update/',
        data: form.toRequestBody(),
      );
      final body = response.data;
      if (body is! Map) return null;
      if (body['success'] == false) {
        throw AuthException(_apiMessage(body) ?? 'Không thể cập nhật hồ sơ.');
      }
      final user = body['user'];
      return user is Map
          ? AuthUser.fromJson(Map<String, dynamic>.from(user))
          : null;
    } on DioException catch (error) {
      final data = error.response?.data;
      if (data is Map) {
        final message = _apiMessage(data);
        if (message != null) throw AuthException(message);
      }
      throw AuthException(error.userMessage);
    }
  }
}

/// Lỗi đổi mật khẩu do máy chủ từ chối; [field] cho biết ô nhập bị sai
/// (vd. `currentPassword`) để báo ngay dưới ô đó.
class PasswordChangeException extends AuthException {
  const PasswordChangeException(super.message, {this.field});

  final String? field;
}

final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => ProfileRepository(ref.watch(dioProvider)),
);
