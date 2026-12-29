import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../domain/kd_hexagram.dart';

/// 64 quẻ đã lưu trên máy, kèm lúc lưu.
@immutable
class KdStoredHexagrams {
  const KdStoredHexagrams(this.items, this.savedAt);

  final List<KdHexagram> items;
  final DateTime savedAt;

  /// Đủ 64 quẻ, bits hợp lệ.
  bool get isComplete =>
      items.length == 64 && items.every((h) => h.hasValidBits);
}

/// Nơi lưu kinh văn trên máy để tra được khi không có mạng. Dữ liệu công khai,
/// không gắn với tài khoản. Mọi lỗi đọc/ghi đều nuốt: lưu máy chỉ là bản
/// tăng tốc, không bao giờ làm hỏng luồng chính.
abstract interface class KdHexagramStore {
  Future<KdStoredHexagrams?> readList();
  Future<void> writeList(List<KdHexagram> items);

  /// Chi tiết một quẻ (JSON gốc của máy chủ), hoặc `null` nếu chưa có.
  Future<Map<String, dynamic>?> readDetail(int id);
  Future<void> writeDetail(int id, Map<String, dynamic> json);
}

class FileKdHexagramStore implements KdHexagramStore {
  Directory? _dir;

  Future<Directory> _directory() async {
    final cached = _dir;
    if (cached != null) return cached;
    final support = await getApplicationSupportDirectory();
    final dir = Directory('${support.path}/kinh_dich');
    if (!await dir.exists()) await dir.create(recursive: true);
    return _dir = dir;
  }

  Future<File> _file(String name) async =>
      File('${(await _directory()).path}/$name');

  Future<Object?> _readJson(String name) async {
    try {
      final file = await _file(name);
      if (!await file.exists()) return null;
      return jsonDecode(await file.readAsString());
    } on Object {
      return null;
    }
  }

  Future<void> _writeJson(String name, Object value) async {
    try {
      final file = await _file(name);
      // Ghi ra tệp tạm rồi đổi tên để tắt app giữa chừng không để lại tệp hỏng.
      final temp = File('${file.path}.tmp');
      await temp.writeAsString(jsonEncode(value), flush: true);
      await temp.rename(file.path);
    } on Object {
      // Lưu máy chỉ để tăng tốc.
    }
  }

  @override
  Future<KdStoredHexagrams?> readList() async {
    final raw = await _readJson('hexagrams.json');
    if (raw is! Map || raw['v'] != 1 || raw['items'] is! List) return null;
    final savedAt = DateTime.tryParse('${raw['savedAt']}');
    if (savedAt == null) return null;
    try {
      final items = [
        for (final m in raw['items'] as List)
          if (m is Map) KdHexagram.fromJson(Map<String, dynamic>.from(m)),
      ];
      return KdStoredHexagrams(items, savedAt);
    } on Object {
      return null;
    }
  }

  @override
  Future<void> writeList(List<KdHexagram> items) =>
      _writeJson('hexagrams.json', {
        'v': 1,
        'savedAt': DateTime.now().toUtc().toIso8601String(),
        'items': [for (final h in items) h.toJson()],
      });

  @override
  Future<Map<String, dynamic>?> readDetail(int id) async {
    final raw = await _readJson('hexagram_$id.json');
    return raw is Map && raw['v'] == 1 && raw['data'] is Map
        ? Map<String, dynamic>.from(raw['data'] as Map)
        : null;
  }

  @override
  Future<void> writeDetail(int id, Map<String, dynamic> json) =>
      _writeJson('hexagram_$id.json', {'v': 1, 'data': json});
}

final kdHexagramStoreProvider = Provider<KdHexagramStore>(
  (ref) => FileKdHexagramStore(),
);
