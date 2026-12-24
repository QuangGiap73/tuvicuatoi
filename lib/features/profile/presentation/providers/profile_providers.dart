import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/domain/auth_user.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../controllers/profile_edit_controller.dart';
import '../state/profile_edit_state.dart';

/// The current server-backed profile. Widgets depending on this provider only
/// rebuild when the AuthUser instance changes, not for unrelated auth state.
final currentProfileProvider = Provider<AuthUser?>((ref) {
  return ref.watch(
    authControllerProvider.select((state) => state.asData?.value?.user),
  );
});

/// Auto-disposed after leaving the edit flow, so error/success state never
/// leaks into a later edit session.
final profileEditControllerProvider =
    NotifierProvider.autoDispose<ProfileEditController, ProfileEditState>(
      ProfileEditController.new,
    );
