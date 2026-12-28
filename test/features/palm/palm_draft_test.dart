import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tuvicuatoi/features/auth/presentation/controllers/auth_controller.dart';
import 'package:tuvicuatoi/features/palm/data/palm_photo_picker.dart';
import 'package:tuvicuatoi/features/palm/domain/palm_error.dart';
import 'package:tuvicuatoi/features/palm/presentation/providers/palm_draft_provider.dart';

import 'palm_fakes.dart';

late Directory _tmp;
late FakePalmPicker _picker;
late ProviderContainer _container;

File _file(String name, [int bytes = 4]) =>
    File('${_tmp.path}/$name')..writeAsBytesSync(List.filled(bytes, 1));

PalmDraft get _draft => _container.read(palmDraftProvider.notifier);

void main() {
  setUp(() {
    _tmp = Directory.systemTemp.createTempSync('palm_draft_');
    _picker = FakePalmPicker();
    _container = ProviderContainer(
      overrides: [palmPhotoPickerProvider.overrideWithValue(_picker)],
    );
    _container.listen(palmDraftProvider, (_, _) {});
  });
  tearDown(() {
    _container.dispose();
    try {
      _tmp.deleteSync(recursive: true);
    } on FileSystemException {
      // Thư mục tạm sẽ được hệ điều hành dọn.
    }
  });

  test('ảnh chụp trong app: ghi nhận nguồn camera và quyền xoá', () async {
    final photo = _file('chup.jpg');
    final result = await _draft.useCapturedPhoto(photo.path);
    expect(result, isA<PalmPicked>());
    final state = _container.read(palmDraftProvider);
    expect(state.photoPath, photo.path);
    expect(state.source, PalmPhotoSource.camera);
    expect(state.ownsFile, isTrue);
  });

  test('bỏ ảnh chụp trong app thì xoá tệp khỏi máy', () async {
    final photo = _file('chup.jpg');
    await _draft.useCapturedPhoto(photo.path);
    _draft.discard();
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(photo.existsSync(), isFalse);
    expect(_container.read(palmDraftProvider).photoPath, isNull);
    expect(_container.read(palmDraftProvider).source, isNull);
  });

  test('ảnh chọn từ thư viện không bao giờ bị xoá', () async {
    final photo = _file('thuvien.jpg');
    _picker.result = photo.path;
    await _draft.pick(PalmPhotoSource.gallery);
    expect(_container.read(palmDraftProvider).ownsFile, isFalse);
    _draft.discard();
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(photo.existsSync(), isTrue);
  });

  test('chụp ảnh mới thay ảnh cũ: ảnh cũ do app tạo bị xoá', () async {
    final first = _file('1.jpg');
    final second = _file('2.jpg');
    await _draft.useCapturedPhoto(first.path);
    await _draft.useCapturedPhoto(second.path);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(first.existsSync(), isFalse);
    expect(second.existsSync(), isTrue);
    expect(_container.read(palmDraftProvider).photoPath, second.path);
  });

  group('bản sao riêng của app (Android/iOS)', () {
    late ProviderContainer container;
    late _Uid uid;

    setUp(() {
      container = ProviderContainer(
        overrides: [
          palmPhotoPickerProvider.overrideWithValue(_picker),
          palmPickedPhotoIsPrivateCopyProvider.overrideWithValue(true),
          authSessionUserIdProvider.overrideWith(
            (ref) => ref.watch(_uidProvider),
          ),
        ],
      );
      container.listen(palmDraftProvider, (_, _) {});
      uid = container.read(_uidProvider.notifier)..set('a');
      addTearDown(container.dispose);
    });

    PalmDraft draft() => container.read(palmDraftProvider.notifier);
    Future<void> settle() =>
        Future<void>.delayed(const Duration(milliseconds: 50));

    test('ảnh từ thư viện là bản sao của app: bỏ ảnh thì xoá', () async {
      final photo = _file('thuvien.jpg');
      _picker.result = photo.path;
      await draft().pick(PalmPhotoSource.gallery);
      expect(container.read(palmDraftProvider).ownsFile, isTrue);
      draft().discard();
      await settle();
      expect(photo.existsSync(), isFalse);
    });

    test('đổi ảnh khác: bản sao cũ bị xoá, bản mới còn', () async {
      final first = _file('1.jpg');
      final second = _file('2.jpg');
      _picker.result = first.path;
      await draft().pick(PalmPhotoSource.gallery);
      _picker.result = second.path;
      await draft().pick(PalmPhotoSource.gallery);
      await settle();
      expect(first.existsSync(), isFalse);
      expect(second.existsSync(), isTrue);
    });

    test('ảnh không hợp lệ: bản sao bị xoá luôn', () async {
      final photo = _file('hong.gif');
      _picker.result = photo.path;
      final result = await draft().pick(PalmPhotoSource.gallery);
      expect(result, isA<PalmPickFailed>());
      expect(photo.existsSync(), isFalse);
    });

    test('đăng xuất / đổi tài khoản: bỏ ảnh nháp và xoá tệp', () async {
      final photo = _file('chup.jpg');
      await draft().useCapturedPhoto(photo.path);
      expect(container.read(palmDraftProvider).photoPath, photo.path);
      uid.set(null);
      await container.pump();
      await settle();
      expect(container.read(palmDraftProvider).photoPath, isNull);
      expect(photo.existsSync(), isFalse);
    });

    test('đăng xuất khi ảnh là tệp gốc của người dùng: không xoá', () async {
      final other = ProviderContainer(
        overrides: [
          palmPhotoPickerProvider.overrideWithValue(_picker),
          palmPickedPhotoIsPrivateCopyProvider.overrideWithValue(false),
        ],
      );
      addTearDown(other.dispose);
      other.listen(palmDraftProvider, (_, _) {});
      final photo = _file('goc.jpg');
      _picker.result = photo.path;
      await other
          .read(palmDraftProvider.notifier)
          .pick(PalmPhotoSource.gallery);
      other.dispose();
      await settle();
      expect(photo.existsSync(), isTrue);
    });
  });

  test('ảnh chụp không hợp lệ bị từ chối và xoá luôn', () async {
    final photo = _file('chup.gif');
    final result = await _draft.useCapturedPhoto(photo.path);
    expect(result, isA<PalmPickFailed>());
    expect(
      (result as PalmPickFailed).error.kind,
      PalmErrorKind.unsupportedFormat,
    );
    expect(photo.existsSync(), isFalse);
    expect(_container.read(palmDraftProvider).photoPath, isNull);
  });
}

class _Uid extends Notifier<String?> {
  @override
  String? build() => null;

  void set(String? value) => state = value;
}

final _uidProvider = NotifierProvider<_Uid, String?>(_Uid.new);
