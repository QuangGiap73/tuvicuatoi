import 'package:flutter_test/flutter_test.dart';
import 'package:tuvicuatoi/core/birth/birth_profile.dart';
import 'package:tuvicuatoi/features/auth/domain/auth_user.dart';
import 'package:tuvicuatoi/features/profile/domain/birth_profile_form.dart';
import 'package:tuvicuatoi/features/profile/presentation/widgets/phone_input_formatter.dart';
import 'package:flutter/services.dart';

AuthUser _user({
  String? phone,
  String? birthDate,
  String? birthTime,
  String? gender,
}) => AuthUser(
  id: 'u',
  email: 'a@b.vn',
  fullName: ' Nguyễn Hoàng Tùng ',
  coinBalance: 0,
  isPremium: false,
  role: 'member',
  authProvider: 'credentials',
  phone: phone,
  birthDate: birthDate,
  birthTime: birthTime,
  gender: gender,
);

void main() {
  group('BirthDate.tryParse', () {
    test('đọc YYYY-MM-DD, ISO có giờ và DD/MM/YYYY', () {
      const expected = BirthDate(day: 23, month: 8, year: 2004);
      expect(BirthDate.tryParse('2004-08-23'), expected);
      expect(BirthDate.tryParse('2004-08-23T00:00:00.000Z'), expected);
      expect(BirthDate.tryParse('23/08/2004'), expected);
      expect(expected.display, '23/08/2004');
      expect(expected.apiValue, '2004-08-23');
    });

    test('bỏ qua rỗng, sai định dạng và ngày không tồn tại', () {
      expect(BirthDate.tryParse(null), isNull);
      expect(BirthDate.tryParse(''), isNull);
      expect(BirthDate.tryParse('hôm qua'), isNull);
      expect(BirthDate.tryParse('2001-02-29'), isNull);
      expect(BirthDate.tryParse('31/04/2001'), isNull);
      expect(BirthDate.tryParse('1800-01-01'), isNull);
    });
  });

  group('BirthHour', () {
    test('giờ bất kỳ rơi đúng canh, Tý gộp 23h–0h', () {
      expect(BirthHour.fromHour(23), BirthHour.ty);
      expect(BirthHour.fromHour(0), BirthHour.ty);
      expect(BirthHour.fromHour(1), BirthHour.suu);
      expect(BirthHour.fromHour(2), BirthHour.suu);
      expect(BirthHour.fromHour(6), BirthHour.mao);
      expect(BirthHour.fromHour(14), BirthHour.mui);
      expect(BirthHour.fromHour(22), BirthHour.hoi);
    });

    test('đọc solarTime dạng giờ, khoảng giờ và tên canh', () {
      expect(BirthHour.tryParse('06:30'), BirthHour.mao);
      expect(BirthHour.tryParse('05:00 - 06:59'), BirthHour.mao);
      expect(BirthHour.tryParse('Giờ Mùi'), BirthHour.mui);
      expect(BirthHour.tryParse('Tỵ'), BirthHour.ti);
      expect(BirthHour.tryParse(''), isNull);
      expect(BirthHour.tryParse('25:00'), isNull);
    });

    test('nhãn gọn và giá trị gửi lên', () {
      expect(BirthHour.mui.gridLabel, 'Mùi 13–15');
      expect(BirthHour.ty.gridLabel, 'Tý 23–01');
      expect(BirthHour.mui.solarTimeValue, '13:00');
      expect(BirthHour.ty.solarTimeValue, '23:00');
      for (final hour in BirthHour.values) {
        expect(BirthHour.tryParse(hour.solarTimeValue), hour);
      }
    });
  });

  group('BirthGender.tryParse', () {
    test('nhận mọi dạng máy chủ từng trả', () {
      expect(BirthGender.tryParse('Nam'), BirthGender.male);
      expect(BirthGender.tryParse('MALE'), BirthGender.male);
      expect(BirthGender.tryParse('Nữ'), BirthGender.female);
      expect(BirthGender.tryParse('female'), BirthGender.female);
      expect(BirthGender.tryParse('OTHER'), isNull);
      expect(BirthGender.tryParse(null), isNull);
    });
  });

  group('BirthSummary.fromSolarDate', () {
    test('sinh trước Lập Xuân thuộc Can Chi năm trước', () {
      const gender = BirthGender.male;
      final jan = BirthSummary.fromSolarDate(
        const BirthDate(day: 15, month: 1, year: 2004),
        gender,
      );
      final aug = BirthSummary.fromSolarDate(
        const BirthDate(day: 23, month: 8, year: 2004),
        gender,
      );
      expect(jan.canChi, 'Quý Mùi');
      expect(aug.canChi, 'Giáp Thân');
      expect(aug.napAm, 'Tuyền Trung Thủy');
      expect(aug.palaceName, 'Khôn');
    });
  });

  group('BirthProfileForm', () {
    test('dựng từ hồ sơ máy chủ và chuẩn hoá', () {
      final form = BirthProfileForm.fromUser(
        _user(
          phone: '0912 345 678',
          birthDate: '2004-08-23',
          birthTime: '14:10',
          gender: 'Nam',
        ),
      );
      expect(form.fullName, 'Nguyễn Hoàng Tùng');
      expect(form.phone, '0912345678');
      expect(form.date, const BirthDate(day: 23, month: 8, year: 2004));
      expect(form.hour, BirthHour.mui);
      expect(form.gender, BirthGender.male);
    });

    test('dữ liệu cũ hỏng không làm hỏng form', () {
      final form = BirthProfileForm.fromUser(
        _user(birthDate: 'xx', birthTime: '??', gender: 'OTHER'),
      );
      expect(form.date, isNull);
      expect(form.hour, isNull);
      expect(form.gender, isNull);
    });

    test('đổi canh giờ thì gửi đầu canh, giữ canh cũ thì giữ giờ đã lưu', () {
      final saved = BirthProfileForm.fromUser(_user(birthTime: '14:10'));
      expect(saved.solarTime, '14:10');
      expect(saved.copyWith(hour: BirthHour.mui).solarTime, '14:10');
      expect(saved.copyWith(hour: BirthHour.dau).solarTime, '17:00');
    });

    test('body chỉ chứa trường đã khai, giới tính là Nam/Nữ', () {
      expect(
        const BirthProfileForm(
          fullName: ' An ',
          phone: '0912345678',
        ).toRequestBody(),
        {'fullName': 'An', 'phone': '0912345678'},
      );
      expect(
        BirthProfileForm(
          fullName: 'An',
          date: const BirthDate(day: 5, month: 1, year: 1999),
          hour: BirthHour.ty,
          gender: BirthGender.female,
        ).toRequestBody(),
        {
          'fullName': 'An',
          'phone': '',
          'birthDate': '1999-01-05',
          'solarTime': '23:00',
          'gender': 'Nữ',
        },
      );
    });

    test('kiểm tra họ tên và số điện thoại', () {
      expect(const BirthProfileForm().nameError, isNotNull);
      expect(const BirthProfileForm(fullName: 'An').nameError, isNull);
      expect(const BirthProfileForm(phone: '').phoneError, isNull);
      expect(const BirthProfileForm(phone: '12345').phoneError, isNotNull);
      expect(const BirthProfileForm(phone: '0912345678').phoneError, isNull);
      expect(
        const BirthProfileForm(phone: '091234567890').phoneError,
        isNotNull,
      );
    });

    test('so sánh giá trị, bỏ qua khoảng trắng thừa ở họ tên', () {
      expect(
        const BirthProfileForm(fullName: ' An '),
        const BirthProfileForm(fullName: 'An'),
      );
      expect(
        const BirthProfileForm(fullName: 'An'),
        isNot(const BirthProfileForm(fullName: 'An', phone: '0912345678')),
      );
    });
  });

  group('PhoneInputFormatter', () {
    TextEditingValue run(String text, [int? cursor]) =>
        const PhoneInputFormatter().formatEditUpdate(
          TextEditingValue.empty,
          TextEditingValue(
            text: text,
            selection: TextSelection.collapsed(offset: cursor ?? text.length),
          ),
        );

    test('nhóm 4-3-3 và loại ký tự không phải số', () {
      expect(run('0912345678').text, '0912 345 678');
      expect(run('09a1-2 345').text, '0912 345');
      expect(run('0912345678999').text, '0912 345 6789');
    });

    test('con trỏ nằm đúng sau chữ số vừa gõ', () {
      final value = run('09123', 5);
      expect(value.text, '0912 3');
      expect(value.selection.baseOffset, 6);
    });
  });
}
