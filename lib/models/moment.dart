import 'dart:convert';

class Moment {
  final String id;
  final String content;
  final List<String> images;
  final String? location;
  final String? weather;
  final double moodValue;
  final List<String> tags;
  final DateTime createdAt;
  final bool isPrivate;

  Moment({
    required this.id,
    required this.content,
    this.images = const [],
    this.location,
    this.weather,
    this.moodValue = 50,
    this.tags = const [],
    required this.createdAt,
    this.isPrivate = true,
  });

  String get moodLabel {
    if (moodValue < 20) return '极其低落';
    if (moodValue < 40) return '有些忧郁';
    if (moodValue < 60) return '平淡如水';
    if (moodValue < 80) return '心情不错';
    if (moodValue < 100) return '格外愉悦';
    return '惊喜万分';
  }

  String get formattedTime {
    final hour = createdAt.hour;
    final minute = createdAt.minute.toString().padLeft(2, '0');
    final period = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
    return '$displayHour:$minute $period';
  }

  String get primaryTag => tags.isNotEmpty ? tags.first : '#日常';

  bool get hasImages => images.isNotEmpty;
  bool get hasLocation => location != null && location!.isNotEmpty;
  bool get isQuoteOnly => content.isNotEmpty && !hasImages && !hasLocation;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'content': content,
      'images': images,
      'location': location,
      'weather': weather,
      'moodValue': moodValue,
      'tags': tags,
      'createdAt': createdAt.toIso8601String(),
      'isPrivate': isPrivate,
    };
  }

  factory Moment.fromJson(Map<String, dynamic> json) {
    return Moment(
      id: json['id'] as String,
      content: json['content'] as String,
      images: List<String>.from(json['images'] ?? []),
      location: json['location'] as String?,
      weather: json['weather'] as String?,
      moodValue: (json['moodValue'] as num?)?.toDouble() ?? 50,
      tags: List<String>.from(json['tags'] ?? []),
      createdAt: DateTime.parse(json['createdAt'] as String),
      isPrivate: json['isPrivate'] as bool? ?? true,
    );
  }

  static String encodeList(List<Moment> moments) {
    return jsonEncode(moments.map((m) => m.toJson()).toList());
  }

  static List<Moment> decodeList(String jsonString) {
    final list = jsonDecode(jsonString) as List<dynamic>;
    return list.map((item) => Moment.fromJson(item as Map<String, dynamic>)).toList();
  }
}
