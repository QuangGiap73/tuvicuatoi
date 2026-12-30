import 'pt_analysis.dart';
import 'pt_compass.dart';
import 'pt_format.dart';
import 'pt_loan_dau.dart';

/// Gợi ý phối hợp dưới bản đồ 9 góc. Bản web tự tính (khác `conflictAdvice`
/// của máy chủ) theo chế độ xem; đây là bản chép đúng luật và chữ của web.
///
/// - Nhà "được vận" khi cách cục có Vượng sơn vượng hướng hoặc Song tinh đáo
///   hướng / đáo tọa.
/// - Lỗi bố cục nặng (mức CAO) nhắc xử lý trước.
/// - Vận nhà tốt mà hướng cửa không hợp tuổi (hoặc ngược lại) thì nhắc cách
///   dung hòa. Số đo sát Không Vong / cận Kiêm thì nhắc đo lại.
List<String> ptMapAdvice(PtAnalysis a, {required bool researcher}) {
  final hk = a.huyenKhong;
  final out = <String>[];
  final houseGood = hk.patternCodes.any(
    (c) => const {
      'VUONG_SON_VUONG_HUONG',
      'SONG_TINH_DAO_HUONG',
      'SONG_TINH_DAO_TOA',
    }.contains(c),
  );
  final severe = a.loanDauIssues.any(
    (i) => i.severity == PtLoanDauSeverity.cao,
  );
  final door = a.batTrachHouseMatch;
  final compass = hk.compass;
  final deg = ptFormatDeg(compass.normalizedDeg);

  if (!researcher) {
    if (severe) {
      out.add(
        'Nên ưu tiên xử lý trước các lỗi bố cục (gió lùa, thiếu sáng, đầu giường hở...) để không gian dễ chịu ngay, rồi mới tính đến xoay hướng đồ đạc.',
      );
    }
    if (door != null) {
      if (houseGood && !door.isAuspicious) {
        final good = [
          for (final d in a.cungPhi?.goodDirections ?? const <PtDuNien>[])
            d.direction,
        ];
        final dirs = good.isEmpty
            ? '4 hướng hợp tuổi của bạn'
            : good.join(', ');
        out.add(
          'Cửa chính hướng ${door.direction} đang đón luồng khí sáng rất tốt cho ngôi nhà, dù không thuộc 4 hướng hợp tuổi bạn. Không cần sửa cửa — chỉ cần ưu tiên quay đầu giường và bàn làm việc về $dirs.',
        );
      } else if (!houseGood && door.isAuspicious) {
        out.add(
          'Cửa chính hướng ${door.direction} rất hợp tuổi bạn. Để nhà thêm sáng thoáng, hãy đặt phòng khách hoặc khu sinh hoạt chính ở ô "Góc tốt nhất" trên bản đồ và giữ sảnh cửa gọn sáng.',
        );
      }
    }
    if (compass.khongVong != null) {
      out.add(
        'Số đo $deg° đang nằm sát ranh giới giữa hai hướng — bạn nên đo lại chậm rãi ngay tại sảnh cửa chính để chốt hướng chính xác hơn.',
      );
    }
    return out;
  }

  if (severe) {
    out.add(
      'Ưu tiên Tầng 1 (Không gian & Vi khí hậu): Khắc phục trước các lỗi gió lùa, thiếu sáng tự nhiên hoặc thiếu điểm tựa trước khi điều chỉnh hướng.',
    );
  }
  if (door != null) {
    if (houseGood && !door.isAuspicious) {
      out.add(
        'Chênh lệch giữa Vận nhà và Tuổi chủ nhà (hướng ${door.direction} đắc thời vận nhưng chưa thuận tuổi): Giữ nguyên cửa chính, ưu tiên xoay đầu giường, bàn làm việc và vị trí nấu về 4 hướng hợp tuổi của bạn.',
      );
    } else if (!houseGood && door.isAuspicious) {
      out.add(
        'Hướng cửa hợp tuổi gia chủ (${door.direction}), tuy nhiên vận khí tại cửa đang suy nhẹ: Bố trí không gian sinh hoạt chính ở cung có sao sáng (Vận ${hk.van}) và dùng vật liệu kim loại, ánh sáng dịu ở sảnh cửa.',
      );
    }
  }
  final khongVong = compass.khongVong;
  if (khongVong != null) {
    out.add(
      'Góc đo $deg° nằm sát ranh giới phân vùng ($khongVong): Nên đo lại bằng la bàn phẳng tại sảnh cửa chính để chốt hướng chính xác.',
    );
  } else if (compass.lineStatus == PtLineStatus.warningKiem) {
    final kiem = compass.kiemMountain?.name ?? 'cận biên';
    out.add(
      'Hướng nhà lệch nhẹ ${ptFormatDeg(compass.offsetFromCenterDeg.abs())}° về phía $kiem: Có thể bật chế độ chuyên sâu để so sánh Hạ Quái & Thế Quái.',
    );
  }
  return out;
}
