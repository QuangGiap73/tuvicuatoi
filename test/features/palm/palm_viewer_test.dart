import 'package:flutter_test/flutter_test.dart';
import 'package:tuvicuatoi/features/auth/domain/auth_user.dart';
import 'package:tuvicuatoi/features/horoscope/domain/saved_chart.dart';
import 'package:tuvicuatoi/features/palm/domain/palm_enums.dart';
import 'package:tuvicuatoi/features/palm/domain/palm_error.dart';
import 'package:tuvicuatoi/features/palm/domain/palm_photo_policy.dart';
import 'package:tuvicuatoi/features/palm/domain/palm_viewer.dart';

AuthUser _user({String? gender, String? birthDate, String? displayName}) =>
    AuthUser(
      id: 'u1',
      email: 'a@example.com',
      fullName: 'Nguyễn Văn A',
      displayName: displayName,
      coinBalance: 0,
      isPremium: false,
      role: 'member',
      authProvider: 'credentials',
      gender: gender,
      birthDate: birthDate,
    );

void main() {
  group('PalmViewer từ hồ sơ', () {
    test('đủ giới tính và ngày sinh: tiêu đề và dòng chi tiết có can chi', () {
      final viewer = PalmViewer.fromAuthUser(
        _user(gender: 'Nam', birthDate: '2004-08-23'),
      );
      expect(viewer.isOwn, isTrue);
      expect(viewer.isReady, isTrue);
      expect(viewer.headline, 'Nguyễn Văn A · Nam');
      expect(viewer.detail, '2004 · Giáp Thân');
    });

    test('ưu tiên tên hiển thị, thiếu thì dùng họ tên', () {
      expect(
        PalmViewer.fromAuthUser(_user(displayName: ' Tùng ')).name,
        'Tùng',
      );
      expect(PalmViewer.fromAuthUser(_user()).name, 'Nguyễn Văn A');
    });

    test('chưa có giới tính thì chưa sẵn sàng quét', () {
      final viewer = PalmViewer.fromAuthUser(_user(birthDate: '2004-08-23'));
      expect(viewer.isReady, isFalse);
      expect(viewer.headline, 'Nguyễn Văn A');
    });

    test('chưa có ngày sinh vẫn quét được, dòng chi tiết nói rõ', () {
      final viewer = PalmViewer.fromAuthUser(_user(gender: 'Nữ'));
      expect(viewer.isReady, isTrue);
      expect(viewer.gender, PalmGender.female);
      expect(viewer.detail, contains('Chưa có ngày sinh'));
    });

    test('năm âm lịch: sinh trước Tết lấy can chi của năm trước', () {
      // 01/01/1997 dương lịch vẫn thuộc năm Bính Tý (âm lịch 1996).
      final viewer = PalmViewer.fromAuthUser(
        _user(gender: 'Nam', birthDate: '1997-01-01'),
      );
      expect(viewer.detail, '1997 · Bính Tý');
    });
  });

  test('PalmViewer từ lá số mang theo mệnh nạp âm', () {
    final viewer = PalmViewer.fromChart(
      const SavedChart(
        id: 'c1',
        name: 'Lá Số Mẹ',
        gender: 'Nữ',
        solarDate: '1970-03-10',
        lunarDate: '',
        createdAt: '',
        menh: 'Sơn Hạ Hỏa',
      ),
    );
    expect(viewer.isOwn, isFalse);
    expect(viewer.name, 'Mẹ');
    expect(viewer.gender, PalmGender.female);
    expect(viewer.detail, endsWith('Sơn Hạ Hỏa'));
  });

  test('hai PalmViewer cùng dữ liệu bằng nhau (để select không dựng lại)', () {
    final a = PalmViewer.fromAuthUser(
      _user(gender: 'Nam', birthDate: '2004-08-23'),
    );
    final b = PalmViewer.fromAuthUser(
      _user(gender: 'Nam', birthDate: '2004-08-23'),
    );
    expect(a, b);
    expect(a.hashCode, b.hashCode);
  });

  group('PalmPhotoPolicy', () {
    test('ảnh hợp lệ', () {
      expect(PalmPhotoPolicy.check(path: '/t/a.jpg', bytes: 1000), isNull);
      expect(PalmPhotoPolicy.check(path: '/t/a.HEIC', bytes: 1000), isNull);
      expect(PalmPhotoPolicy.check(path: '/t/anh', bytes: 1000), isNull);
    });

    test('quá 15MB', () {
      expect(
        PalmPhotoPolicy.check(
          path: '/t/a.jpg',
          bytes: PalmPhotoPolicy.maxBytes + 1,
        ),
        PalmErrorKind.fileTooLarge,
      );
      expect(
        PalmPhotoPolicy.check(
          path: '/t/a.jpg',
          bytes: PalmPhotoPolicy.maxBytes,
        ),
        isNull,
      );
    });

    test('định dạng lạ', () {
      expect(
        PalmPhotoPolicy.check(path: '/t/a.gif', bytes: 10),
        PalmErrorKind.unsupportedFormat,
      );
      expect(
        PalmPhotoPolicy.check(path: '/t/a.exe', bytes: 10),
        PalmErrorKind.unsupportedFormat,
      );
    });
  });
}
