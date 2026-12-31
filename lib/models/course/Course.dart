class Course {
  final int id;
  final String category;
  final String title;
  final String shortDescription;
  final String fullDescription;
  final String teacherName;
  final double price;
  final int durationDays;
  final String image;
  final String status;
  final String? createdAt;
  final String? lastUpdated;
  final String? reviewStart;
  final bool isLive;
  final String? activeRoom;
  final String? liveUrl;
  final String? liveStatus;

  Course({
    required this.id,
    required this.category,
    required this.title,
    required this.shortDescription,
    required this.fullDescription,
    required this.teacherName,
    required this.price,
    required this.durationDays,
    required this.image,
    required this.status,
    this.createdAt,
    this.lastUpdated,
    this.reviewStart,
    this.isLive = false,
    this.activeRoom,
    this.liveUrl,
    this.liveStatus,
  });

  factory Course.fromJson(Map<String, dynamic> json) {
    return Course(
      id:
          int.tryParse((json['id'] ?? json['course_id'] ?? '0').toString()) ??
          0,

      category: (json['category'] ?? json['course_category'] ?? '').toString(),

      title: (json['title'] ?? json['course_title'] ?? json['name'] ?? '')
          .toString(),

      shortDescription:
          (json['short_description'] ?? json['shortDescription'] ?? json['description'] ?? '')
              .toString(),

      fullDescription:
          (json['full_description'] ?? json['fullDescription'] ?? json['description'] ?? '')
              .toString(),

      teacherName:
          (json['teacher_name'] ??
                  json['instructor'] ??
                  json['teacherName'] ??
                  '')
              .toString(),

      price:
          double.tryParse(
            (json['price'] ?? json['course_price'] ?? '0').toString(),
          ) ??
          0.0,

      durationDays:
          int.tryParse(
            (json['duration_days'] ?? json['durationDays'] ?? '0').toString(),
          ) ??
          0,

      image: (json['image'] ?? json['image_url'] ?? json['course_image'] ?? '')
          .toString(),

      status: (json['status'] ?? '').toString(),

      createdAt: (json['created_at'] ?? json['createdAt'])?.toString(),

      lastUpdated: (json['last_updated'] ?? json['lastUpdated'])?.toString(),

      reviewStart: (json['review_start'] ?? json['reviewStart'])?.toString(),
      isLive: _parseLive(json),
      activeRoom: (json['active_room'] ?? json['room_name'] ?? json['roomName'])
          ?.toString(),
      liveUrl: (json['live_url'] ?? json['liveUrl'])?.toString(),
      liveStatus: (json['live_status'] ?? json['liveStatus'])?.toString(),
    );
  }

  static bool _parseLive(Map<String, dynamic> json) {
    final raw =
        json['is_live'] ??
        json['isLive'] ??
        json['live_status'] ??
        json['liveStatus'] ??
        json['active_room'];
    if (raw is bool) return raw;
    if (raw is num) return raw != 0;
    final value = raw?.toString().toLowerCase();
    return value == '1' ||
        value == 'true' ||
        value == 'live' ||
        value == 'active' ||
        (json['live_url'] != null || json['liveUrl'] != null);
  }
}
