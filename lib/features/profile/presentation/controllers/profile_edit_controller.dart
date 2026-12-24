import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/birth/birth_profile.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../data/profile_repository.dart';
import '../../domain/birth_profile_form.dart';
import '../state/profile_edit_state.dart';

class ProfileEditController extends Notifier<ProfileEditState> {
  /// Hồ sơ lúc mở trang, dùng để biết người dùng đã sửa gì chưa.
  late BirthProfileForm initial;

  @override
  ProfileEditState build() {
    final user = ref.read(authControllerProvider).asData?.value?.user;
    initial = BirthProfileForm.fromUser(user);
    return ProfileEditState(
      date: initial.date,
      hour: initial.hour,
      gender: initial.gender,
    );
  }

  void setDate(BirthDate value) =>
      state = state.copyWith(date: value, clearError: true);
  void setHour(BirthHour value) =>
      state = state.copyWith(hour: value, clearError: true);
  void setGender(BirthGender value) =>
      state = state.copyWith(gender: value, clearError: true);

  /// Ghép họ tên/số điện thoại (từ ô nhập) với các lựa chọn đang giữ.
  BirthProfileForm currentForm({
    required String fullName,
    required String phone,
  }) => BirthProfileForm(
    fullName: fullName,
    phone: BirthProfileForm.digitsOnly(phone),
    date: state.date,
    hour: state.hour,
    gender: state.gender,
    savedSolarTime: initial.savedSolarTime,
  );

  bool isDirty(BirthProfileForm form) => form != initial;

  /// Lưu hồ sơ; trả true khi máy chủ nhận. Hồ sơ mới được áp vào phiên đăng
  /// nhập để mọi màn (Ví & Tôi, lập lá số, vận hạn) thấy ngay.
  Future<bool> submit(BirthProfileForm form) async {
    if (state.isSubmitting) return false;
    state = state.copyWith(
      status: ProfileEditStatus.submitting,
      clearError: true,
    );
    try {
      final saved = await ref
          .read(profileRepositoryProvider)
          .updateProfile(form);
      final auth = ref.read(authControllerProvider.notifier);
      if (saved != null) {
        auth.applyUser(saved);
      } else {
        await auth.refreshProfile();
      }
      if (!ref.mounted) return true;
      state = state.copyWith(status: ProfileEditStatus.idle);
      return true;
    } catch (error) {
      if (ref.mounted) {
        state = state.copyWith(
          status: ProfileEditStatus.failure,
          errorMessage: error.toString(),
        );
      }
      return false;
    }
  }
}
