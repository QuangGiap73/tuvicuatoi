import 'package:flutter/foundation.dart';

import 'palm_enums.dart';
import 'palm_json.dart';
import 'palm_reading.dart';

/// Một giọng đọc (`GET /palm/tts/voices`). Các trường riêng của nhà cung cấp
/// giọng ở phía máy chủ không cần cho app.
@immutable
class PalmVoice {
  const PalmVoice({
    required this.id,
    required this.name,
    required this.artist,
    required this.accent,
    required this.description,
    required this.region,
    required this.badge,
  });

  factory PalmVoice.fromJson(Map<String, dynamic> json) => PalmVoice(
    id: jsonString(json['voice_id']),
    name: jsonString(json['display_label'], jsonString(json['label'])),
    artist: jsonString(json['artist_name']),
    accent: jsonString(json['accent_tag']),
    description: jsonString(json['description']),
    region: jsonString(json['region']),
    badge: jsonString(json['avatar_code']),
  );

  final String id;
  final String name;
  final String artist;
  final String accent;
  final String description;
  final String region;

  /// Biểu tượng đại diện do máy chủ cấp (🌸, 🌴...).
  final String badge;
}

/// Kết quả tổng hợp giọng (`POST /palm/tts`): đường dẫn tới file MP3.
@immutable
class PalmTtsClip {
  const PalmTtsClip({
    required this.audioUrl,
    required this.voiceId,
    required this.cached,
    required this.segmentIndex,
    required this.totalSegments,
  });

  factory PalmTtsClip.fromJson(Map<String, dynamic> json) => PalmTtsClip(
    audioUrl: resolvePalmMediaUrl(json['audio_url']) ?? '',
    voiceId: jsonString(json['voice_id']),
    cached: jsonBool(json['cached']),
    segmentIndex: jsonInt(json['segment_index']),
    totalSegments: jsonInt(json['total_segments'], 1),
  );

  final String audioUrl;
  final String voiceId;
  final bool cached;
  final int segmentIndex;
  final int totalSegments;

  bool get isPlayable => audioUrl.isNotEmpty;
}

/// Một hồi trong danh sách nghe: nội dung để đọc và nhãn hiển thị.
@immutable
class PalmAudioTrack {
  const PalmAudioTrack({
    required this.theme,
    required this.number,
    required this.title,
    required this.text,
    required this.playable,
  });

  final PalmThemeCode theme;
  final int number;
  final String title;

  /// Văn bản đưa cho giọng đọc (rỗng với hồi còn khóa).
  final String text;
  final bool playable;

  /// "Hồi 2 · Chiều sâu tâm thức".
  String get label => title.isEmpty ? 'Hồi $number' : 'Hồi $number · $title';
}

/// Giới hạn ký tự của một lần gọi `POST /palm/tts` là 6000; chừa dư.
const palmTtsChunkLimit = 5500;

/// Danh sách nghe theo đúng thứ tự đọc: 4 chủ đề × các hồi. Hồi còn khóa vẫn
/// có mặt (để người nghe thấy còn gì) nhưng không phát được.
List<PalmAudioTrack> buildPalmAudioTracks(PalmReading reading) => [
  for (final theme in reading.themes) ...[
    for (final c in theme.chapters)
      PalmAudioTrack(
        theme: theme.code,
        number: c.number,
        title: c.title,
        text: palmSpokenText(c),
        playable: true,
      ),
    for (final c in theme.lockedChapters)
      PalmAudioTrack(
        theme: theme.code,
        number: c.number,
        title: c.title,
        text: '',
        playable: false,
      ),
  ],
];

/// Văn bản đọc của một hồi: tiêu đề rồi nội dung, bỏ ký hiệu trình bày.
String palmSpokenText(PalmChapter chapter) {
  final body = chapter.body
      .replaceAll(RegExp(r'[*_#>`]+'), '')
      .replaceAll(RegExp(r'[ \t]+'), ' ')
      .trim();
  final head = chapter.title.isEmpty ? 'Hồi ${chapter.number}' : chapter.title;
  return '$head.\n\n$body'.trim();
}

/// Kích thước các đoạn đầu của một hồi: đoạn đầu ngắn để máy chủ tạo giọng
/// xong sớm và phát ngay; các đoạn sau dài dần vì đã có thời gian đệm.
const palmTtsHeadSizes = [300, 600];

/// Cỡ đoạn từ đoạn thứ ba trở đi. Nhỏ để mỗi lần máy chủ tạo giọng ngắn hơn thời
/// gian đọc đoạn trước (đoạn 800 ký tự đọc khoảng 50 giây), nên đoạn kế luôn kịp
/// có trước khi đoạn hiện tại hết.
const palmTtsSteadyChunk = 800;

/// Cắt [text] thành các đoạn không quá [limit] ký tự, ưu tiên cắt ở chỗ xuống
/// đoạn rồi tới dấu câu để giọng đọc không bị ngắt giữa câu.
List<String> splitForTts(String text, {int limit = palmTtsChunkLimit}) =>
    splitForTtsProgressive(text, head: const [], limit: limit);

/// Như [splitForTts] nhưng các đoạn đầu theo cỡ [head] (ngắn rồi dài dần), các
/// đoạn còn lại tối đa [limit]. Phần dư nhỏ được gộp vào đoạn cuối chứ không
/// tách thành một đoạn lẻ.
List<String> splitForTtsProgressive(
  String text, {
  List<int> head = palmTtsHeadSizes,
  int limit = palmTtsChunkLimit,
}) {
  var rest = text.trim();
  final chunks = <String>[];
  while (rest.isNotEmpty) {
    final size = chunks.length < head.length ? head[chunks.length] : limit;
    if (rest.length <= size ||
        (rest.length <= size * 5 ~/ 4 && rest.length <= limit)) {
      chunks.add(rest);
      break;
    }
    final cut = _cutPoint(rest, size);
    chunks.add(rest.substring(0, cut).trim());
    rest = rest.substring(cut).trim();
  }
  return chunks;
}

int _cutPoint(String rest, int size) {
  var cut = rest.lastIndexOf('\n\n', size);
  if (cut < size ~/ 2) {
    cut = rest.lastIndexOf(RegExp(r'[.!?…]\s'), size);
    if (cut >= size ~/ 2) cut += 1;
  }
  if (cut < size ~/ 2) cut = rest.lastIndexOf(' ', size);
  return cut <= 0 ? size : cut;
}
