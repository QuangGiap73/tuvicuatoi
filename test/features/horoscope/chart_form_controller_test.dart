import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:tuvicuatoi/core/birth/birth_profile.dart';
import 'package:tuvicuatoi/features/auth/domain/auth_user.dart';
import 'package:tuvicuatoi/features/auth/presentation/controllers/auth_controller.dart';
import 'package:tuvicuatoi/features/horoscope/presentation/providers/chart_form_providers.dart';
import 'package:tuvicuatoi/features/horoscope/presentation/state/chart_form_state.dart';

import '../daily_fortune/daily_page_harness.dart';

AuthSession _session({bool withBirth = true}) => AuthSession(
  token: 't',
  user: AuthUser(
    id: 'u1',
    email: 'a@b.vn',
    fullName: 'Nguyễn Hoàng Tùng',
    coinBalance: 90,
    isPremium: false,
    role: 'member',
    authProvider: 'credentials',
    birthDate: withBirth ? '2004-08-23' : null,
    birthTime: withBirth ? '14:10' : null,
    gender: withBirth ? 'Nữ' : null,
  ),
);

Future<ProviderContainer> _container({bool withBirth = true}) async {
  final List<Override> overrides = [
    authControllerProvider.overrideWith(
      () => FakeAuth(_session(withBirth: withBirth)),
    ),
  ];
  final container = ProviderContainer(overrides: overrides);
  addTearDown(container.dispose);
  await container.read(authControllerProvider.future);
  container.listen(chartFormControllerProvider, (_, _) {});
  return container;
}

void main() {
  test('điền sẵn từ hồ sơ bản mệnh', () async {
    final c = await _container();
    final s = c.read(chartFormControllerProvider);
    expect(s.subject, ChartSubject.self);
    expect(s.fullName, 'Nguyễn Hoàng Tùng');
    expect(s.gender, BirthGender.female);
    expect(s.date, const BirthDate(day: 23, month: 8, year: 2004));
    expect(s.hour, BirthHour.mui);
    expect(s.viewYear, DateTime.now().year);
    expect(s.conversion!.lunarLabel, '08/07 Giáp Thân');
  });

  test('hồ sơ trống thì form trống và báo từng lỗi theo thứ tự', () async {
    final c = await _container(withBirth: false);
    final form = c.read(chartFormControllerProvider.notifier);
    form.setFullName('  ');
    expect(form.validate(), isFalse);
    expect(
      c.read(chartFormControllerProvider).errorMessage,
      'Vui lòng nhập họ và tên đương số.',
    );
    form.setFullName('An');
    expect(form.validate(), isFalse);
    expect(
      c.read(chartFormControllerProvider).errorMessage,
      'Vui lòng chọn ngày sinh.',
    );
    form.setDate(const BirthDate(day: 1, month: 1, year: 2000));
    expect(form.validate(), isFalse);
    expect(
      c.read(chartFormControllerProvider).errorMessage,
      'Vui lòng chọn giờ sinh.',
    );
    form.setHour(BirthHour.ty);
    expect(form.validate(), isTrue);
    expect(c.read(chartFormControllerProvider).errorMessage, isNull);
  });

  test('chặn ngày sinh ở tương lai', () {
    final state = ChartFormState(
      viewYear: 2026,
      fullName: 'An',
      date: const BirthDate(day: 2, month: 1, year: 2030),
      hour: BirthHour.ty,
    );
    expect(
      state.validate(now: DateTime(2026, 12, 23)),
      'Ngày sinh không thể ở tương lai.',
    );
  });

  test(
    'chip Người thân là bản nháp riêng và quay lại không mất dữ liệu',
    () async {
      final c = await _container();
      final form = c.read(chartFormControllerProvider.notifier);
      final target = DateTime.now().year + 1;
      form.shiftViewYear(1);
      form.setSubject(ChartSubject.relative);
      var s = c.read(chartFormControllerProvider);
      expect(s.subject, ChartSubject.relative);
      expect(s.fullName, isEmpty);
      expect(s.date, isNull);
      expect(s.hour, isNull);
      expect(s.viewYear, target, reason: 'năm xem dùng chung cho cả hai chip');

      form.setFullName('Mẹ');
      form.setSubject(ChartSubject.self);
      s = c.read(chartFormControllerProvider);
      expect(s.fullName, 'Nguyễn Hoàng Tùng');
      expect(s.date, const BirthDate(day: 23, month: 8, year: 2004));

      form.setSubject(ChartSubject.relative);
      expect(c.read(chartFormControllerProvider).fullName, 'Mẹ');
    },
  );

  test('đổi lịch quy đổi ngày đã chọn qua lại', () async {
    final c = await _container();
    final form = c.read(chartFormControllerProvider.notifier);
    form.setCalendar(BirthCalendar.lunar);
    var s = c.read(chartFormControllerProvider);
    expect(s.date, const BirthDate(day: 8, month: 7, year: 2004));
    expect(s.isLeap, isFalse);
    expect(s.conversion!.solar.display, '23/08/2004');

    form.setCalendar(BirthCalendar.solar);
    s = c.read(chartFormControllerProvider);
    expect(s.date, const BirthDate(day: 23, month: 8, year: 2004));
  });

  test('ngày âm không tồn tại bị chặn và đổi lịch thì xoá ngày', () async {
    final c = await _container();
    final form = c.read(chartFormControllerProvider.notifier);
    form.setCalendar(BirthCalendar.lunar);
    // 2004 có nhuận tháng 2, không có nhuận tháng 7.
    form.setLeap(true);
    expect(form.validate(), isFalse);
    expect(
      c.read(chartFormControllerProvider).errorMessage,
      contains('Ngày âm lịch này không tồn tại'),
    );
    form.setCalendar(BirthCalendar.solar);
    expect(c.read(chartFormControllerProvider).date, isNull);
  });

  test('yêu cầu gửi máy chủ: dương lịch', () async {
    final c = await _container();
    final form = c.read(chartFormControllerProvider.notifier);
    final request = form.toRequest();
    expect(request.toJson(), {
      'name': 'Nguyễn Hoàng Tùng',
      'gender': 'Nữ',
      'day': 23,
      'month': 8,
      'year': 2004,
      'hour': 13,
      'calendarType': 'solar',
    });
    expect(request.viewYear, DateTime.now().year);
  });

  test('yêu cầu gửi máy chủ: âm lịch thường giữ nguyên ngày âm', () async {
    final c = await _container();
    final form = c.read(chartFormControllerProvider.notifier);
    form.setCalendar(BirthCalendar.lunar);
    form.setHour(BirthHour.ty);
    final json = form.toRequest().toJson();
    expect(json['calendarType'], 'lunar');
    expect((json['day'], json['month'], json['year']), (8, 7, 2004));
    expect(json['hour'], 23, reason: 'giờ Tý gộp bắt đầu lúc 23h');
  });

  test(
    'tháng nhuận được quy sang dương lịch vì máy chủ không có cờ nhuận',
    () async {
      final c = await _container();
      final form = c.read(chartFormControllerProvider.notifier);
      form.setCalendar(BirthCalendar.lunar);
      form.setDate(const BirthDate(day: 1, month: 6, year: 2025));
      form.setLeap(true);
      expect(form.validate(), isTrue);
      final json = form.toRequest().toJson();
      expect(json['calendarType'], 'solar');
      expect((json['day'], json['month'], json['year']), (25, 7, 2025));
    },
  );

  test('năm xem không lùi quá năm sinh âm lịch', () async {
    final c = await _container();
    final form = c.read(chartFormControllerProvider.notifier);
    final year = DateTime.now().year;
    form.shiftViewYear(-(year - 2004));
    expect(c.read(chartFormControllerProvider).viewYear, 2004);
    form.shiftViewYear(-1);
    expect(c.read(chartFormControllerProvider).viewYear, 2004);
    form.shiftViewYear(1);
    expect(c.read(chartFormControllerProvider).viewYear, 2005);
  });
}
