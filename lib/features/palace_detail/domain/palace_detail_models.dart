import '../../horoscope/domain/chart_result.dart';

class PalaceDetailContext {
  const PalaceDetailContext({
    required this.chart,
    required this.palace,
    this.chartId,
  });

  final ChartResult chart;
  final ChartPalace palace;
  final String? chartId;

  bool get isSaved => chartId != null && chartId!.trim().isNotEmpty;
}

class PalaceRule {
  const PalaceRule({
    required this.id,
    required this.name,
    required this.palace,
    required this.stars,
    required this.summary,
    required this.content,
  });

  final String id;
  final String name;
  final String palace;
  final List<String> stars;
  final String summary;
  final String content;

  factory PalaceRule.fromJson(Map<String, dynamic> json) => PalaceRule(
    id: _text(json['id']),
    name: _text(json['name'] ?? json['title']),
    palace: _text(json['palace']),
    stars: _strings(json['stars']),
    summary: _text(
      json['summary'] ?? json['shortSummary'] ?? json['description'],
    ),
    content: _text(json['content'] ?? json['meaning'] ?? json['detail']),
  );
}

class TriadRule {
  const TriadRule({
    required this.title,
    required this.nature,
    required this.meaning,
  });

  final String title;
  final String nature;
  final String meaning;

  factory TriadRule.fromJson(Map<String, dynamic> json) => TriadRule(
    title: _text(json['title'] ?? json['name']),
    nature: _text(json['nature'] ?? json['summary']),
    meaning: _text(json['meaning'] ?? json['content']),
  );
}

String _text(Object? value) => value?.toString().trim() ?? '';
List<String> _strings(Object? value) => value is List
    ? value
          .map((item) => item.toString().trim())
          .where((item) => item.isNotEmpty)
          .toList(growable: false)
    : const [];
