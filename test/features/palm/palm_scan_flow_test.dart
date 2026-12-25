import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tuvicuatoi/features/auth/presentation/controllers/auth_controller.dart';
import 'package:tuvicuatoi/features/horoscope/presentation/controllers/my_charts_controller.dart';
import 'package:tuvicuatoi/features/palm/data/palm_photo_picker.dart';
import 'package:tuvicuatoi/features/palm/data/palm_repository.dart';
import 'package:tuvicuatoi/features/palm/domain/palm_analysis.dart';
import 'package:tuvicuatoi/features/palm/domain/palm_enums.dart';
import 'package:tuvicuatoi/features/palm/domain/palm_error.dart';
import 'package:tuvicuatoi/features/palm/state/palm_flow_state.dart';
import 'package:tuvicuatoi/features/palm/presentation/providers/palm_draft_provider.dart';
import 'package:tuvicuatoi/features/palm/presentation/providers/palm_scan_flow_provider.dart';

import 'palm_fakes.dart';

late FakePalmRepository _repo;
late FakePalmPicker _picker;
late ProviderContainer _container;
late Directory _tmp;

String _photo(String name) {
  final file = File('${_tmp.path}/$name')..writeAsBytesSync([1, 2, 3]);
  return file.path;
}

Future<void> _setUp({bool withGender = true}) async {
  _repo = FakePalmRepository();
  _picker = FakePalmPicker();
  _container = ProviderContainer(
    overrides: [
      authControllerProvider.overrideWith(
        () => FakePalmAuth(withGender ? palmTestUser : palmTestUserNoProfile),
      ),
      myChartsControllerProvider.overrideWith(_NoCharts.new),
      palmRepositoryProvider.overrideWithValue(_repo),
      palmPhotoPickerProvider.overrideWithValue(_picker),
    ],
  );
  addTearDown(_container.dispose);
  await _container.read(authControllerProvider.future);
  _picker.result = _photo('tay.jpg');
  await _container
      .read(palmDraftProvider.notifier)
      .pick(PalmPhotoSource.camera);
  // Giữ provider sống suốt bài thử (nó tự huỷ khi không ai nghe).
  _container.listen(palmScanFlowProvider, (_, _) {});
}

PalmFlowState get _state => _container.read(palmScanFlowProvider);
PalmScanFlow get _flow => _container.read(palmScanFlowProvider.notifier);

class _NoCharts extends MyChartsController {
  @override
  Future<void> load() async {}
}

void main() {
  setUp(() => _tmp = Directory.systemTemp.createTempSync('palm_flow_'));
  tearDown(() {
    try {
      _tmp.deleteSync(recursive: true);
    } on FileSystemException {
      // Thư mục tạm sẽ được hệ điều hành dọn.
    }
  });

  test('chạy trọn 3 bước và gửi đúng thông tin người xem', () async {
    await _setUp();
    await _flow.start();

    expect(_state.phase, PalmFlowPhase.done);
    expect(_repo.calls, ['upload', 'analyze', 'interpret']);
    expect(_state.took.keys, PalmStep.values);
    final result = _state.result!;
    expect(result.scanId, 'scan-1');
    expect(result.hand, PalmHand.left);
    expect(result.handNature, 'Tiên Thiên');
    final sent = _repo.profiles.first;
    expect(sent.gender, PalmGender.male);
    expect(sent.hand, PalmHand.left);
    expect((sent.birthYear, sent.birthMonth, sent.birthDay), (2004, 8, 23));
  });

  test(
    'máy chủ không nói tay nào: dùng tay Tiên Thiên của giới tính',
    () async {
      await _setUp();
      _repo.uploadResult = const PalmUpload(scanId: 's', isValidPalm: true);
      await _flow.start();
      expect(_state.result!.hand, PalmHand.left); // Nam Tả
    },
  );

  test('tay phải của nam là Hậu Thiên', () async {
    await _setUp();
    _repo.uploadResult = const PalmUpload(
      scanId: 's',
      isValidPalm: true,
      detectedHand: PalmHand.right,
    );
    await _flow.start();
    expect(_state.result!.handNature, 'Hậu Thiên');
  });

  test('lỗi ở bước phân tích: thử lại không tải ảnh lại', () async {
    await _setUp();
    _repo.failures['analyze'] = [PalmException.of(PalmErrorKind.server)];
    await _flow.start();

    expect(_state.phase, PalmFlowPhase.failed);
    expect(_state.step, PalmStep.analyze);
    expect(_state.error!.canRetry, isTrue);
    expect(_state.took.keys, [PalmStep.upload]);

    await _flow.retry();
    expect(_state.phase, PalmFlowPhase.done);
    expect(_repo.calls, ['upload', 'analyze', 'analyze', 'interpret']);
  });

  test('lỗi ở bước luận giải: thử lại chỉ chạy lại luận giải', () async {
    await _setUp();
    _repo.failures['interpret'] = [PalmException.of(PalmErrorKind.timeout)];
    await _flow.start();
    expect(_state.step, PalmStep.interpret);
    expect(_state.took.keys, [PalmStep.upload, PalmStep.analyze]);

    await _flow.retry();
    expect(_state.done, isTrue);
    expect(_repo.calls, ['upload', 'analyze', 'interpret', 'interpret']);
  });

  test('ảnh mờ ở bước tải lên: báo cần ảnh khác', () async {
    await _setUp();
    _repo.failures['upload'] = [PalmException.of(PalmErrorKind.blurry)];
    await _flow.start();
    expect(_state.failed, isTrue);
    expect(_state.step, PalmStep.upload);
    expect(_state.error!.needsNewPhoto, isTrue);
    expect(_repo.calls, ['upload']);
  });

  test('máy chủ báo không phải bàn tay: dừng, không phân tích', () async {
    await _setUp();
    _repo.uploadResult = const PalmUpload(scanId: 's', isValidPalm: false);
    await _flow.start();
    expect(_state.error!.kind, PalmErrorKind.noHand);
    expect(_repo.calls, ['upload']);
  });

  test('lỗi lạ được đổi thành lỗi chung tiếng Việt', () async {
    await _setUp();
    _repo.failures['upload'] = [StateError('boom')];
    await _flow.start();
    expect(_state.error!.kind, PalmErrorKind.unknown);
  });

  test('huỷ giữa chừng: kết quả đến muộn bị bỏ, không gọi bước sau', () async {
    await _setUp();
    final hold = _repo.holds['analyze'] = Completer<void>();
    final running = _flow.start();
    await Future<void>.delayed(Duration.zero);
    await Future<void>.delayed(Duration.zero);
    expect(_state.running, isTrue);
    expect(_state.step, PalmStep.analyze);

    _flow.cancel();
    expect(_state.phase, PalmFlowPhase.idle);
    hold.complete();
    await running;
    expect(_state.phase, PalmFlowPhase.idle);
    expect(_state.result, isNull);
    expect(_repo.calls, ['upload', 'analyze']);
  });

  test('bấm bắt đầu hai lần chỉ chạy một lượt', () async {
    await _setUp();
    final hold = _repo.holds['upload'] = Completer<void>();
    final first = _flow.start();
    await _flow.start();
    hold.complete();
    await first;
    expect(_repo.calls.where((c) => c == 'upload'), hasLength(1));
  });

  test('đã xong thì bắt đầu lại không tốn thêm lượt gọi', () async {
    await _setUp();
    await _flow.start();
    await _flow.start();
    expect(_repo.calls, ['upload', 'analyze', 'interpret']);
  });

  test('đổi ảnh thì bỏ kết quả cũ', () async {
    await _setUp();
    await _flow.start();
    expect(_state.done, isTrue);

    _picker.result = _photo('tay2.jpg');
    await _container
        .read(palmDraftProvider.notifier)
        .pick(PalmPhotoSource.gallery);
    expect(_state.phase, PalmFlowPhase.idle);
    expect(_state.result, isNull);
  });

  test('lỗi rồi bấm bắt đầu lại thì chạy tiếp từ bước lỗi', () async {
    await _setUp();
    _repo.failures['analyze'] = [PalmException.of(PalmErrorKind.offline)];
    await _flow.start();
    await _flow.start();
    expect(_state.done, isTrue);
    expect(_repo.calls.where((c) => c == 'upload'), hasLength(1));
  });

  test('hồ sơ chưa có giới tính: không gọi máy chủ', () async {
    await _setUp(withGender: false);
    await _flow.start();
    expect(_state.failed, isTrue);
    expect(_repo.calls, isEmpty);
  });
}
