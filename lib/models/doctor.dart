enum DoctorStatus {
  pending,
  approved,
  rejected,
}

class Doctor {
  final String id;
  String name;
  String title;
  String specialty;
  String clinicName;
  String address;
  String area;
  String phone;
  String whatsapp;
  String? landline;
  String photoUrl;
  double rating;
  int reviewsCount;
  bool isOpenNow;
  String workingHoursMorning;
  String workingHoursEvening;
  String workingDays;
  String syndicateLicenseNumber;
  DoctorStatus status;
  bool isVerified;
  bool isVacation;
  bool sensitiveUpdatePending;
  int profileViews;
  int directCalls;
  int whatsappChats;
  String bio;
  String? syndicateCardImage;
  String email;
  String? pendingAddressUpdate;

  Doctor({
    required this.id,
    required this.name,
    required this.title,
    required this.specialty,
    required this.clinicName,
    required this.address,
    required this.area,
    required this.phone,
    required this.whatsapp,
    this.landline,
    required this.photoUrl,
    this.rating = 4.8,
    this.reviewsCount = 45,
    this.isOpenNow = true,
    this.workingHoursMorning = "من 10:00 ص حتى 02:00 م",
    this.workingHoursEvening = "من 05:00 م حتى 10:00 م",
    this.workingDays = "السبت - الخميس",
    required this.syndicateLicenseNumber,
    this.status = DoctorStatus.approved,
    this.isVerified = true,
    this.isVacation = false,
    this.sensitiveUpdatePending = false,
    this.profileViews = 850,
    this.directCalls = 180,
    this.whatsappChats = 95,
    this.bio = "استشاري متخصص ومعتمد من نقابة أطباء مصر وأسوان، يقدم خدمات الرعاية الشاملة بأعلى معايير الجودة الطبية.",
    this.syndicateCardImage,
    required this.email,
    this.pendingAddressUpdate,
  });

  Doctor copyWith({
    String? id,
    String? name,
    String? title,
    String? specialty,
    String? clinicName,
    String? address,
    String? area,
    String? phone,
    String? whatsapp,
    String? landline,
    String? photoUrl,
    double? rating,
    int? reviewsCount,
    bool? isOpenNow,
    String? workingHoursMorning,
    String? workingHoursEvening,
    String? workingDays,
    String? syndicateLicenseNumber,
    DoctorStatus? status,
    bool? isVerified,
    bool? isVacation,
    bool? sensitiveUpdatePending,
    int? profileViews,
    int? directCalls,
    int? whatsappChats,
    String? bio,
    String? syndicateCardImage,
    String? email,
    String? pendingAddressUpdate,
  }) {
    return Doctor(
      id: id ?? this.id,
      name: name ?? this.name,
      title: title ?? this.title,
      specialty: specialty ?? this.specialty,
      clinicName: clinicName ?? this.clinicName,
      address: address ?? this.address,
      area: area ?? this.area,
      phone: phone ?? this.phone,
      whatsapp: whatsapp ?? this.whatsapp,
      landline: landline ?? this.landline,
      photoUrl: photoUrl ?? this.photoUrl,
      rating: rating ?? this.rating,
      reviewsCount: reviewsCount ?? this.reviewsCount,
      isOpenNow: isOpenNow ?? this.isOpenNow,
      workingHoursMorning: workingHoursMorning ?? this.workingHoursMorning,
      workingHoursEvening: workingHoursEvening ?? this.workingHoursEvening,
      workingDays: workingDays ?? this.workingDays,
      syndicateLicenseNumber: syndicateLicenseNumber ?? this.syndicateLicenseNumber,
      status: status ?? this.status,
      isVerified: isVerified ?? this.isVerified,
      isVacation: isVacation ?? this.isVacation,
      sensitiveUpdatePending: sensitiveUpdatePending ?? this.sensitiveUpdatePending,
      profileViews: profileViews ?? this.profileViews,
      directCalls: directCalls ?? this.directCalls,
      whatsappChats: whatsappChats ?? this.whatsappChats,
      bio: bio ?? this.bio,
      syndicateCardImage: syndicateCardImage ?? this.syndicateCardImage,
      email: email ?? this.email,
      pendingAddressUpdate: pendingAddressUpdate ?? this.pendingAddressUpdate,
    );
  }

  static DoctorStatus _parseStatus(dynamic raw) {
    switch (raw?.toString()) {
      case 'pending':
        return DoctorStatus.pending;
      case 'rejected':
        return DoctorStatus.rejected;
      case 'approved':
      default:
        return DoctorStatus.approved;
    }
  }

  factory Doctor.fromJson(Map<String, dynamic> json) {
    return Doctor(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      specialty: (json['specialty'] ?? '').toString(),
      clinicName: (json['clinic_name'] ?? '').toString(),
      address: (json['address'] ?? '').toString(),
      area: (json['area'] ?? 'أسوان').toString(),
      phone: (json['phone'] ?? '').toString(),
      whatsapp: (json['whatsapp'] ?? '').toString(),
      landline: json['landline']?.toString(),
      photoUrl: (json['photo_url'] ?? '').toString(),
      rating: (json['rating'] is num)
          ? (json['rating'] as num).toDouble()
          : double.tryParse('${json['rating']}') ?? 4.8,
      reviewsCount: (json['reviews_count'] as num?)?.toInt() ?? 0,
      isOpenNow: json['is_open_now'] as bool? ?? true,
      workingHoursMorning:
          (json['working_hours_morning'] ?? 'من 10:00 ص حتى 02:00 م').toString(),
      workingHoursEvening:
          (json['working_hours_evening'] ?? 'من 05:00 م حتى 10:00 م').toString(),
      workingDays: (json['working_days'] ?? 'السبت - الخميس').toString(),
      syndicateLicenseNumber:
          (json['syndicate_license_number'] ?? '').toString(),
      status: _parseStatus(json['status']),
      isVerified: json['is_verified'] as bool? ?? false,
      isVacation: json['is_vacation'] as bool? ?? false,
      sensitiveUpdatePending: json['sensitive_update_pending'] as bool? ?? false,
      profileViews: (json['profile_views'] as num?)?.toInt() ?? 0,
      directCalls: (json['direct_calls'] as num?)?.toInt() ?? 0,
      whatsappChats: (json['whatsapp_chats'] as num?)?.toInt() ?? 0,
      bio: (json['bio'] ?? '').toString(),
      syndicateCardImage: json['syndicate_card_image']?.toString(),
      email: (json['email'] ?? '').toString(),
      pendingAddressUpdate: json['pending_address_update']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'title': title,
      'specialty': specialty,
      'clinic_name': clinicName,
      'address': address,
      'area': area,
      'phone': phone,
      'whatsapp': whatsapp,
      'landline': landline,
      'photo_url': photoUrl,
      'rating': rating,
      'reviews_count': reviewsCount,
      'is_open_now': isOpenNow,
      'working_hours_morning': workingHoursMorning,
      'working_hours_evening': workingHoursEvening,
      'working_days': workingDays,
      'syndicate_license_number': syndicateLicenseNumber,
      'status': status.name,
      'is_verified': isVerified,
      'is_vacation': isVacation,
      'sensitive_update_pending': sensitiveUpdatePending,
      'profile_views': profileViews,
      'direct_calls': directCalls,
      'whatsapp_chats': whatsappChats,
      'bio': bio,
      'syndicate_card_image': syndicateCardImage,
      'email': email,
      'pending_address_update': pendingAddressUpdate,
    };
  }
}
