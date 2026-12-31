class CourseDetailsResponse {
  final bool success;
  final CourseDetails course;

  CourseDetailsResponse({
    required this.success,
    required this.course,
  });

  factory CourseDetailsResponse.fromJson(Map<String, dynamic> json) {
    return CourseDetailsResponse(
      success: _asBool(json['success']),
      course: CourseDetails.fromJson(
        _asMap(json['course']),
      ),
    );
  }
}

class CourseDetails {
  final int id;
  final String title;
  final String? shortDescription;
  final String? description;
  final String? thumbnail;
  final double price;
  final int durationDays;

  final bool enrolled;
  final bool expired;

  final String? startAt;
  final String? expiresAt;

  final int remainingDays;
  final int remainingSeconds;

  final List<CourseSection> sections;

  CourseDetails({
    required this.id,
    required this.title,
    this.shortDescription,
    this.description,
    this.thumbnail,
    required this.price,
    this.durationDays = 365,
    required this.enrolled,
    required this.expired,
    this.startAt,
    this.expiresAt,
    this.remainingDays = 0,
    this.remainingSeconds = 0,
    required this.sections,
  });

  factory CourseDetails.fromJson(Map<String, dynamic> json) {
    final sectionList = json['sections'];

    return CourseDetails(
      id: _asInt(json['id']),
      title: _asString(json['title']),
      shortDescription: _asNullableString(json['short_description'] ?? json['shortDescription']),
      description: _asNullableString(json['full_description'] ?? json['fullDescription'] ?? json['description']),
      thumbnail: _asNullableString(json['thumbnail']),
      price: _asDouble(json['price']),
      durationDays: _asInt(json['duration_days'], fallback: 365),

      enrolled: _asBool(json['enrolled']),
      expired: _asBool(json['expired']),

      startAt: _asNullableString(json['start_at']),
      expiresAt: _asNullableString(json['expires_at']),

      remainingDays: _asInt(json['remaining_days']),
      remainingSeconds: _asInt(json['remaining_seconds']),

      sections: sectionList is List
          ? sectionList
          .whereType<Map>()
          .map(
            (item) => CourseSection.fromJson(
          Map<String, dynamic>.from(item),
        ),
      )
          .toList()
          : [],
    );
  }
}

class CourseSection {
  final int id;
  final String title;
  final List<Lecture> lectures;

  CourseSection({
    required this.id,
    required this.title,
    required this.lectures,
  });

  factory CourseSection.fromJson(Map<String, dynamic> json) {
    final lectureList = json['lectures'];

    return CourseSection(
      id: _asInt(json['id']),
      title: _asString(json['title']),
      lectures: lectureList is List
          ? lectureList
          .whereType<Map>()
          .map(
            (item) => Lecture.fromJson(
          Map<String, dynamic>.from(item),
        ),
      )
          .toList()
          : [],
    );
  }
}

class Lecture {
  final int? id;
  final String? title;
  final String? description;

  final String? videoUrl;
  final String? thumbnailUrl;
  final String? lectureType;

  final int? recordingId;
  final String? egressId;
  final String? roomName;

  final String? recordingUrl;
  final String? hlsLiveUrl;
  final String? hlsArchiveUrl;
  final String? pdfUrl;

  final String? recordingStatus;

  final int? duration;
  final bool? completed;
  final int? watchedSeconds;

  Lecture({
    this.id,
    this.title,
    this.description,
    this.videoUrl,
    this.thumbnailUrl,
    this.lectureType,
    this.recordingId,
    this.egressId,
    this.roomName,
    this.recordingUrl,
    this.hlsLiveUrl,
    this.hlsArchiveUrl,
    this.pdfUrl,
    this.recordingStatus,
    this.duration,
    this.completed,
    this.watchedSeconds,
  });

  factory Lecture.fromJson(Map<String, dynamic> json) {
    return Lecture(
      id: _asInt(json['id']),
      title: _asNullableString(json['title']),
      description: _asNullableString(json['description']),

      videoUrl: _asNullableString(json['video_url']),
      thumbnailUrl: _asNullableString(json['thumbnail_url']),
      lectureType: _asNullableString(json['lecture_type']),

      recordingId: json['recording_id'] == null
          ? null
          : _asInt(json['recording_id']),

      egressId: _asNullableString(json['egress_id']),
      roomName: _asNullableString(json['room_name']),

      recordingUrl: _asNullableString(json['recording_url']),
      hlsLiveUrl: _asNullableString(json['hls_live_url']),
      hlsArchiveUrl: _asNullableString(json['hls_archive_url']),
      pdfUrl: _asNullableString(json['pdf_url']),

      recordingStatus: _asNullableString(json['recording_status']),

      duration: _asInt(json['duration']),
      completed: _asBool(json['completed']),
      watchedSeconds: _asInt(json['watched_seconds']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'video_url': videoUrl,
      'thumbnail_url': thumbnailUrl,
      'lecture_type': lectureType,
      'recording_id': recordingId,
      'egress_id': egressId,
      'room_name': roomName,
      'recording_url': recordingUrl,
      'hls_live_url': hlsLiveUrl,
      'hls_archive_url': hlsArchiveUrl,
      'pdf_url': pdfUrl,
      'recording_status': recordingStatus,
      'duration': duration,
      'completed': completed,
      'watched_seconds': watchedSeconds,
    };
  }
}

/* ---------------- JSON HELPERS ---------------- */

Map<String, dynamic> _asMap(dynamic value) {
  if (value is Map) {
    return Map<String, dynamic>.from(value);
  }
  return {};
}

String _asString(dynamic value) {
  return value?.toString() ?? '';
}

String? _asNullableString(dynamic value) {
  if (value == null) return null;

  final result = value.toString().trim();

  if (result.isEmpty || result.toLowerCase() == 'null') {
    return null;
  }

  return result;
}

int _asInt(dynamic value, {int fallback = 0}) {
  if (value == null) return fallback;

  if (value is int) return value;

  if (value is num) return value.toInt();

  return int.tryParse(value.toString()) ?? fallback;
}

double _asDouble(dynamic value) {
  if (value == null) return 0;

  if (value is num) return value.toDouble();

  return double.tryParse(value.toString()) ?? 0;
}

bool _asBool(dynamic value) {
  if (value == null) return false;

  if (value is bool) return value;

  if (value is num) return value != 0;

  final text = value.toString().toLowerCase().trim();

  return text == '1' ||
      text == 'true' ||
      text == 'yes';
}