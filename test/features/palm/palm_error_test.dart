import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tuvicuatoi/features/palm/domain/palm_error.dart';

DioException _http(
  int status, [
  Object? body,
  Map<String, List<String>>? headers,
]) => DioException(
  requestOptions: RequestOptions(path: '/x'),
  type: DioExceptionType.badResponse,
  response: Response(
    requestOptions: RequestOptions(path: '/x'),
    statusCode: status,
    data: body,
    headers: Headers.fromMap(headers ?? {}),
  ),
);

PalmException _of(DioException e) => PalmException.fromDio(e);

void main() {
  test('mã lỗi của tài liệu được ưu tiên', () {
    expect(
      _of(_http(400, {'error_code': 'ERR_PALM_003', 'detail': 'x'})).kind,
      PalmErrorKind.blurry,
    );
    expect(
      _of(_http(400, {'error_code': 'ERR_PALM_004'})).kind,
      PalmErrorKind.noHand,
    );
    expect(
      _of(_http(409, {'error_code': 'ERR_BILL_005'})).kind,
      PalmErrorKind.alreadyUnlocked,
    );
  });

  test('máy chủ thật chỉ gửi detail: đoán nguyên nhân từ nội dung', () {
    expect(
      _of(_http(400, {'detail': 'Ảnh bị mờ hoặc rung tay.'})).kind,
      PalmErrorKind.blurry,
    );
    expect(
      _of(
        _http(400, {'detail': 'Không nhận diện được bàn tay trong ảnh.'}),
      ).kind,
      PalmErrorKind.noHand,
    );
    expect(
      _of(_http(400, {'detail': 'Dung lượng ảnh vượt quá 15MB.'})).kind,
      PalmErrorKind.fileTooLarge,
    );
    expect(
      _of(_http(400, {'detail': 'Bàn tay không khớp với tay đã chọn.'})).kind,
      PalmErrorKind.handMismatch,
    );
  });

  test('403 nhắc giọng đọc là audioLocked, 403 khác là forbidden', () {
    expect(
      _of(
        _http(403, {'detail': 'Vui lòng chia sẻ để mở khóa giọng đọc.'}),
      ).kind,
      PalmErrorKind.audioLocked,
    );
    expect(
      _of(_http(403, {'detail': 'Không có quyền'})).kind,
      PalmErrorKind.forbidden,
    );
  });

  test('mã HTTP không kèm mã lỗi', () {
    expect(_of(_http(401)).kind, PalmErrorKind.sessionExpired);
    expect(_of(_http(403)).kind, PalmErrorKind.forbidden);
    expect(
      _of(_http(404, {'detail': 'Không tìm thấy phiên làm việc'})).kind,
      PalmErrorKind.notFound,
    );
    expect(_of(_http(409)).kind, PalmErrorKind.alreadyUnlocked);
    expect(_of(_http(502)).kind, PalmErrorKind.server);
  });

  test('422 (sai dữ liệu gửi lên) không làm lộ chi tiết kỹ thuật', () {
    final e = _of(
      _http(422, {
        'detail': [
          {
            'loc': ['body', 'gender'],
            'msg': 'value is not valid',
          },
        ],
      }),
    );
    expect(e.kind, PalmErrorKind.unknown);
    expect(e.message, isNot(contains('loc')));
  });

  test('429 lấy thời gian chờ từ Retry-After, mặc định 60 giây', () {
    expect(
      _of(
        _http(429, null, {
          'retry-after': ['30'],
        }),
      ).retryAfter,
      const Duration(seconds: 30),
    );
    expect(
      _of(_http(429, {'error_code': 'ERR_RATE_LIMIT'})).retryAfter,
      const Duration(seconds: 60),
    );
  });

  test('lỗi mạng', () {
    DioException net(DioExceptionType t) => DioException(
      requestOptions: RequestOptions(path: '/x'),
      type: t,
    );
    expect(
      _of(net(DioExceptionType.connectionError)).kind,
      PalmErrorKind.offline,
    );
    expect(
      _of(net(DioExceptionType.receiveTimeout)).kind,
      PalmErrorKind.timeout,
    );
    expect(_of(net(DioExceptionType.cancel)).kind, PalmErrorKind.cancelled);
  });

  test('phân loại lỗi để màn hình chọn hướng xử lý', () {
    expect(PalmException.of(PalmErrorKind.blurry).needsNewPhoto, isTrue);
    expect(PalmException.of(PalmErrorKind.blurry).canRetry, isFalse);
    expect(PalmException.of(PalmErrorKind.timeout).canRetry, isTrue);
    expect(PalmException.of(PalmErrorKind.sessionExpired).canRetry, isFalse);
  });
}
