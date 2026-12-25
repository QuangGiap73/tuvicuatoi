import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http_mock_adapter/http_mock_adapter.dart';
import 'package:tuvicuatoi/core/avatar/avatar_frame.dart';
import 'package:tuvicuatoi/core/birth/birth_profile.dart';
import 'package:tuvicuatoi/features/auth/data/auth_repository.dart';
import 'package:tuvicuatoi/features/profile/data/profile_repository.dart';
import 'package:tuvicuatoi/features/profile/domain/birth_profile_form.dart';

void main() {
  test('uploadAvatar sends multipart and parses avatar URL', () async {
    final dio = Dio(BaseOptions(baseUrl: 'https://tuvicuatoi.com/api'));
    final adapter = DioAdapter(dio: dio);
    final repository = ProfileRepository(dio);
    final directory = await Directory.systemTemp.createTemp('avatar_test_');
    final image = File('${directory.path}/avatar.jpg');
    await image.writeAsBytes([0xFF, 0xD8, 0xFF, 0xD9]);

    adapter.onPost(
      '/auth/profile/avatar/',
      (server) => server.reply(200, {
        'success': true,
        'avatarUrl': 'https://tuvicuatoi.com/media/avatars/new.jpg',
        'message': 'Cập nhật thành công',
      }),
      data: Matchers.any,
    );

    final result = await repository.uploadAvatar(image.path);

    expect(result.avatarUrl, 'https://tuvicuatoi.com/media/avatars/new.jpg');
    dio.close(force: true);
    try {
      await directory.delete(recursive: true);
    } on FileSystemException {
      // The mock adapter does not consume MultipartFile's stream on Windows,
      // so the temporary handle can remain open until this isolate exits.
    }
  });

  test('changePassword posts the documented password fields', () async {
    final dio = Dio(BaseOptions(baseUrl: 'https://tuvicuatoi.com/api'));
    final adapter = DioAdapter(
      dio: dio,
      matcher: const FullHttpRequestMatcher(),
    );
    final repository = ProfileRepository(dio);

    adapter.onPost(
      '/auth/change-password/',
      (server) => server.reply(200, {
        'success': true,
        'message': 'Đổi mật khẩu thành công',
      }),
      data: {
        'currentPassword': 'MatKhauCu@123',
        'newPassword': 'MatKhauMoi@2026',
      },
    );

    await repository.changePassword(
      currentPassword: 'MatKhauCu@123',
      newPassword: 'MatKhauMoi@2026',
    );
  });

  test('changePassword: 400 mang theo ô sai để báo dưới ô đó', () async {
    final dio = Dio(BaseOptions(baseUrl: 'https://tuvicuatoi.com/api'));
    final adapter = DioAdapter(
      dio: dio,
      matcher: const FullHttpRequestMatcher(),
    );
    adapter.onPost(
      '/auth/change-password/',
      (server) => server.reply(400, {
        'success': false,
        'error': 'Mật khẩu hiện tại không chính xác',
        'field': 'currentPassword',
      }),
      data: {'currentPassword': 'sai', 'newPassword': 'MatKhauMoi@2026'},
    );

    await expectLater(
      ProfileRepository(
        dio,
      ).changePassword(currentPassword: 'sai', newPassword: 'MatKhauMoi@2026'),
      throwsA(
        isA<PasswordChangeException>()
            .having((e) => e.field, 'field', 'currentPassword')
            .having(
              (e) => e.message,
              'message',
              'Mật khẩu hiện tại không chính xác',
            ),
      ),
    );
  });

  test('updateProfile gửi đúng trường của API và đọc user trả về', () async {
    final dio = Dio(BaseOptions(baseUrl: 'https://tuvicuatoi.com/api'));
    final adapter = DioAdapter(
      dio: dio,
      matcher: const FullHttpRequestMatcher(),
    );
    final repository = ProfileRepository(dio);

    adapter.onPost(
      '/auth/profile/update/',
      (server) => server.reply(200, {
        'success': true,
        'user': {
          'id': 'u1',
          'email': 'a@b.vn',
          'fullName': 'Nguyễn Văn An',
          'birthDate': '1995-08-20',
          'solarTime': '07:00',
          'gender': 'Nam',
        },
      }),
      data: {
        'fullName': 'Nguyễn Văn An',
        'phone': '0912345678',
        'birthDate': '1995-08-20',
        'solarTime': '07:00',
        'gender': 'Nam',
      },
    );

    final user = await repository.updateProfile(
      BirthProfileForm(
        fullName: ' Nguyễn Văn An ',
        phone: '0912345678',
        date: const BirthDate(day: 20, month: 8, year: 1995),
        hour: BirthHour.thin,
        gender: BirthGender.male,
      ),
    );

    expect(user?.fullName, 'Nguyễn Văn An');
    expect(user?.birthTime, '07:00');
  });

  test(
    'updateProfile bỏ qua trường sinh chưa khai và báo lỗi từ máy chủ',
    () async {
      final dio = Dio(BaseOptions(baseUrl: 'https://tuvicuatoi.com/api'));
      final adapter = DioAdapter(
        dio: dio,
        matcher: const FullHttpRequestMatcher(),
      );
      final repository = ProfileRepository(dio);

      adapter.onPost(
        '/auth/profile/update/',
        (server) => server.reply(400, {
          'success': false,
          'error': 'Dữ liệu không hợp lệ',
        }),
        data: {'fullName': 'An', 'phone': ''},
      );

      await expectLater(
        repository.updateProfile(const BirthProfileForm(fullName: 'An')),
        throwsA(
          isA<AuthException>().having(
            (e) => e.message,
            'message',
            'Dữ liệu không hợp lệ',
          ),
        ),
      );
    },
  );

  group('updateAvatarFrame', () {
    test('đổi session token lấy JWT rồi PUT /v1/auth/me bằng JWT', () async {
      final dio = Dio(BaseOptions(baseUrl: 'https://tuvicuatoi.com/api'));
      final adapter = DioAdapter(dio: dio);
      final repository = ProfileRepository(dio);
      final headers = <String, Object?>{};
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            if (options.method == 'PUT') {
              headers.addAll(options.headers);
            }
            handler.next(options);
          },
        ),
      );
      adapter.onPost(
        '/auth/refresh/',
        (server) => server.reply(200, {
          'success': true,
          'access_token': 'jwt-abc',
          'expires_in': 1800,
        }),
      );
      adapter.onPut(
        '/v1/auth/me',
        (server) => server.reply(200, {
          'id': 'u1',
          'avatar_frame_id': 'avatar_clouds',
          'has_unlocked_avatar_frames': true,
        }),
        data: {'avatar_frame_id': 'avatar_clouds'},
      );

      final saved = await repository.updateAvatarFrame(AvatarFrame.clouds);

      expect(saved.frameId, 'avatar_clouds');
      expect(saved.unlocked, isTrue);
      expect(headers['Authorization'], 'Bearer jwt-abc');
    });

    test('máy chủ từ chối (403) thì báo chưa mở khoá', () async {
      final dio = Dio(BaseOptions(baseUrl: 'https://tuvicuatoi.com/api'));
      final adapter = DioAdapter(dio: dio);
      final repository = ProfileRepository(dio);
      adapter.onPost(
        '/auth/refresh/',
        (server) => server.reply(200, {'access_token': 'jwt-abc'}),
      );
      adapter.onPut(
        '/v1/auth/me',
        (server) => server.reply(403, {'detail': 'Bạn chưa mở khóa khung'}),
        data: {'avatar_frame_id': 'avatar_nghe'},
      );

      await expectLater(
        repository.updateAvatarFrame(AvatarFrame.nghe),
        throwsA(
          isA<AuthException>().having(
            (e) => e.message,
            'message',
            'Bạn chưa mở khóa khung',
          ),
        ),
      );
    });

    test('không lấy được JWT thì báo lỗi, không gọi PUT', () async {
      final dio = Dio(BaseOptions(baseUrl: 'https://tuvicuatoi.com/api'));
      DioAdapter(dio: dio).onPost(
        '/auth/refresh/',
        (server) => server.reply(200, {'success': true}),
      );
      await expectLater(
        ProfileRepository(dio).updateAvatarFrame(AvatarFrame.pearl),
        throwsA(isA<AuthException>()),
      );
    });
  });
}
