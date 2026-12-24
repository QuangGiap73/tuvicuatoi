import 'interpretation_models.dart';
import 'reading_catalog_view.dart';
import 'section_content.dart';

class InterpretationSectionContentResolver {
  const InterpretationSectionContentResolver();

  static final Expando<_StructuredReadingIndex> _indexes =
      Expando<_StructuredReadingIndex>('interpretation-section-index');

  SectionContent resolve({
    required ReadingSection section,
    required InterpretationData interpretation,
    required Map<String, dynamic> chartData,
  }) {
    final canonical = _canonicalSection(section, interpretation);
    if (canonical != null && canonical.fullText.trim().isNotEmpty) {
      final fullText = canonical.fullText.trim();
      return SectionContent(
        preview: _firstText([
          canonical.summary,
          section.summary,
          section.subtitle,
          fullText,
        ]),
        fullContent: fullText,
        source: ContentSource.generatedInterpretation,
        isFallback: false,
        isLockedTeaser: canonical.hasUnlockState && !canonical.isUnlocked,
      );
    }
    final resolved = switch (section.sectionSlug) {
      'ban_menh_va_than' =>
        _fromInterpretation(
              interpretation.personalityCore,
              interpretation.sourceFor('personalityCore'),
            ) ??
            _fromGeneral(chartData, 'menhReading'),
      'am_duong_ngu_hanh' => _amDuongNguHanh(chartData),
      'tong_quan_nhan_sinh' =>
        _fromInterpretation(
              interpretation.aiShortSummary,
              interpretation.sourceFor('aiShortSummary'),
            ) ??
            _fromChartField(chartData, 'aiSummary'),
      final slug when palaceNameBySectionSlug.containsKey(slug) => _palace(
        palaceName: palaceNameBySectionSlug[slug]!,
        interpretation: interpretation,
        chartData: chartData,
      ),
      'dai_van_10_nam' => _fromInterpretation(
        interpretation.decennialFortune,
        interpretation.sourceFor('decennialFortune'),
      ),
      'tieu_han_nam_nay' =>
        _fromInterpretation(
              interpretation.yearlyFortune,
              interpretation.sourceFor('yearlyFortune'),
            ) ??
            _fromGeneral(chartData, 'currentYearFortune'),
      'luu_nien_5_nam' => null,
      'phong_thuy_ung_dung' => _fromInterpretation(
        interpretation.fengshuiAdvice,
        interpretation.sourceFor('fengshuiAdvice'),
      ),
      'loi_khuyen_nghe_nghiep' =>
        _fromInterpretation(
              interpretation.careerFame,
              interpretation.sourceFor('careerFame'),
            ) ??
            _fromGeneral(chartData, 'careerReading'),
      'tuong_hop_nhan_duyen' =>
        _fromInterpretation(
              interpretation.marriageFamily,
              interpretation.sourceFor('marriageFamily'),
            ) ??
            _fromGeneral(chartData, 'loveReading'),
      _ => null,
    };

    if (resolved != null) {
      final preview = section.sectionSlug == 'am_duong_ngu_hanh'
          ? resolved.text
          : _firstText([section.summary, section.subtitle, resolved.text]);
      return SectionContent(
        preview: preview,
        fullContent: resolved.text,
        source: resolved.source,
        isFallback: resolved.isFallback,
      );
    }
    return _catalogFallback(section);
  }

  static StructuredReadingSection? _canonicalSection(
    ReadingSection section,
    InterpretationData interpretation,
  ) {
    final index = _indexes[interpretation] ??=
        _StructuredReadingIndex.fromInterpretation(interpretation);
    final direct = index.find(<String>[
      section.sectionSlug,
      section.topicCode,
      ...section.aliases,
    ]);
    if (direct != null) return direct;
    // Adapter cho response engine đời cũ. Catalog 35 mục dùng snake_case,
    // trong khi /tuvi/read cũ trả timing bằng camelCase và guidance bằng ID
    // `phong-thuy-*`. Chỉ ánh xạ các cặp đã được backend định nghĩa.
    final aliases = _engineAliasesBySection[section.sectionSlug] ?? const [];
    return index.find(aliases);
  }

  static const _engineAliasesBySection = <String, List<String>>{
    'dai_van': ['daiVan'],
    'dai_van_10_nam': ['daiVan'],
    'tieu_van': ['tieuVan'],
    'tieu_han_nam_nay': ['tieuVan'],
    'nguyet_van': ['nguyetVan'],
    'nhat_van': ['nhatVan'],
    'nen_tang_phong_thuy': ['phong-thuy-nen-tang'],
    'khong_gian_song': ['phong-thuy-huong-uu-tien'],
    'vat_pham_va_ung_dung': ['phong-thuy-dieu-chinh'],
  };

  static String _canonicalKey(String value) => _memo(
    _canonicalKeys,
    value,
    () => _fold(value.toLowerCase(), _lowerFold).replaceAll(_nonLowerAlnum, ''),
  );

  _Resolved? _palace({
    required String palaceName,
    required InterpretationData interpretation,
    required Map<String, dynamic> chartData,
  }) {
    final chartPalace = _findChartPalace(chartData, palaceName);
    if (chartPalace != null) {
      final starNames = _mainStarNames(chartPalace);
      for (final palace in interpretation.palaces) {
        if (_palaceKey(palace.palace) != _palaceKey(palaceName)) continue;
        if ((_starsMatch(palace.star, starNames) ||
                _starsMatch(palace.summary, starNames)) &&
            palace.summary.trim().isNotEmpty) {
          return _Resolved(
            palace.summary.trim(),
            interpretation.sourceFor('palaces'),
            false,
          );
        }
      }

      final summary = _firstMapText(chartPalace, const [
        'summary',
        'interpretation',
        'description',
        'meaning',
      ]);
      if (summary != null) {
        return _Resolved(summary, ContentSource.chartPalace, true);
      }
      final descriptions = _mainStarDescriptions(chartPalace);
      if (descriptions.isNotEmpty) {
        return _Resolved(
          descriptions.join('\n\n'),
          ContentSource.chartPalace,
          true,
        );
      }
    }
    return null;
  }

  _Resolved? _amDuongNguHanh(Map<String, dynamic> chartData) {
    const fields = <(String, String)>[
      ('amDuong', 'Âm dương'),
      ('amDuongThuanLy', 'Thuận lý âm dương'),
      ('menh', 'Mệnh'),
      ('cuc', 'Cục'),
      ('menhCucBinhHoa', 'Quan hệ Mệnh – Cục'),
      ('thanCu', 'Thân cư'),
      ('chuMenh', 'Chủ mệnh'),
      ('chuThan', 'Chủ thân'),
    ];
    final lines = <String>[];
    for (final (key, label) in fields) {
      final value = _text(chartData[key]);
      if (value != null) lines.add('$label: $value');
    }
    if (lines.isEmpty) return null;
    return _Resolved(lines.join('\n'), ContentSource.chartGeneralReading, true);
  }

  static _Resolved? _fromInterpretation(String? value, ContentSource source) {
    final text = _text(value);
    if (text == null) return null;
    return _Resolved(text, source, false);
  }

  static _Resolved? _fromGeneral(Map<String, dynamic> chartData, String field) {
    final general = _map(
      chartData['generalReading'] ?? chartData['general_reading'],
    );
    final text = _text(general?[field]);
    return text == null
        ? null
        : _Resolved(text, ContentSource.chartGeneralReading, true);
  }

  static _Resolved? _fromChartField(
    Map<String, dynamic> chartData,
    String field,
  ) {
    final text = _text(chartData[field]);
    return text == null
        ? null
        : _Resolved(text, ContentSource.chartGeneralReading, true);
  }

  static SectionContent _catalogFallback(ReadingSection section) {
    final text = _firstText([section.summary, section.subtitle]);
    if (text.isEmpty) {
      return const SectionContent(
        preview: '',
        fullContent: null,
        source: ContentSource.unavailable,
        isFallback: true,
      );
    }
    return SectionContent(
      preview: text,
      fullContent: text,
      source: ContentSource.catalogSummary,
      isFallback: true,
    );
  }

  static Map<String, dynamic>? _findChartPalace(
    Map<String, dynamic> chartData,
    String palaceName,
  ) {
    final wanted = _palaceKey(palaceName);
    final raw = chartData['palaces'];
    final values = raw is Map
        ? raw.values
        : raw is List
        ? raw
        : const <Object?>[];
    for (final value in values) {
      final palace = _map(value);
      if (palace == null) continue;
      final name = _text(
        palace['name'] ?? palace['palace'] ?? palace['palaceName'],
      );
      if (name != null && _palaceKey(name) == wanted) {
        return palace;
      }
    }
    return null;
  }

  static List<String> _mainStarNames(Map<String, dynamic> palace) =>
      _mainStars(palace)
          .map((star) => _text(star['name']))
          .whereType<String>()
          .toList(growable: false);

  static List<String> _mainStarDescriptions(Map<String, dynamic> palace) =>
      _mainStars(palace)
          .map(
            (star) => _firstMapText(star, const [
              'description',
              'summary',
              'meaning',
            ]),
          )
          .whereType<String>()
          .toList(growable: false);

  static List<Map<String, dynamic>> _mainStars(Map<String, dynamic> palace) =>
      (palace['mainStars'] ?? palace['main_stars']) is List
      ? ((palace['mainStars'] ?? palace['main_stars']) as List)
            .map(_map)
            .whereType<Map<String, dynamic>>()
            .toList(growable: false)
      : const [];

  static bool _starsMatch(String interpretationStars, List<String> chartStars) {
    if (chartStars.isEmpty || interpretationStars.trim().isEmpty) return false;
    final interpreted = _normalize(interpolation: interpretationStars);
    return chartStars.any((star) {
      final expected = _normalize(interpolation: star);
      return expected.isNotEmpty &&
          (interpreted.contains(expected) || expected.contains(interpreted));
    });
  }

  static String _palaceKey(String value) => _memo(
    _palaceKeys,
    value,
    () => _normalize(interpolation: value).replaceFirst(_cungPrefix, ''),
  );

  static final _cungPrefix = RegExp(r'^CUNG ');
  static final _cdCode = RegExp(r'^cd\d+$');

  // Cùng một vài chục tên cung/mã mục lặp lại sau mỗi lần state đổi nên nhớ
  // kết quả; giới hạn kích thước để không phình khi dữ liệu thay đổi.
  static final _palaceKeys = <String, String>{};
  static final _canonicalKeys = <String, String>{};

  static String _memo(
    Map<String, String> cache,
    String key,
    String Function() compute,
  ) {
    final hit = cache[key];
    if (hit != null) return hit;
    if (cache.length >= 512) cache.clear();
    return cache[key] = compute();
  }

  static String _normalize({required String interpolation}) {
    final folded = _fold(interpolation.toUpperCase().trim(), _upperFold);
    return folded.replaceAll(_nonUpperAlnum, ' ').trim();
  }

  // Bảng bỏ dấu dựng một lần; mỗi chuỗi chỉ duyệt một lượt thay vì ~110 lần
  // `replaceAll` (hàm này chạy cho mọi thẻ mục sau mỗi lần state đổi).
  static final _nonLowerAlnum = RegExp(r'[^a-z0-9]+');
  static final _nonUpperAlnum = RegExp(r'[^A-Z0-9]+');
  static final Map<int, String> _lowerFold = _foldTable(const {
    'a': 'áàảãạăắằẳẵặâấầẩẫậ',
    'e': 'éèẻẽẹêếềểễệ',
    'i': 'íìỉĩị',
    'o': 'óòỏõọôốồổỗộơớờởỡợ',
    'u': 'úùủũụưứừửữự',
    'y': 'ýỳỷỹỵ',
    'd': 'đ',
  });
  static final Map<int, String> _upperFold = _foldTable(const {
    'A': 'ÁÀẢÃẠĂẮẰẲẴẶÂẤẦẨẪẬ',
    'E': 'ÉÈẺẼẸÊẾỀỂỄỆ',
    'I': 'ÍÌỈĨỊ',
    'O': 'ÓÒỎÕỌÔỐỒỔỖỘƠỚỜỞỠỢ',
    'U': 'ÚÙỦŨỤƯỨỪỬỮỰ',
    'Y': 'ÝỲỶỸỴ',
    'D': 'Đ',
  });

  static Map<int, String> _foldTable(Map<String, String> groups) => {
    for (final entry in groups.entries)
      for (final rune in entry.value.runes) rune: entry.key,
  };

  static String _fold(String value, Map<int, String> table) {
    final buffer = StringBuffer();
    for (final rune in value.runes) {
      buffer.write(table[rune] ?? String.fromCharCode(rune));
    }
    return buffer.toString();
  }

  static String? _firstMapText(Map<String, dynamic> map, List<String> fields) {
    for (final field in fields) {
      final value = _text(map[field]);
      if (value != null) return value;
    }
    return null;
  }

  static String _firstText(Iterable<Object?> values) {
    for (final value in values) {
      final text = _text(value);
      if (text != null) return text;
    }
    return '';
  }

  static String? _text(Object? value) {
    final text = value?.toString().trim() ?? '';
    return text.isEmpty ? null : text;
  }

  static Map<String, dynamic>? _map(Object? value) =>
      value is Map ? Map<String, dynamic>.from(value) : null;
}

class _StructuredReadingIndex {
  _StructuredReadingIndex(this._byKey);

  final Map<String, StructuredReadingSection> _byKey;

  factory _StructuredReadingIndex.fromInterpretation(
    InterpretationData interpretation,
  ) {
    final byKey = <String, StructuredReadingSection>{};
    final candidates = <StructuredReadingSection>[
      ...interpretation.overviewSections,
      ...interpretation.palaceReadingSections,
      ...interpretation.timingReadingSections,
      ...interpretation.guidanceSections,
    ];
    for (final candidate in candidates) {
      final values = <String>[
        candidate.id,
        candidate.sectionSlug,
        candidate.topicCode,
        if (candidate.title.trim().isNotEmpty) 'cung_${candidate.title}',
      ];
      for (final value in values) {
        if (value.trim().isEmpty) continue;
        final key = InterpretationSectionContentResolver._canonicalKey(value);
        byKey.putIfAbsent(key, () => candidate);
      }
    }
    return _StructuredReadingIndex(Map.unmodifiable(byKey));
  }

  StructuredReadingSection? find(Iterable<String> values) {
    for (final value in values) {
      if (value.trim().isEmpty) continue;
      final expected = InterpretationSectionContentResolver._canonicalKey(
        value,
      );
      final exact = _byKey[expected];
      if (exact != null) return exact;
      if (InterpretationSectionContentResolver._cdCode.hasMatch(expected)) {
        for (final entry in _byKey.entries) {
          if (entry.key.startsWith(expected)) return entry.value;
        }
      }
    }
    return null;
  }
}

class _Resolved {
  const _Resolved(this.text, this.source, this.isFallback);
  final String text;
  final ContentSource source;
  final bool isFallback;
}
