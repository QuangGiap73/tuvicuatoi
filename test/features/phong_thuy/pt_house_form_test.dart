import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tuvicuatoi/core/birth/birth_profile.dart';
import 'package:tuvicuatoi/core/theme/heritage_tokens.dart';
import 'package:tuvicuatoi/core/theme/mystic_theme.dart';
import 'package:tuvicuatoi/features/auth/domain/auth_user.dart';
import 'package:tuvicuatoi/features/auth/presentation/controllers/auth_controller.dart';
import 'package:tuvicuatoi/features/phong_thuy/data/phong_thuy_repository.dart';
import 'package:tuvicuatoi/features/phong_thuy/domain/pt_error.dart';
import 'package:tuvicuatoi/features/phong_thuy/domain/pt_request.dart';
import 'package:tuvicuatoi/features/phong_thuy/presentation/providers/pt_analysis_provider.dart';
import 'package:tuvicuatoi/features/phong_thuy/presentation/providers/pt_hub_provider.dart';
import 'package:tuvicuatoi/features/phong_thuy/presentation/widgets/pt_part_lakinh.dart';
import 'package:tuvicuatoi/features/phong_thuy/state/pt_hub_state.dart';
import 'package:tuvicuatoi/features/phong_thuy/state/pt_profile_state.dart';

import 'pt_fake_repository.dart';

// Dữ liệu mẫu cố định (sinh 1995-01-15), không phải của người dùng thật.

class _Auth extends AuthController {
  _Auth(this.user);
  final AuthUser? user;

  @override
  Future<AuthSession?> build() async =>
      user == null ? null : AuthSession(token: 't', user: user!);
}

const _owner = AuthUser(
  id: 'u1',
  email: 'a@example.com',
  fullName: 'Mẫu',
  coinBalance: 0,
  isPremium: false,
  role: 'member',
  authProvider: 'credentials',
  birthDate: '1995-01-15',
  gender: 'Nam',
);

late FakePtRepository _repo;
late ProviderContainer _c;
int _next = 0;

Future<void> _pump(
  WidgetTester tester, {
  AuthUser? user,
  Size size = const Size(390, 2600),
  double scale = 1,
  ThemeData? theme,
}) async {
  tester.view.physicalSize = size * 2;
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  _repo = FakePtRepository();
  _next = 0;
  _c = ProviderContainer(
    overrides: [
      authControllerProvider.overrideWith(() => _Auth(user)),
      phongThuyRepositoryProvider.overrideWithValue(_repo),
      ptAnalyzeDebounceProvider.overrideWithValue(Duration.zero),
    ],
  );
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox());
    _c.dispose();
  });
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: _c,
      child: MediaQuery(
        data: MediaQueryData(size: size, textScaler: TextScaler.linear(scale)),
        child: MaterialApp(
          theme: theme,
          home: Scaffold(
            body: Consumer(
              builder: (context, ref, _) {
                // Giữ trạng thái sống như trang cha thật.
                ref.watch(ptAnalysisProvider);
                return SingleChildScrollView(
                  padding: const EdgeInsets.all(14),
                  child: PtPartLakinh(onNext: () => _next++),
                );
              },
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump();
}

PtHouseProfile get _profile => _c.read(ptProfileProvider);

void main() {
  Finder save() => find.text('Lưu và xem bản đồ');

  /// Ô năm trong bảng: 0 = năm xây, 1 = năm muốn xem.
  Finder yearInput(int index) => find
      .descendant(
        of: find.byType(BottomSheet),
        matching: find.byType(TextField),
      )
      .at(index);

  Future<void> openSheet(WidgetTester tester) async {
    await tester.ensureVisible(
      find.text('Nhập').evaluate().isNotEmpty
          ? find.text('Nhập')
          : find.text('Sửa'),
    );
    await tester.tap(
      find.byWidgetPredicate(
        (w) =>
            w is Semantics &&
            (w.properties.label ?? '').startsWith('Thông tin nhà:'),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets(
    'khách: thẻ mời nhập ngày sinh, hiện năm xây / năm xem mặc định',
    (tester) async {
      await _pump(tester);
      final year = DateTime.now().year;
      expect(find.text('Nhập ngày sinh để xem hướng hợp tuổi'), findsOneWidget);
      expect(find.text('Xây ${year - 5}, xem cho năm $year'), findsOneWidget);
      expect(find.text('Nhập'), findsOneWidget);
      expect(find.text('Thông tin nhà'), findsNothing, reason: 'bảng chưa mở');
      expect(find.text('CHẾ ĐỘ TINH BÀN'), findsNothing);
    },
  );

  testWidgets('đã đăng nhập: thẻ tóm tắt điền sẵn từ hồ sơ, nút Sửa', (
    tester,
  ) async {
    await _pump(tester, user: _owner);
    await tester.pump();
    expect(find.text('15/01/1995, Nam'), findsOneWidget);
    expect(find.text('Sửa'), findsOneWidget);
    expect(_repo.requests.last.birthDateText, '1995-01-15');
  });

  testWidgets('bấm thẻ mở bảng "Thông tin nhà" đủ các ô', (tester) async {
    await _pump(tester, user: _owner);
    await tester.pump();
    await openSheet(tester);
    expect(find.text('Thông tin nhà'), findsOneWidget);
    expect(find.text('Ngày sinh của bạn'), findsOneWidget);
    expect(find.text('15/01/1995'), findsOneWidget);
    expect(find.text('Giới tính'), findsOneWidget);
    expect(find.text('Năm xây, dọn vào ở'), findsOneWidget);
    expect(find.text('Năm muốn xem'), findsOneWidget);
    expect(save(), findsOneWidget);
  });

  testWidgets(
    'sửa năm trong bảng rồi Lưu: ghi hồ sơ, gọi phân tích một lần, sang phần kế',
    (tester) async {
      await _pump(tester, user: _owner);
      await tester.pump();
      final before = _profile.buildYear;
      final calls = _repo.calls;
      await openSheet(tester);
      await tester.enterText(yearInput(0), '${before - 1}');
      await tester.pump();
      expect(_profile.buildYear, before, reason: 'chưa lưu thì chưa đổi hồ sơ');
      await tester.tap(save());
      await tester.pumpAndSettle();
      expect(_profile.buildYear, before - 1);
      expect(_repo.calls, calls + 1);
      expect(_repo.requests.last.buildYear, before - 1);
      expect(_next, 1);
      expect(find.text('Thông tin nhà'), findsNothing, reason: 'bảng đã đóng');
    },
  );

  testWidgets('bấm ✕ bỏ nháp, hồ sơ không đổi, không sang phần kế', (
    tester,
  ) async {
    await _pump(tester, user: _owner);
    await tester.pump();
    final before = _profile;
    await openSheet(tester);
    await tester.enterText(yearInput(0), '2001');
    await tester.pump();
    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pumpAndSettle();
    expect(_profile, before);
    expect(_next, 0);
    expect(find.text('Thông tin nhà'), findsNothing);
  });

  testWidgets('ô năm trơn (không mũi tên), chạm vào là chọn cả số để gõ đè', (
    tester,
  ) async {
    await _pump(tester, user: _owner);
    await tester.pump();
    await openSheet(tester);
    expect(find.byIcon(Icons.keyboard_arrow_up_rounded), findsNothing);
    expect(find.byIcon(Icons.keyboard_arrow_down_rounded), findsNothing);
    await tester.tap(yearInput(0));
    await tester.pump();
    final field = tester.widget<TextField>(yearInput(0));
    final text = field.controller!.text;
    expect(
      field.controller!.selection,
      TextSelection(baseOffset: 0, extentOffset: text.length),
    );
  });

  testWidgets('màn 360 px: hai ô năm nằm cạnh nhau, thẳng hàng', (
    tester,
  ) async {
    await _pump(tester, user: _owner, size: const Size(360, 1600));
    await tester.pump();
    await openSheet(tester);
    final a = tester.getRect(yearInput(0));
    final b = tester.getRect(yearInput(1));
    expect(a.top, b.top);
    expect(a.right, lessThan(b.left));
  });

  testWidgets('theme tối của app không tô nền lên ô năm và ô độ', (
    tester,
  ) async {
    await _pump(tester, user: _owner, theme: MysticTheme.dark);
    await tester.pump();
    InputDecoration applied(Finder field) => tester
        .widget<InputDecorator>(
          find.descendant(of: field, matching: find.byType(InputDecorator)),
        )
        .decoration;
    // Ô độ trên trang: nền trắng ngà của chính nó, không phải màu theme.
    final degree = applied(find.byType(TextField).first);
    expect(degree.fillColor, HeritageColors.silkIvory);
    await openSheet(tester);
    for (final i in [0, 1]) {
      expect(applied(yearInput(i)).filled, isFalse, reason: 'ô năm $i');
    }
  });

  testWidgets('gõ năm ngoài khoảng: báo lỗi và Lưu giữ năm cũ', (tester) async {
    await _pump(tester, user: _owner);
    await tester.pump();
    final before = _profile.buildYear;
    await openSheet(tester);
    await tester.enterText(
      find
          .descendant(
            of: find.byType(BottomSheet),
            matching: find.byType(TextField),
          )
          .first,
      '1800',
    );
    await tester.pump();
    expect(find.text('Nhập năm từ 1864 đến 2083'), findsOneWidget);
    await tester.tap(save());
    await tester.pumpAndSettle();
    expect(_profile.buildYear, before);
  });

  testWidgets('chỉ chọn giới tính: nhắc nhập nốt và chưa cho Lưu', (
    tester,
  ) async {
    await _pump(tester);
    await openSheet(tester);
    expect(find.textContaining('Nhập đủ ngày/tháng/năm sinh'), findsNothing);
    await tester.tap(find.text('Nữ'));
    await tester.pump();
    expect(find.textContaining('Nhập đủ ngày/tháng/năm sinh'), findsOneWidget);
    await tester.tap(save());
    await tester.pumpAndSettle();
    expect(_next, 0, reason: 'nút Lưu đang tắt');
    expect(_profile.gender, isNull);
    expect(find.text('Thông tin nhà'), findsOneWidget);
  });

  testWidgets('khách lưu không khai gia chủ: vẫn lưu năm', (tester) async {
    await _pump(tester);
    await openSheet(tester);
    await tester.enterText(yearInput(1), '${DateTime.now().year + 1}');
    await tester.pump();
    await tester.tap(save());
    await tester.pumpAndSettle();
    expect(_profile.annualYear, DateTime.now().year + 1);
    expect(_profile.hasOwner, isFalse);
    expect(_next, 1);
  });

  testWidgets('"Lấy từ hồ sơ" điền ngày sinh + giới tính của tài khoản', (
    tester,
  ) async {
    await _pump(tester, user: _owner);
    await tester.pump();
    _c.read(ptProfileProvider.notifier).clearOwner();
    await tester.pump();
    expect(find.text('Nhập'), findsOneWidget);
    await openSheet(tester);
    expect(find.text('Chọn ngày sinh'), findsOneWidget);
    await tester.tap(find.text('Lấy từ hồ sơ'));
    await tester.pump();
    expect(find.text('15/01/1995'), findsOneWidget);
    await tester.tap(save());
    await tester.pumpAndSettle();
    expect(_profile.birth, const BirthDate(day: 15, month: 1, year: 1995));
    expect(_profile.gender, PtGender.nam);
  });

  testWidgets('khách không có "Lấy từ hồ sơ"', (tester) async {
    await _pump(tester);
    await openSheet(tester);
    expect(find.text('Lấy từ hồ sơ'), findsNothing);
  });

  testWidgets('bấm ô ngày sinh trong bảng mở bánh xe chọn ngày', (
    tester,
  ) async {
    await _pump(tester);
    await openSheet(tester);
    await tester.tap(find.text('Chọn ngày sinh'));
    await tester.pumpAndSettle();
    expect(find.text('Ngày sinh (Dương lịch)'), findsOneWidget);
  });

  testWidgets('Chuyên sâu: chế độ tinh bàn nằm dưới thẻ và đổi được', (
    tester,
  ) async {
    await _pump(tester);
    _c.read(ptViewSettingsProvider.notifier).setMode(PtViewMode.researcher);
    await tester.pump();
    expect(find.text('CHẾ ĐỘ TINH BÀN'), findsOneWidget);
    await tester.tap(find.text('Thế Quái'));
    await tester.pump();
    await tester.pump();
    expect(_profile.chart, PtChartChoice.theQuai);
    expect(_repo.requests.last.forceTheQuai, true);
    await tester.tap(find.text('Tự động'));
    await tester.pump();
    await tester.pump();
    expect(_repo.requests.last.forceTheQuai, isNull);
  });

  testWidgets('kết quả: dòng tóm tắt theo chế độ', (tester) async {
    await _pump(tester);
    expect(find.text('Vận 8 · Hạ Quái'), findsOneWidget);
    _c.read(ptViewSettingsProvider.notifier).setMode(PtViewMode.researcher);
    await tester.pump();
    expect(find.text('Vận 8 · Hạ Quái · Khảm trạch'), findsOneWidget);
  });

  testWidgets('đang tính: hiện "Đang lập tinh bàn…"', (tester) async {
    await _pump(tester);
    await tester.pump();
    // Chặn lần gọi kế tiếp rồi đổi số đo.
    // (Completer dùng chung nên mọi lần gọi mới đều chờ.)
    _repo.gate = newGate();
    _c.read(ptMeasureProvider.notifier).setFacing(10);
    await tester.pump();
    await tester.pump();
    expect(find.text('Đang lập tinh bàn…'), findsOneWidget);
    _repo.gate!.complete();
    await tester.pump();
    await tester.pump();
    expect(find.text('Đang lập tinh bàn…'), findsNothing);
  });

  testWidgets('lỗi mạng: báo lỗi, la bàn vẫn dùng được, Thử lại hoạt động', (
    tester,
  ) async {
    await _pump(tester);
    _repo.failures = 1;
    _repo.failKind = PtErrorKind.offline;
    _c.read(ptMeasureProvider.notifier).setFacing(10);
    await tester.pump();
    await tester.pump();
    expect(find.textContaining('Không có kết nối mạng'), findsOneWidget);
    expect(find.textContaining('La bàn vẫn dùng được'), findsOneWidget);
    expect(find.text('Thử lại'), findsOneWidget);
    // La bàn vẫn kéo được.
    _c.read(ptMeasureProvider.notifier).setFacing(20);
    await tester.pump();
    await tester.pump();
    await tester.pump();
    expect(find.text('Thử lại'), findsNothing);
    expect(find.text('Vận 8 · Hạ Quái'), findsOneWidget);
  });

  testWidgets('bấm Thử lại gọi lại phân tích', (tester) async {
    await _pump(tester);
    _repo.failures = 1;
    _c.read(ptMeasureProvider.notifier).setFacing(10);
    await tester.pump();
    await tester.pump();
    final calls = _repo.calls;
    await tester.tap(find.text('Thử lại'));
    await tester.pump();
    await tester.pump();
    expect(_repo.calls, calls + 1);
    expect(find.text('Thử lại'), findsNothing);
  });

  for (final width in [288.0, 360.0, 412.0]) {
    for (final scale in [1.0, 1.6]) {
      testWidgets(
        'bảng Thông tin nhà không tràn ở ${width.toInt()}px, chữ $scale×',
        (tester) async {
          await _pump(tester, size: Size(width, 900), scale: scale);
          await openSheet(tester);
          expect(find.text('Thông tin nhà'), findsOneWidget);
          await tester.tap(find.text('Nữ'));
          await tester.pump();
          expect(tester.takeException(), isNull);
        },
      );
    }
  }

  for (final width in [288.0, 360.0, 412.0]) {
    for (final scale in [1.0, 1.6]) {
      testWidgets('form không tràn ở ${width.toInt()}px, chữ $scale×', (
        tester,
      ) async {
        await _pump(
          tester,
          size: Size(width, 3200),
          scale: scale,
          user: _owner,
        );
        _c.read(ptViewSettingsProvider.notifier).setMode(PtViewMode.researcher);
        await tester.pump();
        _repo.failures = 1;
        _c.read(ptMeasureProvider.notifier).setFacing(33);
        await tester.pump();
        await tester.pump();
        expect(tester.takeException(), isNull);
      });
    }
  }
}
