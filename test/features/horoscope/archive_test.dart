import 'package:flutter_test/flutter_test.dart';
import 'package:tuvicuatoi/features/horoscope/domain/archive.dart';
import 'package:tuvicuatoi/features/horoscope/domain/saved_chart.dart';

SavedChart _chart(String id, String name, {String? menh, String solar = ''}) =>
    SavedChart(
      id: id,
      name: name,
      gender: 'Nam',
      solarDate: solar,
      lunarDate: '',
      createdAt: '',
      menh: menh,
    );

void main() {
  final charts = [
    _chart(
      '1',
      'Lá số Nguyễn Hoàng Tùng',
      menh: 'Tuyền Trung Thủy',
      solar: '23/08/2004',
    ),
    _chart('2', 'Lá số Mẹ', menh: 'Sơn Đầu Hỏa', solar: '1970-01-02'),
  ];

  test('từ khoá rỗng giữ nguyên danh sách', () {
    expect(searchCharts(charts, '  '), charts);
  });

  test('tìm theo tên, bản mệnh và ngày sinh, không phân biệt hoa thường', () {
    expect(searchCharts(charts, 'tùng').map((c) => c.id), ['1']);
    expect(searchCharts(charts, 'HỎA').map((c) => c.id), ['2']);
    expect(searchCharts(charts, '2004').map((c) => c.id), ['1']);
    expect(searchCharts(charts, 'không có'), isEmpty);
  });

  test('Tử Vi, Tuệ Chỉ và Kinh Dịch có dữ liệu', () {
    expect(ArchiveFilter.all.hasData, isTrue);
    expect(ArchiveFilter.tuvi.hasData, isTrue);
    expect(ArchiveFilter.palm.hasData, isTrue);
    expect(ArchiveFilter.kinhDich.hasData, isTrue);
    expect(ArchiveFilter.phongThuy.hasData, isFalse);
    expect(ArchiveFilter.dream.hasData, isFalse);
    expect(Pillar.values.where((p) => p.isAvailable), [
      Pillar.tuvi,
      Pillar.palm,
      Pillar.kinhDich,
    ]);
    expect(
      ArchiveFilter.all.showsCharts && ArchiveFilter.all.showsPalm,
      isTrue,
    );
    expect(ArchiveFilter.palm.showsCharts, isFalse);
    expect(ArchiveFilter.tuvi.showsPalm, isFalse);
    expect(ArchiveFilter.all.showsKd, isTrue);
    expect(ArchiveFilter.kinhDich.showsKd, isTrue);
    expect(ArchiveFilter.kinhDich.showsCharts, isFalse);
    expect(ArchiveFilter.palm.showsKd, isFalse);
  });

  test('số trụ đã kết nối', () {
    expect(connectedPillars(savedCharts: 0), 0);
    expect(connectedPillars(savedCharts: 3), 1);
    expect(connectedPillars(savedCharts: 0, palmScans: 2), 1);
    expect(connectedPillars(savedCharts: 3, palmScans: 2), 2);
    expect(connectedPillars(savedCharts: 0, kdReadings: 4), 1);
    expect(connectedPillars(savedCharts: 1, palmScans: 1, kdReadings: 1), 3);
  });
}
