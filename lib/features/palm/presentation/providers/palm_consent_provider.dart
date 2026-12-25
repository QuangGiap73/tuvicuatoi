import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../data/palm_consent_store.dart';
import '../../state/palm_consent_state.dart';

/// Đồng ý NĐ13 được nhớ theo tài khoản: lần đầu để trống, đã đồng ý thì các
/// lần sau ô tích sẵn. Bỏ tích là thu hồi ngay.
class PalmConsent extends Notifier<PalmConsentState> {
  @override
  PalmConsentState build() {
    final userId = ref.watch(authSessionUserIdProvider);
    if (userId == null) return const PalmConsentState(loaded: true);
    Future.microtask(() => _load(userId));
    return const PalmConsentState();
  }

  Future<void> _load(String userId) async {
    final accepted = await ref
        .read(palmConsentStoreProvider)
        .isAccepted(userId);
    if (!ref.mounted) return;
    // Người dùng có thể đã tự tích trong lúc đang đọc: giữ lựa chọn mới nhất.
    state = state.copyWith(accepted: state.accepted || accepted, loaded: true);
  }

  Future<void> set(bool accepted) async {
    state = state.copyWith(accepted: accepted, loaded: true);
    final userId = ref.read(authSessionUserIdProvider);
    if (userId == null) return;
    await ref
        .read(palmConsentStoreProvider)
        .setAccepted(userId, accepted: accepted);
  }
}

final palmConsentProvider = NotifierProvider<PalmConsent, PalmConsentState>(
  PalmConsent.new,
);
