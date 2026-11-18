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
}
