import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http_mock_adapter/http_mock_adapter.dart';
import 'package:tuvicuatoi/core/network/v1_session.dart';
import 'package:tuvicuatoi/features/palm/data/palm_repository.dart';
import 'package:tuvicuatoi/features/palm/domain/palm_enums.dart';
import 'package:tuvicuatoi/features/palm/domain/palm_error.dart';

Object _fixture(String name) =>
    jsonDecode(File('test/fixtures/palm/$name.json').readAsStringSync())!;

const _profile = PalmProfile(
  gender: PalmGender.male,
  hand: PalmHand.left,
  birthYear: 1997,
  birthMonth: 1,
  birthDay: 1,
);

(DioAdapter, PalmRepository) _make() {
  final dio = Dio(BaseOptions(baseUrl: 'https://tuvicuatoi.com/api'));
  final adapter = DioAdapter(dio: dio);
  adapter.onPost('/auth/refresh/', (s) => s.reply(200, {'access_token': 'j'}));
  return (adapter, PalmRepository(dio, V1Session(dio)));
}

/// Windows giữ file đang mở nếu yêu cầu thất bại giữa chừng: dọn thì bỏ qua.
void _cleanUp(Directory dir) {
  try {
    dir.deleteSync(recursive: true);
  } on FileSystemException {
    // Thư mục tạm của hệ điều hành sẽ tự dọn.
  }
}

void main() {
  group('hồ sơ gửi lên', () {
    test('có đủ ngày sinh thì gửi cả năm, tháng, ngày', () {
      final json = _profile.toJson('s1');
      expect(json['gender'], 'MALE');
      expect(json['hand_scanned'], 'LEFT');
      expect(
        [json['birth_year'], json['birth_month'], json['birth_day']],
        [1997, 1, 1],
      );
      expect(json['engine_version'], 'v2');
      expect(json['locale'], 'vi');
    });

    test('không có năm sinh thì không gửi tháng, ngày dù có nhập', () {
      const p = PalmProfile(
        gender: PalmGender.female,
        hand: PalmHand.right,
        birthMonth: 5,
        birthDay: 9,
      );
      final json = p.toJson('s1');
      expect(json.containsKey('birth_year'), isFalse);
      expect(json.containsKey('birth_month'), isFalse);
      expect(json.containsKey('birth_day'), isFalse);
    });

    test('có năm, tháng nhưng thiếu ngày thì không gửi ngày', () {
      const p = PalmProfile(
        gender: PalmGender.male,
        hand: PalmHand.left,
        birthYear: 1990,
        birthMonth: 5,
      );
      expect(p.toJson('s1').containsKey('birth_day'), isFalse);
    });
  });

  test('upload gửi multipart và đọc kết quả', () async {
    final (adapter, repository) = _make();
    adapter.onPost(
      '/v1/palm/upload',
      (s) => s.reply(200, {
        'success': true,
        'scan_id': 'scan-1',
        'is_valid_palm': true,
        'sharpness_score': 142.8,
        'detected_hand': 'RIGHT_HAND',
        'roi_image_url': '/api/v1/palm/media/scans/scan-1/roi.jpg?sig=a',
        'guest_scan_token': 'khong-duoc-dung',
      }),
      data: Matchers.any,
      headers: {'Authorization': 'Bearer j'},
    );
    final dir = Directory.systemTemp.createTempSync('palm_test_');
    addTearDown(() => _cleanUp(dir));
    final file = File('${dir.path}/tay.jpg')..writeAsBytesSync([1, 2, 3]);

    final upload = await repository.upload(file.path);
    expect(upload.scanId, 'scan-1');
    expect(upload.isValidPalm, isTrue);
    expect(upload.sharpness, 142.8);
    expect(upload.detectedHand, PalmHand.right);
    expect(upload.roiImageUrl, startsWith('https://tuvicuatoi.com/api/v1/'));
  });

  test('analyze trả 4 đường và Tam Tài', () async {
    final (adapter, repository) = _make();
    adapter.onPost(
      '/v1/palm/analyze',
      (s) => s.reply(200, _fixture('analyze_sample')),
      data: Matchers.any,
    );
    final analysis = await repository.analyze('s1', _profile);
    expect(analysis.lines, hasLength(4));
    expect(analysis.tamTai.pillars, hasLength(4));
  });

  test('interpret trả 4 chủ đề, 16 hồi', () async {
    final (adapter, repository) = _make();
    adapter.onPost(
      '/v1/palm/interpret',
      (s) => s.reply(200, _fixture('interpret_locked_sample')),
      data: Matchers.any,
    );
    final reading = await repository.interpret('s1', _profile);
    expect(reading.themes, hasLength(4));
    expect(reading.totalChapters, 16);
  });

  test('lịch sử gửi limit và offset', () async {
    final (adapter, repository) = _make();
    adapter.onGet(
      '/v1/palm/history',
      (s) => s.reply(200, {
        'total': 3,
        'items': [
          {'scan_id': 'a'},
          {'scan_id': 'b'},
        ],
      }),
      queryParameters: {'limit': 2, 'offset': 0},
    );
    final page = await repository.history(limit: 2);
    expect(page.items, hasLength(2));
    expect(page.hasMore, isTrue);
  });

  test('mở lại lần quét cũ lấy luôn phân tích và luận giải đã lưu', () async {
    final (adapter, repository) = _make();
    adapter.onGet(
      '/v1/palm/scans/s1',
      (s) => s.reply(200, {
        'scan_id': 's1',
        'has_interpretation': true,
        'analysis_data': _fixture('analyze_sample'),
        'interpret_data': _fixture('interpret_locked_sample'),
      }),
    );
    final detail = await repository.scan('s1');
    expect(detail.analysis, isNotNull);
    expect(detail.reading, isNotNull);
  });

  test('đổi tên gửi title_label đã cắt khoảng trắng', () async {
    final (adapter, repository) = _make();
    adapter.onPatch(
      '/v1/palm/scans/s1',
      (s) => s.reply(200, {'scan_id': 's1', 'title_label': 'Tay trái'}),
      data: {'title_label': 'Tay trái'},
    );
    final summary = await repository.rename('s1', '  Tay trái  ');
    expect(summary.title, 'Tay trái');
  });

  test('xóa một lần quét và xóa tất cả', () async {
    final (adapter, repository) = _make();
    adapter.onDelete(
      '/v1/palm/scans/s1',
      (s) => s.reply(200, {'success': true, 'scan_id': 's1', 'message': 'ok'}),
    );
    adapter.onDelete(
      '/v1/palm/scans',
      (s) => s.reply(200, {'success': true, 'deleted_scans_count': 4}),
    );
    await repository.delete('s1');
    expect(await repository.deleteAll(), 4);
  });

  group('lỗi', () {
    test('ảnh mờ → PalmException blurry', () async {
      final (adapter, repository) = _make();
      adapter.onPost(
        '/v1/palm/upload',
        (s) => s.reply(400, {
          'success': false,
          'error_code': 'ERR_PALM_003',
          'detail': 'Ảnh chụp bị mờ hoặc rung tay.',
        }),
        data: Matchers.any,
      );
      final dir = Directory.systemTemp.createTempSync('palm_test_');
      addTearDown(() => _cleanUp(dir));
      final file = File('${dir.path}/tay.jpg')..writeAsBytesSync([1]);
      await expectLater(
        repository.upload(file.path),
        throwsA(
          isA<PalmException>().having(
            (e) => e.kind,
            'kind',
            PalmErrorKind.blurry,
          ),
        ),
      );
    });

    test('phiên quét không tồn tại (404 chỉ có detail) → notFound', () async {
      final (adapter, repository) = _make();
      adapter.onPost(
        '/v1/palm/interpret',
        (s) => s.reply(404, {
          'detail': 'Không tìm thấy phiên làm việc (scan_id: x).',
        }),
        data: Matchers.any,
      );
      await expectLater(
        repository.interpret('x', _profile),
        throwsA(
          isA<PalmException>().having(
            (e) => e.kind,
            'kind',
            PalmErrorKind.notFound,
          ),
        ),
      );
    });

    test('không đổi được JWT → sessionExpired', () async {
      final dio = Dio(BaseOptions(baseUrl: 'https://tuvicuatoi.com/api'));
      final adapter = DioAdapter(dio: dio);
      adapter.onPost('/auth/refresh/', (s) => s.reply(200, {'success': true}));
      final repository = PalmRepository(dio, V1Session(dio));
      await expectLater(
        repository.history(),
        throwsA(
          isA<PalmException>().having(
            (e) => e.kind,
            'kind',
            PalmErrorKind.sessionExpired,
          ),
        ),
      );
    });

    test('hủy yêu cầu → cancelled, không phải lỗi lạ', () async {
      final (adapter, repository) = _make();
      adapter.onGet('/v1/palm/history', (s) => s.reply(200, {'items': []}));
      final token = CancelToken()..cancel();
      await expectLater(
        repository.history(cancelToken: token),
        throwsA(
          isA<PalmException>().having(
            (e) => e.kind,
            'kind',
            PalmErrorKind.cancelled,
          ),
        ),
      );
    });
  });
}
