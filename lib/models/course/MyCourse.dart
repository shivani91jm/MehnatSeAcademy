class MyCourse {
  bool? success;
  int? userId;
  int? totalCourses;
  List<PurchaseCourses>? courses;

  MyCourse({this.success, this.userId, this.totalCourses, this.courses});

  MyCourse.fromJson(Map<String, dynamic> json) {
    success = json['success'];
    userId = _asInt(json['user_id']);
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

int? _asInt(dynamic value) =>
    value is num ? value.toInt() : int.tryParse(value?.toString() ?? '');

bool? _asBool(dynamic value) {
  if (value is bool) return value;
  if (value is num) return value == 1;
  final normalized = value?.toString().trim().toLowerCase();
  if (normalized == '1' || normalized == 'true' || normalized == 'yes') {
    return true;
  }
  if (normalized == '0' || normalized == 'false' || normalized == 'no') {
    return false;
  }
  return null;
}

String _normalizedStatus(String? value) =>
    (value ?? '').trim().toLowerCase().replaceAll(RegExp(r'[\s-]+'), '_');

class PurchaseCourses {
  int? id;
  String? title;
  String? description;
  String? image;
  int? price;
  String? purchaseStatus;
  String? paymentStatus;
  String? enrollmentStatus;
  bool? isPurchased;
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
        this.paymentStatus,
        this.enrollmentStatus,
        this.isPurchased,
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
    id = _asInt(json['id'] ?? json['course_id']);
    title = json['title']?.toString();
    description = json['description']?.toString();
    image = json['image']?.toString();
    price = _asInt(json['price']);
    purchaseStatus = (json['purchase_status'] ?? json['purchaseStatus'])?.toString();
    paymentStatus = (json['payment_status'] ?? json['paymentStatus'])?.toString();
    enrollmentStatus = (json['enrollment_status'] ?? json['enrollmentStatus'])?.toString();
    isPurchased = _asBool(json['is_purchased'] ?? json['isPurchased']);
    purchasedAt = (json['purchased_at'] ?? json['purchase_date'])?.toString();
    startAt = (json['start_at'] ?? json['startAt'])?.toString();
    expiresAt = (json['expires_at'] ?? json['expiresAt'])?.toString();
    enrolled = _asBool(json['enrolled'] ?? json['is_enrolled']);
    expired = _asBool(json['expired']);
    remainingDays = _asInt(json['remaining_days']);
    remainingSeconds = _asInt(json['remaining_seconds']);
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
    data['payment_status'] = this.paymentStatus;
    data['enrollment_status'] = this.enrollmentStatus;
    data['is_purchased'] = this.isPurchased;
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

  /// True only when the purchases API explicitly confirms payment or an
  /// active enrollment. Cart/catalog rows do not satisfy this allow-list.
  bool get isVerifiedPurchase {
    final payment = _normalizedStatus(paymentStatus);
    final enrollment = _normalizedStatus(enrollmentStatus);
    final purchase = _normalizedStatus(purchaseStatus);
    const rejectedStatuses = {
      'pending',
      'failed',
      'unpaid',
      'in_cart',
      'cancelled',
      'canceled',
      'refunded',
      'created',
      'initiated',
    };
    if (isPurchased == false ||
        rejectedStatuses.contains(payment) ||
        rejectedStatuses.contains(enrollment) ||
        rejectedStatuses.contains(purchase)) {
      return false;
    }
    if (isPurchased == true) return true;

    const paidStatuses = {
      'paid',
      'completed',
      'active',
      'success',
      'captured',
    };
    const enrollmentStatuses = {
      'active',
      'enrolled',
      'completed',
      'verified',
      'purchased',
      'expired',
      'success',
      'captured',
    };
    return paidStatuses.contains(payment) ||
        enrollmentStatuses.contains(enrollment) ||
        enrollmentStatuses.contains(purchase);
  }

  /// Only explicit successful payment/enrollment states qualify. A catalog
  /// status such as "active" is deliberately not used as purchase evidence.
  bool get isVerifiedPurchase {
    final payment = _normalizedStatus(paymentStatus);
    final enrollment = _normalizedStatus(enrollmentStatus);
    final purchase = _normalizedStatus(purchaseStatus);
    const rejectedStatuses = {
      'pending',
      'failed',
      'unpaid',
      'in_cart',
      'cancelled',
      'canceled',
      'refunded',
      'created',
      'initiated',
    };
    if (isPurchased == false ||
        rejectedStatuses.contains(payment) ||
        rejectedStatuses.contains(enrollment) ||
        rejectedStatuses.contains(purchase)) {
      return false;
    }
    if (isPurchased == true) return true;

    const paidStatuses = {
      'paid',
      'completed',
      'active',
      'success',
      'captured',
    };
    const enrollmentStatuses = {
      'active',
      'enrolled',
      'completed',
      'verified',
      'purchased',
      'expired',
      'success',
      'captured',
    };
    return paidStatuses.contains(payment) ||
        enrollmentStatuses.contains(enrollment) ||
        enrollmentStatuses.contains(purchase) ||
        enrolled == true;
  }

}