import 'package:flutter/foundation.dart';

import 'palm_enums.dart';
import 'palm_json.dart';
import 'palm_mole.dart';

/// Một hồi luận giải đã mở (tiêu đề tách khỏi nội dung).
@immutable
class PalmChapter {
  const PalmChapter({
    required this.number,
    required this.title,
    required this.body,
  });

  /// Máy chủ trả `"1. Tiêu đề\n\nNội dung..."`: lấy số hồi, tiêu đề và thân.
  factory PalmChapter.parse(String raw, {required int fallbackNumber}) {
    final text = raw.trim();
    final split = text.indexOf('\n');
    final first = split < 0 ? text : text.substring(0, split).trim();
    final match = RegExp(r'^(\d+)\s*[.)]\s*(.+)$').firstMatch(first);
    if (match == null) {
      return PalmChapter(number: fallbackNumber, title: '', body: text);
    }
    return PalmChapter(
      number: int.parse(match.group(1)!),
      title: match.group(2)!.trim(),
      body: split < 0 ? '' : text.substring(split + 1).trim(),
    );
  }

  final int number;
  final String title;
  final String body;
}

/// Hồi còn khóa: chỉ có tiêu đề, không có nội dung.
@immutable
class PalmLockedChapter {
  const PalmLockedChapter({required this.number, required this.title});

  final int number;
  final String title;
}

/// Một chủ đề (Tính Cách, Sự Nghiệp, Tình Duyên, Sức Khỏe), 4 hồi.
@immutable
class PalmTheme {
  const PalmTheme({
    required this.code,
    required this.title,
    required this.subtitle,
    required this.summary,
    required this.keyTakeaway,
    required this.wordCount,
    required this.chapters,
    required this.lockedChapters,
    required this.lockedWordCount,
    required this.teaser,
  });

  factory PalmTheme.fromJson(PalmThemeCode code, Map<String, dynamic> json) {
    final raw = jsonMap(json['chapters']);
    // `chapter_2` đứng trước `chapter_10`: xếp theo số, không theo chữ.
    final keys = raw.keys.toList()
      ..sort((a, b) => _keyNumber(a).compareTo(_keyNumber(b)));
    final chapters = [
      for (final key in keys)
        if (jsonString(raw[key]).isNotEmpty)
          PalmChapter.parse(
            jsonString(raw[key]),
            fallbackNumber: _keyNumber(key),
          ),
    ];
    final firstLocked = chapters.isEmpty ? 1 : chapters.last.number + 1;
    final headings = jsonStrings(json['locked_chapter_headings']);
    return PalmTheme(
      code: code,
      title: jsonString(json['title'], code.label),
      subtitle: jsonString(json['subtitle']),
      summary: jsonString(json['summary_short']),
      keyTakeaway: jsonString(json['key_takeaway']),
      wordCount: jsonInt(json['word_count']),
      chapters: chapters,
      lockedChapters: [
        for (var i = 0; i < headings.length; i++)
          PalmLockedChapter(
            number: firstLocked + i,
            title: _stripNumber(headings[i]),
          ),
      ],
      lockedWordCount: jsonInt(json['locked_word_count']),
      teaser: jsonString(json['locked_teaser_snippet']),
    );
  }

  static int _keyNumber(String key) =>
      int.tryParse(key.replaceAll(RegExp(r'\D'), '')) ?? 0;

  static String _stripNumber(String heading) =>
      heading.replaceFirst(RegExp(r'^\d+\s*[.)]\s*'), '').trim();

  final PalmThemeCode code;
  final String title;
  final String subtitle;
  final String summary;
  final String keyTakeaway;
  final int wordCount;
  final List<PalmChapter> chapters;
  final List<PalmLockedChapter> lockedChapters;
  final int lockedWordCount;
  final String teaser;

  bool get hasLocked => lockedChapters.isNotEmpty;
  int get totalChapters => chapters.length + lockedChapters.length;
}

@immutable
class PalmEssenceCard {
  const PalmEssenceCard({
    required this.type,
    required this.badge,
    required this.title,
    required this.subtitle,
    required this.highlight,
    required this.icon,
  });

  factory PalmEssenceCard.fromJson(Map<String, dynamic> json) =>
      PalmEssenceCard(
        type: jsonString(json['card_type']),
        badge: jsonString(json['badge_label']),
        title: jsonString(json['title']),
        subtitle: jsonString(json['subtitle']),
        highlight: jsonString(json['highlight_text']),
        icon: jsonString(json['icon_name']),
      );

  final String type;
  final String badge;
  final String title;
  final String subtitle;
  final String highlight;

  /// Tên biểu tượng của web (`compass`, `sparkles`, `calendar`): app tự ánh xạ.
  final String icon;
}

@immutable
class PalmAdvice {
  const PalmAdvice({
    required this.aspect,
    required this.observation,
    required this.advice,
  });

  factory PalmAdvice.fromJson(Map<String, dynamic> json) => PalmAdvice(
    aspect: jsonString(json['aspect']),
    observation: jsonString(json['observation']),
    advice: jsonString(json['advice']),
  );

  final String aspect;
  final String observation;
  final String advice;
}

@immutable
class PalmMount {
  const PalmMount({
    required this.name,
    required this.element,
    required this.meaning,
    required this.cultivation,
  });

  factory PalmMount.fromJson(Map<String, dynamic> json) => PalmMount(
    name: jsonString(json['name']),
    element: jsonString(json['element']),
    meaning: jsonString(json['meaning']),
    cultivation: jsonString(json['cultivation']),
  );

  final String name;
  final String element;
  final String meaning;
  final String cultivation;
}

/// Chặng đời: tiền vận, trung vận, hậu vận.
@immutable
class PalmPhase {
  const PalmPhase({
    required this.name,
    required this.focus,
    required this.message,
  });

  factory PalmPhase.fromJson(Map<String, dynamic> json) => PalmPhase(
    name: jsonString(json['phase_name']),
    focus: jsonString(json['focus']),
    message: jsonString(json['message']),
  );

  final String name;
  final String focus;
  final String message;
}

/// Mục Tam Tài: tên trụ → đoạn luận.
@immutable
class PalmTamTaiNote {
  const PalmTamTaiNote({required this.title, required this.text});

  final String title;
  final String text;
}

/// Bài luận giải đầy đủ (`interpret` hoặc `interpret_data` của lần quét).
@immutable
class PalmReading {
  const PalmReading({
    required this.tamTaiNotes,
    required this.essenceCards,
    required this.advices,
    required this.mounts,
    required this.phases,
    required this.themes,
    required this.moralQuote,
    required this.canChi,
    required this.lunarBadge,
    required this.handElementName,
    required this.handTemperament,
    required this.isUnlockedFull,
    required this.unlockedThemes,
    required this.hasRoyalPdf,
    required this.isAudioUnlocked,
    this.missingBirthNote,
    this.audioUnlockToken,
    this.moleAnalysis,
  });

  factory PalmReading.fromJson(Map<String, dynamic> json) {
    final themes = jsonMap(json['thematic_readings']);
    final badge = jsonMap(json['hand_element_badge']);
    return PalmReading(
      tamTaiNotes: [
        for (final e in jsonMap(json['tam_tai_summary']).entries)
          if (jsonString(e.value).isNotEmpty)
            PalmTamTaiNote(title: e.key, text: jsonString(e.value)),
      ],
      essenceCards: jsonMaps(
        json['essence_cards'],
      ).map(PalmEssenceCard.fromJson).toList(),
      advices: jsonMaps(
        json['cultivation_advices'],
      ).map(PalmAdvice.fromJson).toList(),
      mounts: jsonMaps(
        json['mounts_analysis'],
      ).map(PalmMount.fromJson).toList(),
      phases: jsonMaps(
        json['timeline_phases'],
      ).map(PalmPhase.fromJson).toList(),
      // Luôn theo thứ tự cố định, bỏ chủ đề máy chủ không gửi.
      themes: [
        for (final code in PalmThemeCode.values)
          if (themes[code.apiValue] is Map)
            PalmTheme.fromJson(code, jsonMap(themes[code.apiValue])),
      ],
      moralQuote: jsonString(json['moral_quote']),
      canChi: jsonString(json['can_chi']),
      lunarBadge: jsonString(
        jsonMap(json['lunar_birth_info'])['badge_display'],
      ),
      handElementName: jsonString(badge['element_name_vi']),
      handTemperament: jsonString(badge['temperament']),
      isUnlockedFull: jsonBool(json['is_unlocked_full']),
      unlockedThemes: jsonStrings(json['unlocked_themes']),
      hasRoyalPdf: jsonBool(json['has_royal_pdf']),
      isAudioUnlocked: jsonBool(json['is_audio_unlocked']),
      missingBirthNote: jsonStringOrNull(json['missing_birth_year_note']),
      audioUnlockToken: jsonStringOrNull(json['audio_unlock_token']),
      moleAnalysis: PalmMoleAnalysis.tryParse(json['mole_analysis']),
    );
  }

  final List<PalmTamTaiNote> tamTaiNotes;
  final List<PalmEssenceCard> essenceCards;
  final List<PalmAdvice> advices;
  final List<PalmMount> mounts;
  final List<PalmPhase> phases;
  final List<PalmTheme> themes;
  final String moralQuote;
  final String canChi;
  final String lunarBadge;
  final String handElementName;
  final String handTemperament;
  final bool isUnlockedFull;
  final List<String> unlockedThemes;
  final bool hasRoyalPdf;
  final bool isAudioUnlocked;
  final String? missingBirthNote;

  /// Mã mở khóa audio: nhạy cảm, không ghi log.
  final String? audioUnlockToken;

  /// Luận giải nốt ruồi đã lưu cùng lần quét (nếu người dùng từng chấm).
  final PalmMoleAnalysis? moleAnalysis;

  int get totalChapters => themes.fold(0, (sum, t) => sum + t.totalChapters);
  int get lockedChapterCount =>
      themes.fold(0, (sum, t) => sum + t.lockedChapters.length);
  bool get hasLockedChapters => lockedChapterCount > 0;

  PalmTheme? theme(PalmThemeCode code) {
    for (final t in themes) {
      if (t.code == code) return t;
    }
    return null;
  }
}
