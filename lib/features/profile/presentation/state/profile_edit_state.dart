import '../../../../core/birth/birth_profile.dart';

enum ProfileEditStatus { idle, submitting, failure }

/// Phần của form SH-05 cần theo dõi để vẽ lại: ngày, giờ, giới tính và trạng
/// thái lưu. Họ tên và số điện thoại nằm ở `TextEditingController` của trang
/// nên gõ phím không làm vẽ lại các phần khác.
class ProfileEditState {
  const ProfileEditState({
    this.date,
    this.hour,
    this.gender,
    this.status = ProfileEditStatus.idle,
    this.errorMessage,
  });

  final BirthDate? date;
  final BirthHour? hour;
  final BirthGender? gender;
  final ProfileEditStatus status;
  final String? errorMessage;

  bool get isSubmitting => status == ProfileEditStatus.submitting;

  ProfileEditState copyWith({
    BirthDate? date,
    BirthHour? hour,
    BirthGender? gender,
    ProfileEditStatus? status,
    String? errorMessage,
    bool clearError = false,
  }) => ProfileEditState(
    date: date ?? this.date,
    hour: hour ?? this.hour,
    gender: gender ?? this.gender,
    status: status ?? this.status,
    errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
  );
}
