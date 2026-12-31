/// Unified course model for the three course API contracts:
/// - getlistcourse.php (catalogue)
/// - my_courselist.php (purchased courses)
/// - course_details.php (course details)
///
/// Fields are nullable where an endpoint does not provide them. This avoids
/// inventing values when the same course is returned by different endpoints.
class CourseMaster {
  final int id;
  final String title;
  final String? category;
  final String? shortDescription;
  final String? description;
  final String? teacherName;
  final double? price;
  final int? durationDays;
  final String? image;
  final String? status;
  final String? createdAt;
  final String? lastUpdated;
  final String? reviewStart;
  final String? metaTitle;
  final String? metaKeywords;
  final String? metaDescription;
  final String? canonicalUrl;
  final String? metaRobots;

  // Purchase and access fields (my_courselist.php / course_details.php).
  final String? purchaseStatus;
  final String? purchasedAt;
  final String? startAt;
  final String? expiresAt;
  final bool? enrolled;
  final bool? expired;
  final int? remainingDays;
  final int? remainingSeconds;

  // Optional progress / instructor metadata.
  final int? completionPercentage;
  final int? completedLectures;
  final int? totalLectures;
  final String? batchName;

  // Nested content (my_courselist.php / course_details.php).
  final List<CourseMasterSection> sections;

  const CourseMaster({
    required this.id,
    required this.title,
    this.category,
    this.shortDescription,
    this.description,
    this.teacherName,
    this.price,
    this.durationDays,
    this.image,
    this.status,
    this.createdAt,
    this.lastUpdated,
    this.reviewStart,
    this.metaTitle,
    this.metaKeywords,
    this.metaDescription,
    this.canonicalUrl,
    this.metaRobots,
    this.purchaseStatus,
    this.purchasedAt,
    this.startAt,
    this.expiresAt,
    this.enrolled,
    this.expired,
    this.remainingDays,
    this.remainingSeconds,
    this.completionPercentage,
    this.completedLectures,
    this.totalLectures,
    this.batchName,
    this.sections = const [],
  });

  /// Parses one item from getlistcourse.php.
  factory CourseMaster.fromCatalogJson(Map<String, dynamic> json) =>
      CourseMaster.fromJson(json);

  /// Parses one item from my_courselist.php.
  factory CourseMaster.fromMyCourseJson(Map<String, dynamic> json) =>
      CourseMaster.fromJson(json);

  /// Parses the nested "course" object from course_details.php.
  factory CourseMaster.fromDetailsResponse(Map<String, dynamic> json) {
    final course = _map(json['course']);
    return CourseMaster.fromJson(course);
  }

  /// Shared parser accepts the exact keys returned by all three endpoints.
  factory CourseMaster.fromJson(Map<String, dynamic> json) {
    final rawSections = json['sections'];
    return CourseMaster(
      id: _int(json['id'] ?? json['course_id']),
      title: _string(json['title'] ?? json['course_title'] ?? json['name']),
      category: _nullable(json['category'] ?? json['course_category']),
      shortDescription: _nullable(
        json['short_description'] ?? json['shortDescription'],
      ),
      // Catalog uses full_description; the two enrollment endpoints use
      // description for the same Admin-authored HTML content.
      description: _nullable(
        json['full_description'] ??
            json['fullDescription'] ??
            json['description'],
      ),
      teacherName: _nullable(
        json['teacher_name'] ?? json['instructor'] ?? json['teacherName'],
      ),
      price: _doubleOrNull(json['price'] ?? json['course_price']),
      durationDays: _intOrNull(json['duration_days'] ?? json['durationDays']),
      image: _nullable(
        json['image'] ?? json['thumbnail'] ?? json['image_url'] ??
            json['course_image'],
      ),
      status: _nullable(json['status']),
      createdAt: _nullable(json['created_at'] ?? json['createdAt']),
      lastUpdated: _nullable(json['last_updated'] ?? json['lastUpdated']),
      reviewStart: _nullable(json['review_start'] ?? json['reviewStart']),
      metaTitle: _nullable(json['meta_title']),
      metaKeywords: _nullable(json['meta_keywords']),
      metaDescription: _nullable(json['meta_description']),
      canonicalUrl: _nullable(json['canonical_url']),
      metaRobots: _nullable(json['meta_robots']),
      purchaseStatus: _nullable(json['purchase_status'] ?? json['payment_status']),
      purchasedAt: _nullable(json['purchased_at'] ?? json['purchase_date']),
      startAt: _nullable(json['start_at'] ?? json['startAt']),
      expiresAt: _nullable(json['expires_at'] ?? json['expiresAt']),
      enrolled: _boolOrNull(json['enrolled'] ?? json['is_enrolled']),
      expired: _boolOrNull(json['expired']),
      remainingDays: _intOrNull(json['remaining_days']),
      remainingSeconds: _intOrNull(json['remaining_seconds']),
      completionPercentage: _intOrNull(
        json['completion_percentage'] ?? json['progress_percentage'] ??
            json['progress'],
      ),
      completedLectures: _intOrNull(json['completed_lectures']),
      totalLectures: _intOrNull(json['total_lectures']),
      batchName: _nullable(json['batch_name'] ?? json['batch']),
      sections: rawSections is List
          ? rawSections
              .whereType<Map>()
              .map((item) => CourseMasterSection.fromJson(
                    Map<String, dynamic>.from(item),
                  ))
              .toList(growable: false)
          : const [],
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'category': category,
        'short_description': shortDescription,
        'description': description,
        'teacher_name': teacherName,
        'price': price,
        'duration_days': durationDays,
        'image': image,
        'status': status,
        'created_at': createdAt,
        'last_updated': lastUpdated,
        'review_start': reviewStart,
        'meta_title': metaTitle,
        'meta_keywords': metaKeywords,
        'meta_description': metaDescription,
        'canonical_url': canonicalUrl,
        'meta_robots': metaRobots,
        'purchase_status': purchaseStatus,
        'purchased_at': purchasedAt,
        'start_at': startAt,
        'expires_at': expiresAt,
        'enrolled': enrolled,
        'expired': expired,
        'remaining_days': remainingDays,
        'remaining_seconds': remainingSeconds,
        'completion_percentage': completionPercentage,
        'completed_lectures': completedLectures,
        'total_lectures': totalLectures,
        'batch_name': batchName,
        'sections': sections.map((section) => section.toJson()).toList(),
      };

  static List<CourseMaster> catalogFromResponse(dynamic json) {
    dynamic list = json;
    if (json is Map) {
      for (final key in const ['courses', 'data', 'result', 'items']) {
        if (json[key] is List) {
          list = json[key];
          break;
        }
      }
    }
    if (list is! List) return const [];
    return list.whereType<Map>().map((item) =>
        CourseMaster.fromCatalogJson(Map<String, dynamic>.from(item))).toList();
  }

  static List<CourseMaster> myCoursesFromResponse(Map<String, dynamic> json) {
    final list = json['courses'];
    if (list is! List) return const [];
    return list.whereType<Map>().map((item) =>
        CourseMaster.fromMyCourseJson(Map<String, dynamic>.from(item))).toList();
  }
}

class CourseMasterSection {
  final int id;
  final String title;
  final List<CourseMasterLecture> lectures;

  const CourseMasterSection({
    required this.id,
    required this.title,
    this.lectures = const [],
  });

  factory CourseMasterSection.fromJson(Map<String, dynamic> json) {
    final rawLectures = json['lectures'];
    return CourseMasterSection(
      id: _int(json['id'] ?? json['section_id']),
      title: _string(json['title'] ?? json['name']),
      lectures: rawLectures is List
          ? rawLectures
              .whereType<Map>()
              .map((item) => CourseMasterLecture.fromJson(
                    Map<String, dynamic>.from(item),
                  ))
              .toList(growable: false)
          : const [],
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'lectures': lectures.map((lecture) => lecture.toJson()).toList(),
      };
}

class CourseMasterLecture {
  final int id;
  final int? sectionId;
  final String? title;
  final String? description;
  final String? lectureType;
  final String? videoUrl;
  final String? thumbnailUrl;
  final String? pdfUrl;
  final String? recordingStatus;
  final int? recordingId;
  final String? egressId;
  final String? roomName;
  final String? recordingUrl;
  final String? objectKey;
  final String? hlsLiveUrl;
  final String? hlsArchiveUrl;
  final String? startedAt;
  final String? endedAt;
  final int? duration;
  final int? lectureDuration;
  final int? durationSeconds;
  final int? fileSizeBytes;
  final bool? completed;
  final int? watchedSeconds;

  const CourseMasterLecture({
    required this.id,
    this.sectionId,
    this.title,
    this.description,
    this.lectureType,
    this.videoUrl,
    this.thumbnailUrl,
    this.pdfUrl,
    this.recordingStatus,
    this.recordingId,
    this.egressId,
    this.roomName,
    this.recordingUrl,
    this.objectKey,
    this.hlsLiveUrl,
    this.hlsArchiveUrl,
    this.startedAt,
    this.endedAt,
    this.duration,
    this.lectureDuration,
    this.durationSeconds,
    this.fileSizeBytes,
    this.completed,
    this.watchedSeconds,
  });

  factory CourseMasterLecture.fromJson(Map<String, dynamic> json) =>
      CourseMasterLecture(
        id: _int(json['id'] ?? json['lecture_id']),
        sectionId: _intOrNull(json['section_id']),
        title: _nullable(json['title']),
        description: _nullable(json['description']),
        lectureType: _nullable(json['lecture_type']),
        videoUrl: _nullable(json['video_url']),
        thumbnailUrl: _nullable(json['thumbnail_url']),
        pdfUrl: _nullable(json['pdf_url']),
        recordingStatus: _nullable(
          json['recording_status'] ?? json['lecture_recording_status'],
        ),
        recordingId: _intOrNull(json['recording_id']),
        egressId: _nullable(json['egress_id'] ?? json['lecture_egress_id']),
        roomName: _nullable(json['room_name']),
        recordingUrl: _nullable(json['recording_url']),
        objectKey: _nullable(json['object_key']),
        hlsLiveUrl: _nullable(json['hls_live_url']),
        hlsArchiveUrl: _nullable(json['hls_archive_url']),
        startedAt: _nullable(json['started_at']),
        endedAt: _nullable(json['ended_at']),
        duration: _intOrNull(json['duration']),
        lectureDuration: _intOrNull(json['lecture_duration']),
        durationSeconds: _intOrNull(json['duration_seconds']),
        fileSizeBytes: _intOrNull(json['file_size_bytes']),
        completed: _boolOrNull(json['completed']),
        watchedSeconds: _intOrNull(json['watched_seconds']),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'section_id': sectionId,
        'title': title,
        'description': description,
        'lecture_type': lectureType,
        'video_url': videoUrl,
        'thumbnail_url': thumbnailUrl,
        'pdf_url': pdfUrl,
        'recording_status': recordingStatus,
        'recording_id': recordingId,
        'egress_id': egressId,
        'room_name': roomName,
        'recording_url': recordingUrl,
        'object_key': objectKey,
        'hls_live_url': hlsLiveUrl,
        'hls_archive_url': hlsArchiveUrl,
        'started_at': startedAt,
        'ended_at': endedAt,
        'duration': duration,
        'lecture_duration': lectureDuration,
        'duration_seconds': durationSeconds,
        'file_size_bytes': fileSizeBytes,
        'completed': completed,
        'watched_seconds': watchedSeconds,
      };
}

Map<String, dynamic> _map(dynamic value) =>
    value is Map ? Map<String, dynamic>.from(value) : <String, dynamic>{};

String _string(dynamic value) => value?.toString() ?? '';

String? _nullable(dynamic value) {
  if (value == null) return null;
  final valueString = value.toString().trim();
  if (valueString.isEmpty || valueString.toLowerCase() == 'null') return null;
  return valueString;
}

int _int(dynamic value) => _intOrNull(value) ?? 0;

int? _intOrNull(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '');
}

double? _doubleOrNull(dynamic value) {
  if (value is num) return value.toDouble();
  return double.tryParse(value?.toString() ?? '');
}

bool? _boolOrNull(dynamic value) {
  if (value is bool) return value;
  if (value is num) return value != 0;
  final normalized = value?.toString().trim().toLowerCase();
  if (normalized == '1' || normalized == 'true' || normalized == 'yes') {
    return true;
  }
  if (normalized == '0' || normalized == 'false' || normalized == 'no') {
    return false;
  }
  return null;
}
