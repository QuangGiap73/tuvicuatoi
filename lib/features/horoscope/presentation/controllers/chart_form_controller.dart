import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/birth/birth_profile.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../profile/domain/birth_profile_form.dart';
import '../../domain/chart_request.dart';
import '../state/chart_form_state.dart';

/// Form "Lập Lá Số Tử Vi Mới" (TV-01).
///
/// Chip "Thông tin của tôi" điền sẵn từ hồ sơ bản mệnh nhưng không ghi ngược
/// lại hồ sơ; chip "Người thân" là bản nháp riêng, đổi qua lại không mất dữ liệu.
class ChartFormController extends Notifier<ChartFormState> {
  /// Bản nháp của chip đang không được chọn.
  ChartFormState? _otherDraft;

  @override
  ChartFormState build() {
    final user = ref.read(authControllerProvider).asData?.value?.user;
    final profile = BirthProfileForm.fromUser(user);
    return ChartFormState(
      viewYear: DateTime.now().year,
      fullName: profile.fullName,
      gender: profile.gender ?? BirthGender.male,
      date: profile.date,
      hour: profile.hour,
    );
  }

  void setSubject(ChartSubject subject) {
    if (subject == state.subject) return;
    // Form luôn khởi tạo ở chip "Thông tin của tôi" nên bản nháp còn thiếu
    // chỉ có thể là của "Người thân": bắt đầu từ form trống.
    final next = _otherDraft ?? ChartFormState(viewYear: state.viewYear);
    _otherDraft = state;
    state = next.copyWith(
      subject: subject,
      viewYear: state.viewYear,
      clearError: true,
    );
  }

  void setFullName(String value) =>
      state = state.copyWith(fullName: value, clearError: true);

  void setGender(BirthGender value) =>
      state = state.copyWith(gender: value, clearError: true);

  void setDate(BirthDate value) =>
      state = state.copyWith(date: value, clearError: true);

  void setLeap(bool value) =>
      state = state.copyWith(isLeap: value, clearError: true);

  void setHour(BirthHour value) =>
      state = state.copyWith(hour: value, clearError: true);

  /// Đổi lịch hiển thị và quy đổi ngày đã chọn sang lịch mới.
  void setCalendar(BirthCalendar calendar) {
    if (calendar == state.calendar) return;
    final converted = state.conversion;
    if (state.date == null) {
      state = state.copyWith(calendar: calendar, clearError: true);
      return;
    }
    // Ngày không quy đổi được (hoặc lệch khỏi phạm vi bánh xe) thì xoá để
    // người dùng chọn lại, thay vì hiểu nhầm số ngày âm là ngày dương.
    final date = converted == null
        ? null
        : calendar == BirthCalendar.lunar
        ? converted.lunarDate
        : converted.solar;
    if (date == null || date.year < 1900) {
      state = state.copyWith(
        calendar: calendar,
        clearDate: true,
        isLeap: false,
        clearError: true,
      );
      return;
    }
    state = state.copyWith(
      calendar: calendar,
      date: date,
      isLeap: calendar == BirthCalendar.lunar && converted!.lunar.isLeapMonth,
      clearError: true,
    );
  }

  static const _firstViewYear = 1900;
  static const _lastViewYear = 2100;

  /// Năm xem không được trước năm sinh (tuổi âm tối thiểu là 1).
  void shiftViewYear(int delta) {
    final min = state.lunarBirthYear ?? _firstViewYear;
    final next = (state.viewYear + delta).clamp(min, _lastViewYear);
    if (next != state.viewYear) state = state.copyWith(viewYear: next);
  }

  bool validate() {
    final error = state.validate();
    state = state.copyWith(errorMessage: error, clearError: error == null);
    return error == null;
  }

  /// Yêu cầu gửi `/chart/generate`. Gọi sau khi [validate] thành công.
  ///
  /// Ngày âm thường gửi nguyên văn kèm `calendarType: lunar`. Máy chủ không có
  /// trường tháng nhuận nên ngày thuộc tháng nhuận được quy sang dương lịch.
  ChartRequest toRequest() {
    final s = state;
    final conversion = s.conversion!;
    final sendLunar = s.calendar == BirthCalendar.lunar && !s.isLeap;
    final date = sendLunar ? s.date! : conversion.solar;
    return ChartRequest(
      name: s.fullName,
      gender: s.gender.apiValue,
      day: date.day,
      month: date.month,
      year: date.year,
      hour: s.hour!.startHour,
      calendarType: sendLunar ? 'lunar' : 'solar',
      viewYear: s.viewYear,
    );
  }
}
