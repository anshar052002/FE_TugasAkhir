import 'dart:convert';

class PredictionHistory {
  final String id;
  final String imagePath;
  final String result;
  final String diseaseTitle;
  final double confidence;
  final DateTime timestamp;
  final Map<String, dynamic>? diseaseInfo;
  final Map<String, double>? allScores;

  PredictionHistory({
    required this.id,
    required this.imagePath,
    required this.result,
    required this.diseaseTitle,
    required this.confidence,
    required this.timestamp,
    this.diseaseInfo,
    this.allScores,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'imagePath': imagePath,
    'result': result,
    'diseaseTitle': diseaseTitle,
    'confidence': confidence,
    'timestamp': timestamp.toIso8601String(),
    'diseaseInfo': diseaseInfo,
    'allScores': allScores,
  };

  factory PredictionHistory.fromJson(Map<String, dynamic> json) => PredictionHistory(
    id: json['id'],
    imagePath: json['imagePath'],
    result: json['result'],
    diseaseTitle: json['diseaseTitle'],
    confidence: json['confidence']?.toDouble() ?? 0.0,
    timestamp: DateTime.parse(json['timestamp']),
    diseaseInfo: json['diseaseInfo'],
    allScores: json['allScores'] != null 
      ? Map<String, double>.from(json['allScores'].map((k, v) => MapEntry(k, v?.toDouble() ?? 0.0)))
      : null,
  );

  String toJsonString() => jsonEncode(toJson());

  factory PredictionHistory.fromJsonString(String jsonString) => 
    PredictionHistory.fromJson(jsonDecode(jsonString));

  // Helper methods
  String get severityLevel {
    if (diseaseInfo != null && diseaseInfo!['severity'] != null) {
      return diseaseInfo!['severity'];
    }
    return 'Unknown';
  }

  String get formattedDate {
    return '${timestamp.day}/${timestamp.month}/${timestamp.year}';
  }

  String get formattedTime {
    return '${timestamp.hour.toString().padLeft(2, '0')}:${timestamp.minute.toString().padLeft(2, '0')}';
  }

  String get formattedDateTime {
    return '$formattedDate $formattedTime';
  }

  bool get isHealthy => result.toLowerCase().contains('healthy');
  bool get isDiseased => !isHealthy;
}
