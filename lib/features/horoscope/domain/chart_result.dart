class ChartResult {
  const ChartResult({
    required this.id,
    required this.fullName,
    required this.gender,
    required this.solarDate,
    required this.solarTime,
    required this.hourBranch,
    required this.lunarDate,
    required this.lunarYearCanChi,
    this.lunarMonthCanChi = '',
    this.lunarDayCanChi = '',
    this.lunarHourCanChi = '',
    required this.namXem,
    required this.amDuongThuanLy,
    required this.menhCucBinhHoa,
    required this.thanCu,
    required this.menh,
    required this.cuc,
    required this.amDuong,
    required this.chuMenh,
    required this.chuThan,
    required this.palaces,
    required this.rawData,
  });

  final String id;
  final String fullName;
  final String gender;
  final String solarDate;
  final String solarTime;
  final String hourBranch;
  final String lunarDate;
  final String lunarYearCanChi;
  final String lunarMonthCanChi;
  final String lunarDayCanChi;
  final String lunarHourCanChi;
  final String namXem;
  final String amDuongThuanLy;
  final String menhCucBinhHoa;
  final String thanCu;
  final String menh;
  final String cuc;
  final String amDuong;
  final String chuMenh;
  final String chuThan;
  final List<ChartPalace> palaces;
  final Map<String, dynamic> rawData;

  factory ChartResult.fromJson(Map<String, dynamic> json) {
    final source = _chartSource(json);
    final rawPalaces = source['palaces'];
    final palaces = <ChartPalace>[];
    if (rawPalaces is Map) {
      for (final entry in rawPalaces.entries) {
        final value = entry.value;
        if (value is Map) {
          palaces.add(ChartPalace.fromJson(Map<String, dynamic>.from(value)));
        }
      }
    } else if (rawPalaces is List) {
      for (final value in rawPalaces.whereType<Map>()) {
        palaces.add(ChartPalace.fromJson(Map<String, dynamic>.from(value)));
      }
    }
    return ChartResult(
      id: _text(_first(source, const ['id', 'chartId', 'chart_id'])),
      fullName: _text(_first(source, const ['fullName', 'full_name', 'name'])),
      gender: _text(source['gender']),
      solarDate: _text(_first(source, const ['solarDate', 'solar_date'])),
      solarTime: _text(_first(source, const ['solarTime', 'solar_time'])),
      hourBranch: _text(
        _first(source, const ['hourBranch', 'hour_branch', 'hour_chi_name']),
      ),
      lunarDate: _text(_first(source, const ['lunarDate', 'lunar_date'])),
      lunarYearCanChi: _text(
        _first(source, const [
          'lunarYearCanChi',
          'lunar_year_can_chi',
          'year_can_chi',
        ]),
      ),
      lunarMonthCanChi: _text(
        _first(source, const ['lunarMonthCanChi', 'lunar_month_can_chi']),
      ),
      lunarDayCanChi: _text(
        _first(source, const ['lunarDayCanChi', 'lunar_day_can_chi']),
      ),
      lunarHourCanChi: _text(
        _first(source, const ['lunarHourCanChi', 'lunar_hour_can_chi']),
      ),
      namXem: _text(
        _first(source, const ['namXem', 'nam_xem', 'view_year_can_chi']),
      ),
      amDuongThuanLy: _text(
        _first(source, const ['amDuongThuanLy', 'am_duong_thuan_ly']),
      ),
      menhCucBinhHoa: _text(
        _first(source, const ['menhCucBinhHoa', 'menh_cuc_binh_hoa']),
      ),
      thanCu: _text(
        _first(source, const ['thanCu', 'than_cu', 'than_cung_name']),
      ),
      menh: _text(_first(source, const ['menh', 'ban_menh'])),
      cuc: _text(_first(source, const ['cuc', 'cuc_name'])),
      amDuong: _text(_first(source, const ['amDuong', 'am_duong'])),
      chuMenh: _text(_first(source, const ['chuMenh', 'chu_menh'])),
      chuThan: _text(_first(source, const ['chuThan', 'chu_than'])),
      palaces: List.unmodifiable(palaces),
      rawData: Map.unmodifiable(source),
    );
  }
}

class ChartPalace {
  const ChartPalace({
    required this.id,
    required this.branch,
    required this.canChi,
    required this.name,
    required this.element,
    required this.isThan,
    this.thangHan = '',
    required this.mainStars,
    required this.luckyStars,
    required this.badStars,
    required this.vongTrangSinh,
    required this.daiHanAge,
    required this.tieuHanAges,
  });

  final String id;
  final String branch;
  final String canChi;
  final String name;
  final String element;
  final bool isThan;
  final String thangHan;
  final List<ChartStar> mainStars;
  final List<String> luckyStars;
  final List<String> badStars;
  final String vongTrangSinh;
  final int? daiHanAge;
  final List<int> tieuHanAges;

  factory ChartPalace.fromJson(Map<String, dynamic> json) => ChartPalace(
    id: _text(_first(json, const ['id', 'palaceId', 'palace_id', 'branch'])),
    branch: _text(json['branch']),
    canChi: _text(_first(json, const ['canChi', 'can_chi'])),
    name: _text(json['name']),
    element: _text(json['element']),
    isThan:
        json['isThan'] == true ||
        json['is_than'] == true ||
        json['isBody'] == true ||
        json['is_body'] == true,
    thangHan: _text(
      _first(json, const ['thangHan', 'thang_han', 'smallLimit']),
    ),
    mainStars: _mapList(
      _first(json, const [
        'mainStars',
        'main_stars',
        'majorStars',
        'major_stars',
      ]),
      ChartStar.fromJson,
    ),
    luckyStars: _stringList(
      _first(json, const [
        'luckyStars',
        'lucky_stars',
        'minorStars',
        'minor_stars',
      ]),
    ),
    badStars: _stringList(_first(json, const ['badStars', 'bad_stars'])),
    vongTrangSinh: _text(
      _first(json, const ['vongTrangSinh', 'vong_trang_sinh']),
    ),
    daiHanAge:
        (_first(json, const ['daiHanAge', 'dai_han_age', 'decadeAge']) as num?)
            ?.toInt(),
    tieuHanAges:
        (_first(json, const ['tieuHanAges', 'tieu_han_ages']) as List?)
            ?.whereType<num>()
            .map((value) => value.toInt())
            .toList(growable: false) ??
        const [],
  );
}

class ChartStar {
  const ChartStar({
    required this.name,
    required this.tag,
    this.brightness = '',
    this.element = '',
    this.type = '',
  });

  final String name;
  final String tag;
  final String brightness;
  final String element;
  final String type;

  factory ChartStar.fromJson(Map<String, dynamic> json) => ChartStar(
    name: _text(json['name']),
    tag: _text(json['tag']),
    brightness: _text(json['brightness']),
    element: _text(json['element']),
    type: _text(json['type']),
  );
}

String _text(Object? value) => value?.toString() ?? '';

List<String> _stringList(Object? value) => value is List
    ? value
          .map(
            (item) => item is Map
                ? _text(item['name'] ?? item['title'] ?? item['label'])
                : item.toString(),
          )
          .where((item) => item.trim().isNotEmpty)
          .toList(growable: false)
    : const [];

List<T> _mapList<T>(Object? value, T Function(Map<String, dynamic>) parser) =>
    value is List
    ? value
          .whereType<Map>()
          .map((item) => parser(Map<String, dynamic>.from(item)))
          .toList(growable: false)
    : const [];

Object? _first(Map<String, dynamic> source, List<String> keys) {
  for (final key in keys) {
    final value = source[key];
    if (value != null && value.toString().trim().isNotEmpty) return value;
  }
  return null;
}

Map<String, dynamic> _chartSource(Map<String, dynamic> json) {
  for (final key in const ['chartData', 'chart_data']) {
    final value = json[key];
    if (value is Map) return Map<String, dynamic>.from(value);
  }
  final data = json['data'];
  if (data is Map) return _chartSource(Map<String, dynamic>.from(data));
  final info = json['info'];
  if (info is Map) {
    return <String, dynamic>{...Map<String, dynamic>.from(info), ...json};
  }
  return json;
}
