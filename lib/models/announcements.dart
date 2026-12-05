class Announcement {
  final String id;
  final String title;
  final String body;
  final int timestamp;

  const Announcement({
    required this.id,
    required this.title,
    required this.body,
    required this.timestamp,
  });

  factory Announcement.fromMap(
    String id,
    Map<dynamic, dynamic> data,
  ) {
    return Announcement(
      id: id,
      title: (data['title'] ?? '').toString(),
      body: (data['body'] ?? '').toString(),
      timestamp: toMilliseconds(data['timestamp']),
    );
  }

  static int toMilliseconds(dynamic value) {
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) {
      return int.tryParse(value) ?? 0;
    }
    return 0;
  }

  DateTime get dateTime =>
      DateTime.fromMillisecondsSinceEpoch(timestamp);
}
