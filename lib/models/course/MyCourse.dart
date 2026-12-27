class MyCourse {
  bool? success;
  int? userId;
  int? totalCourses;
  List<PurchaseCourses>? courses;

  MyCourse({this.success, this.userId, this.totalCourses, this.courses});

  MyCourse.fromJson(Map<String, dynamic> json) {
    success = json['success'];
    userId = json['user_id'];
    totalCourses = json['total_courses'];
    if (json['courses'] != null) {
      courses = <PurchaseCourses>[];
      json['courses'].forEach((v) {
        courses!.add(new PurchaseCourses.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['success'] = this.success;
    data['user_id'] = this.userId;
    data['total_courses'] = this.totalCourses;
    if (this.courses != null) {
      data['courses'] = this.courses!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

int? _asInt(dynamic value) => value is num ? value.toInt() : int.tryParse(value?.toString() ?? '');

class PurchaseCourses {
  int? id;
  String? title;
  String? description;
  String? image;
  int? price;
  String? purchaseStatus;
  String? purchasedAt;
  String? startAt;
  String? expiresAt;
  bool? enrolled;
  bool? expired;
  int? remainingDays;
  int? remainingSeconds;
  int? completionPercentage;
  String? teacherName;
  String? batchName;
  int? completedLectures;
  int? totalLectures;


  PurchaseCourses(
      {this.id,
        this.title,
        this.description,
        this.image,
        this.price,
        this.purchaseStatus,
        this.purchasedAt,
        this.startAt,
        this.expiresAt,
        this.enrolled,
        this.expired,
        this.remainingDays,
        this.remainingSeconds,
        this.completionPercentage,
        this.teacherName,
        this.batchName,
        this.completedLectures,
        this.totalLectures,
      });

  PurchaseCourses.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    title = json['title'];
    description = json['description'];
    image = json['image'];
    price = json['price'];
    purchaseStatus = json['purchase_status'];
    purchasedAt = json['purchased_at'];
    startAt = json['start_at'];
    expiresAt = json['expires_at'];
    enrolled = json['enrolled'];
    expired = json['expired'];
    remainingDays = json['remaining_days'];
    remainingSeconds = json['remaining_seconds'];
    final rawProgress = json['completion_percentage'] ??
        json['progress_percentage'] ??
        json['progress'];
    completionPercentage = rawProgress is num
        ? rawProgress.round()
        : int.tryParse(rawProgress?.toString() ?? '');
    teacherName = (json['teacher_name'] ??
            json['instructor_name'] ??
            json['teacher'])
        ?.toString();
    batchName = (json['batch_name'] ?? json['batch'])?.toString();
    completedLectures = _asInt(json['completed_lectures']);
    totalLectures = _asInt(json['total_lectures']);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['title'] = this.title;
    data['description'] = this.description;
    data['image'] = this.image;
    data['price'] = this.price;
    data['purchase_status'] = this.purchaseStatus;
    data['purchased_at'] = this.purchasedAt;
    data['start_at'] = this.startAt;
    data['expires_at'] = this.expiresAt;
    data['enrolled'] = this.enrolled;
    data['expired'] = this.expired;
    data['remaining_days'] = this.remainingDays;
    data['remaining_seconds'] = this.remainingSeconds;
    data['completion_percentage'] = this.completionPercentage;
    data['teacher_name'] = this.teacherName;
    data['batch_name'] = this.batchName;
    data['completed_lectures'] = this.completedLectures;
    data['total_lectures'] = this.totalLectures;

    return data;
  }
}