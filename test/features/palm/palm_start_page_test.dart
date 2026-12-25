import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:tuvicuatoi/app/router/app_router.dart';
import 'package:tuvicuatoi/core/assets/heritage_art.dart';
import 'package:tuvicuatoi/core/widgets/heritage/heritage_caps_button.dart';
import 'package:tuvicuatoi/features/auth/domain/auth_user.dart';
import 'package:tuvicuatoi/features/auth/presentation/controllers/auth_controller.dart';
import 'package:tuvicuatoi/features/horoscope/domain/saved_chart.dart';
import 'package:tuvicuatoi/features/horoscope/presentation/controllers/my_charts_controller.dart';
import 'package:tuvicuatoi/features/horoscope/presentation/state/my_charts_state.dart';
import 'package:tuvicuatoi/features/palm/data/palm_consent_store.dart';
import 'package:tuvicuatoi/features/palm/data/palm_photo_picker.dart';
import 'package:tuvicuatoi/features/palm/domain/palm_error.dart';
import 'package:tuvicuatoi/features/palm/presentation/pages/palm_start_page.dart';
import 'package:tuvicuatoi/features/palm/presentation/providers/palm_draft_provider.dart';

class _Auth extends AuthController {
  _Auth(this.user);
  final AuthUser? user;

  @override
  Future<AuthSession?> build() async =>
      user == null ? null : AuthSession(token: 't', user: user!);
}

class _Charts extends MyChartsController {
  _Charts(this.charts);
  final List<SavedChart> charts;

  @override
  MyChartsState build() => MyChartsState(charts: charts);

  @override
  Future<void> load() async {}
}

class _Store implements PalmConsentStore {
  _Store([Set<String>? accepted]) : accepted = accepted ?? {};
  final Set<String> accepted;

  @override
  Future<bool> isAccepted(String userId) async => accepted.contains(userId);

  @override
  Future<void> setAccepted(String userId, {required bool accepted}) async {
    accepted ? this.accepted.add(userId) : this.accepted.remove(userId);
  }
}

class _Picker implements PalmPhotoPicker {
  String? result;
  PalmException? error;
  final calls = <PalmPhotoSource>[];

  @override
  Future<String?> pick(PalmPhotoSource source) async {
    calls.add(source);
    if (error != null) throw error!;
    return result;
  }
}

const _user = AuthUser(
  id: 'u1',
  email: 'a@example.com',
  fullName: 'Nguyễn Hoàng Tùng',
  coinBalance: 0,
  isPremium: false,
  role: 'member',
  authProvider: 'credentials',
  gender: 'Nam',
  birthDate: '2004-08-23',
);

const _mother = SavedChart(
  id: 'c1',
  name: 'Lá Số Mẹ',
  gender: 'Nữ',
  solarDate: '1970-03-10',
  lunarDate: '',
  createdAt: '',
  menh: 'Sơn Hạ Hỏa',
);

late _Picker _picker;
late _Store _store;
late GoRouter _router;
late ProviderContainer _container;
late Directory _tmp;

Future<void> _pump(
  WidgetTester tester, {
  AuthUser? user = _user,
  Set<String>? consented,
  List<SavedChart> charts = const [_mother],
  Size size = const Size(390, 800),
}) async {
  tester.view.physicalSize = size * 2;
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await tester.runAsync(HeritageArt.preload);
  _picker = _Picker();
  _store = _Store(consented);
  _router = GoRouter(
    routes: [
      GoRoute(path: '/', builder: (_, _) => const PalmStartPage()),
      GoRoute(
        path: AppRoute.palmCamera,
        builder: (_, _) => const Scaffold(body: Text('màn camera')),
      ),
      GoRoute(
        path: AppRoute.palmHistory,
        builder: (_, _) => const Scaffold(body: Text('màn kết quả cũ')),
      ),
      GoRoute(
        path: AppRoute.palmReview,
        builder: (_, _) => const Scaffold(body: Text('màn xem lại')),
      ),
      GoRoute(
        path: AppRoute.personalProfile,
        builder: (_, _) => const Scaffold(body: Text('hồ sơ bản mệnh')),
      ),
    ],
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authControllerProvider.overrideWith(() => _Auth(user)),
        myChartsControllerProvider.overrideWith(() => _Charts(charts)),
        palmConsentStoreProvider.overrideWithValue(_store),
        palmPhotoPickerProvider.overrideWithValue(_picker),
      ],
      child: MaterialApp.router(routerConfig: _router),
    ),
  );
  _container = ProviderScope.containerOf(
    tester.element(find.byType(PalmStartPage)),
  );
  await tester.pump();
  await tester.pump();
  await tester.pump();
}

bool _enabled(WidgetTester tester, String label) =>
    tester
        .widget<HeritageCapsButton>(
          find.widgetWithText(HeritageCapsButton, label),
        )
        .onPressed !=
    null;

/// Chạm nút chọn ảnh; việc đọc kích thước tệp là I/O thật nên phải chạy ngoài
/// đồng hồ giả của bài test.
Future<void> _tapPick(
  WidgetTester tester,
  String label, {
  bool settle = true,
}) async {
  await tester.tap(find.text(label));
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 100)),
  );
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
  }
}

Future<void> _tickConsent(WidgetTester tester) async {
  await tester.tap(find.text('Cam kết bảo mật sinh trắc học NĐ13'));
  await tester.pump();
  await tester.pump();
}

String _photo({String name = 'tay.jpg', int bytes = 100}) {
  final file = File('${_tmp.path}/$name')
    ..writeAsBytesSync(List.filled(bytes, 1));
  return file.path;
}

void main() {
  setUp(() => _tmp = Directory.systemTemp.createTempSync('palm_start_'));
  tearDown(() {
    try {
      _tmp.deleteSync(recursive: true);
    } on FileSystemException {
      // Thư mục tạm của hệ điều hành sẽ tự dọn.
    }
  });

  testWidgets('hiển thị giới thiệu, người xem và hai nút quét', (tester) async {
    await _pump(tester);
    expect(find.text('Tuệ Chỉ AI'), findsOneWidget);
    expect(find.text('Giải Mã 4 Đường Tam Tài — 16 Hồi'), findsOneWidget);
    expect(find.text('Nguyễn Hoàng Tùng · Nam'), findsOneWidget);
    expect(find.text('2004 · Giáp Thân'), findsOneWidget);
    expect(
      find.text('Hệ thống tự nhận diện tay trái hoặc tay phải từ ảnh.'),
      findsOneWidget,
    );
    expect(find.text('Mở Camera Quét Bàn Tay'), findsOneWidget);
    expect(find.text('Chọn Ảnh Từ Thư Viện'), findsOneWidget);
  });

  testWidgets('chưa tích cam kết: hai nút khóa và có lời nhắc', (tester) async {
    await _pump(tester);
    expect(_enabled(tester, 'Mở Camera Quét Bàn Tay'), isFalse);
    expect(_enabled(tester, 'Chọn Ảnh Từ Thư Viện'), isFalse);
    expect(find.textContaining('Hãy tích vào ô cam kết'), findsOneWidget);
    expect(_picker.calls, isEmpty);
  });

  testWidgets('tích cam kết thì mở khóa nút, lưu lại và bỏ lời nhắc', (
    tester,
  ) async {
    await _pump(tester);
    await _tickConsent(tester);
    expect(_enabled(tester, 'Mở Camera Quét Bàn Tay'), isTrue);
    expect(find.textContaining('Hãy tích vào ô cam kết'), findsNothing);
    expect(_store.accepted, {'u1'});
  });

  testWidgets('bỏ tích là thu hồi đồng ý ngay', (tester) async {
    await _pump(tester, consented: {'u1'});
    expect(_enabled(tester, 'Mở Camera Quét Bàn Tay'), isTrue);
    await _tickConsent(tester);
    expect(_enabled(tester, 'Mở Camera Quét Bàn Tay'), isFalse);
    expect(_store.accepted, isEmpty);
  });

  testWidgets('đã đồng ý ở lần trước thì ô tích sẵn', (tester) async {
    await _pump(tester, consented: {'u1'});
    expect(_enabled(tester, 'Chọn Ảnh Từ Thư Viện'), isTrue);
    expect(find.textContaining('Hãy tích vào ô cam kết'), findsNothing);
  });

  testWidgets('đồng ý của tài khoản khác không áp dụng cho tài khoản này', (
    tester,
  ) async {
    await _pump(tester, consented: {'nguoi-khac'});
    expect(_enabled(tester, 'Mở Camera Quét Bàn Tay'), isFalse);
  });

  testWidgets('mở camera: sang màn camera trong app, không gọi bộ chọn ảnh', (
    tester,
  ) async {
    await _pump(tester, consented: {'u1'});
    await _tapPick(tester, 'Mở Camera Quét Bàn Tay');
    expect(find.text('màn camera'), findsOneWidget);
    expect(_picker.calls, isEmpty);
  });

  testWidgets('chọn từ thư viện dùng nguồn thư viện', (tester) async {
    await _pump(tester, consented: {'u1'});
    _picker.result = _photo();
    await _tapPick(tester, 'Chọn Ảnh Từ Thư Viện');
    expect(_picker.calls, [PalmPhotoSource.gallery]);
    expect(find.text('màn xem lại'), findsOneWidget);
  });

  testWidgets('đóng bộ chọn ảnh không chọn gì: ở lại màn này', (tester) async {
    await _pump(tester, consented: {'u1'});
    _picker.result = null;
    await _tapPick(tester, 'Chọn Ảnh Từ Thư Viện');
    expect(find.text('màn xem lại'), findsNothing);
    expect(_container.read(palmDraftProvider).photoPath, isNull);
    expect(_container.read(palmDraftProvider).picking, isFalse);
  });

  testWidgets('thiếu quyền ảnh: báo rõ cách khắc phục', (tester) async {
    await _pump(tester, consented: {'u1'});
    _picker.error = PalmException.of(PalmErrorKind.permissionDenied);
    await _tapPick(tester, 'Chọn Ảnh Từ Thư Viện', settle: false);
    expect(find.textContaining('chưa được cấp quyền'), findsOneWidget);
    expect(find.text('màn xem lại'), findsNothing);
  });

  testWidgets('ảnh định dạng lạ bị chặn ngay, không sang màn xem lại', (
    tester,
  ) async {
    await _pump(tester, consented: {'u1'});
    _picker.result = _photo(name: 'tay.gif');
    await _tapPick(tester, 'Chọn Ảnh Từ Thư Viện', settle: false);
    expect(
      find.textContaining('Định dạng ảnh không được hỗ trợ'),
      findsOneWidget,
    );
    expect(find.text('màn xem lại'), findsNothing);
    expect(_container.read(palmDraftProvider).photoPath, isNull);
  });

  testWidgets('hồ sơ chưa có giới tính: khóa quét và dẫn tới bổ sung hồ sơ', (
    tester,
  ) async {
    await _pump(
      tester,
      user: const AuthUser(
        id: 'u1',
        email: 'a@example.com',
        fullName: 'Chưa Khai',
        coinBalance: 0,
        isPremium: false,
        role: 'member',
        authProvider: 'credentials',
      ),
      consented: {'u1'},
    );
    expect(_enabled(tester, 'Mở Camera Quét Bàn Tay'), isFalse);
    await tester.tap(find.textContaining('Bổ sung ngay'));
    await tester.pumpAndSettle();
    expect(find.text('hồ sơ bản mệnh'), findsOneWidget);
  });

  testWidgets('"Đổi" chọn lá số khác rồi quay về hồ sơ của tôi', (
    tester,
  ) async {
    await _pump(tester, consented: {'u1'});
    await tester.tap(find.text('Đổi'));
    await tester.pumpAndSettle();
    expect(find.text('Chọn người xem chỉ tay'), findsOneWidget);

    await tester.tap(find.text('Mẹ'));
    await tester.pumpAndSettle();
    expect(find.text('Mẹ · Nữ'), findsOneWidget);
    expect(find.textContaining('Sơn Hạ Hỏa'), findsOneWidget);

    await tester.tap(find.text('Đổi'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Tôi · Nguyễn Hoàng Tùng'));
    await tester.pumpAndSettle();
    expect(find.text('Nguyễn Hoàng Tùng · Nam'), findsOneWidget);
  });

  testWidgets('đổi người xem rồi chọn ảnh: không đụng tới cam kết', (
    tester,
  ) async {
    await _pump(tester, consented: {'u1'});
    await tester.tap(find.text('Đổi'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mẹ'));
    await tester.pumpAndSettle();
    expect(_enabled(tester, 'Mở Camera Quét Bàn Tay'), isTrue);
  });

  testWidgets('"Kết quả cũ" mở lịch sử các lần quét', (tester) async {
    await _pump(tester);
    await tester.tap(find.text('Kết quả cũ'));
    await tester.pumpAndSettle();
    expect(find.text('màn kết quả cũ'), findsOneWidget);
  });

  for (final width in [288.0, 360.0]) {
    testWidgets('không tràn ở ${width.toInt()}dp', (tester) async {
      await _pump(tester, size: Size(width, 700), consented: {'u1'});
      expect(tester.takeException(), isNull);
      expect(find.text('Mở Camera Quét Bàn Tay'), findsOneWidget);
    });
  }
}
