import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class SkinScanHistoryRecord {
  final String id;
  final String imageName;
  final String prompt;
  final String result;
  final String source;
  final DateTime createdAt;

  const SkinScanHistoryRecord({
    required this.id,
    required this.imageName,
    required this.prompt,
    required this.result,
    required this.source,
    required this.createdAt,
  });

  factory SkinScanHistoryRecord.fromJson(Map<String, dynamic> json) {
    return SkinScanHistoryRecord(
      id: json['id']?.toString() ?? '',
      imageName: json['imageName']?.toString() ?? 'skin_scan.jpg',
      prompt: json['prompt']?.toString() ?? '',
      result: json['result']?.toString() ?? '',
      source: json['source']?.toString() ?? 'unknown',
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? '') ?? DateTime.now(),
    );
  }

  factory SkinScanHistoryRecord.fromAnalysis({
    required String imageName,
    required String prompt,
    required String result,
    required String source,
  }) {
    return SkinScanHistoryRecord(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      imageName: imageName,
      prompt: prompt,
      result: result,
      source: source,
      createdAt: DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'imageName': imageName,
      'prompt': prompt,
      'result': result,
      'source': source,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  bool get isFallback => source == 'fallback';

  String get sourceLabel => isFallback ? 'Fallback' : 'Real';

  String get shortResult {
    final text = result.trim();
    if (text.length <= 120) return text;
    return '${text.substring(0, 120)}...';
  }
}

class SkinScanHistoryService {
  SkinScanHistoryService._();

  static final SkinScanHistoryService instance = SkinScanHistoryService._();
  static const String _storageKey = 'skinly_skin_scan_history';
  static const int _maxRecords = 30;

  Future<List<SkinScanHistoryRecord>> loadHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_storageKey) ?? <String>[];
    return raw
        .map((item) {
          try {
            final decoded = jsonDecode(item) as Map<String, dynamic>;
            return SkinScanHistoryRecord.fromJson(decoded);
          } catch (_) {
            return null;
          }
        })
        .whereType<SkinScanHistoryRecord>()
        .toList();
  }

  Future<void> addRecord(SkinScanHistoryRecord record) async {
    final prefs = await SharedPreferences.getInstance();
    final current = await loadHistory();
    final updated = [record, ...current];
    final sliced = updated.take(_maxRecords).toList();
    await prefs.setStringList(
      _storageKey,
      sliced.map((item) => jsonEncode(item.toJson())).toList(),
    );
  }

  Future<void> clearHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_storageKey);
  }
}
