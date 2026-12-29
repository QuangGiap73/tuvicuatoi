import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tuvicuatoi/features/auth/presentation/controllers/auth_controller.dart';
import 'package:tuvicuatoi/features/auth/domain/auth_user.dart';
import 'package:tuvicuatoi/features/kinh_dich/domain/kd_cast.dart';
import 'package:tuvicuatoi/features/kinh_dich/presentation/providers/kd_interpret_provider.dart';
import 'package:tuvicuatoi/features/kinh_dich/presentation/providers/kd_result_provider.dart';
import 'package:tuvicuatoi/features/kinh_dich/presentation/providers/kd_result_tab_provider.dart';
import 'package:tuvicuatoi/features/kinh_dich/state/kd_interpret_state.dart';

import 'kd_fixtures.dart';

class _Auth extends AuthController {
  @override
  Future<AuthSession?> build() async => null;
}

/// Luận giải giả: chỉ để đổi trạng thái chạy / xong, không gọi gì ra ngoài.
class _StubInterpret extends KdInterpretController {
  @override
  KdInterpretState build() => const KdInterpretState();

  void set(KdInterpretState s) => state = s;
}

ProviderContainer _make() {
  final c = ProviderContainer(
    overrides: [
      authControllerProvider.overrideWith(_Auth.new),
      kdInterpretProvider.overrideWith(_StubInterpret.new),
    ],
  );
  addTearDown(c.dispose);
  // autoDispose: giữ sống suốt bài test như khi màn hình đang mở.
  c.listen(kdResultTabProvider, (_, _) {});
  return c;
}

KdCast _cast() => KdCast.fromBody(kdFixture('cast_one_moving'));

void main() {
  test('mặc định là "Lời quẻ", thứ tự tab đúng như thiết kế', () {
    final c = _make();
    c.read(kdResultProvider.notifier).open(_cast());
    expect(c.read(kdResultTabProvider), KdResultTab.reading);
    expect(
      [for (final t in KdResultTab.values) t.label],
      ['Lời quẻ', 'Lục Hào', 'Luận giải'],
    );
  });

  test('chọn tab; mở lá quẻ khác thì về "Lời quẻ"', () {
    final c = _make();
    c.read(kdResultProvider.notifier).open(_cast());
    c.read(kdResultTabProvider.notifier).select(KdResultTab.board);
    expect(c.read(kdResultTabProvider), KdResultTab.board);
    c.read(kdResultProvider.notifier).open(_cast());
    expect(c.read(kdResultTabProvider), KdResultTab.reading);
  });

  test('bắt đầu luận giải thì tự sang tab "Luận giải AI"', () async {
    final c = _make();
    c.read(kdResultProvider.notifier).open(_cast());
    // Như khi màn hình đang mở: tab đã dựng lại theo lá quẻ mới.
    expect(c.read(kdResultTabProvider), KdResultTab.reading);
    final stub = c.read(kdInterpretProvider.notifier) as _StubInterpret;
    stub.set(const KdInterpretState(phase: KdInterpretPhase.running));
    await pumpEventQueue();
    expect(c.read(kdResultTabProvider), KdResultTab.ai);
  });

  test('đổi tab khi đang chạy: ở yên tab đã chọn, bài vẫn chạy tiếp', () {
    final c = _make();
    c.read(kdResultProvider.notifier).open(_cast());
    expect(c.read(kdResultTabProvider), KdResultTab.reading);
    final stub = c.read(kdInterpretProvider.notifier) as _StubInterpret;
    stub.set(const KdInterpretState(phase: KdInterpretPhase.running));
    c.read(kdResultTabProvider.notifier).select(KdResultTab.board);
    expect(c.read(kdResultTabProvider), KdResultTab.board);
    expect(c.read(kdInterpretProvider).running, isTrue);
    // Chạy xong cũng không kéo người dùng về lại.
    stub.set(const KdInterpretState(phase: KdInterpretPhase.done, text: 'x'));
    expect(c.read(kdResultTabProvider), KdResultTab.board);
  });

  test('lá quẻ mở từ sổ kèm bài luận có sẵn: vào thẳng "Luận giải AI"', () {
    final c = _make();
    c
        .read(kdResultProvider.notifier)
        .open(_cast(), interpretation: 'Bài luận đã lưu.');
    expect(c.read(kdResultTabProvider), KdResultTab.ai);
  });
}
