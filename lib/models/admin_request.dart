enum RequestType {
  newRegistration,
  profileUpdate,
}

enum RequestStatus {
  pending,
  approved,
  rejected,
}

class AdminRequest {
  final String id;
  final String doctorId;
  final String doctorName;
  final String specialty;
  final String clinicName;
  final String address;
  final String phone;
  final String whatsapp;
  final String email;
  final String syndicateLicenseNumber;
  final String? syndicateCardImage;
  final String workingHours;
  final RequestType type;
  RequestStatus status;
  final DateTime submissionDate;
  final String timeAgo;

  AdminRequest({
    required this.id,
    required this.doctorId,
    required this.doctorName,
    required this.specialty,
    required this.clinicName,
    required this.address,
    required this.phone,
    required this.whatsapp,
    required this.email,
    required this.syndicateLicenseNumber,
    this.syndicateCardImage,
    required this.workingHours,
    this.type = RequestType.newRegistration,
    this.status = RequestStatus.pending,
    required this.submissionDate,
    required this.timeAgo,
  });

  static RequestType _parseType(dynamic raw) {
    return raw?.toString() == 'profile_update'
        ? RequestType.profileUpdate
        : RequestType.newRegistration;
  }

  static RequestStatus _parseStatus(dynamic raw) {
    switch (raw?.toString()) {
      case 'approved':
        return RequestStatus.approved;
      case 'rejected':
        return RequestStatus.rejected;
      case 'pending':
      default:
        return RequestStatus.pending;
    }
  }

  static String _formatTimeAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return 'الآن';
    if (diff.inHours < 1) return 'منذ ${diff.inMinutes} دقيقة';
    if (diff.inHours < 24) return 'منذ ${diff.inHours} ساعة';
    if (diff.inDays == 1) return 'أمس';
    return 'منذ ${diff.inDays} أيام';
  }

  factory AdminRequest.fromJson(Map<String, dynamic> json) {
    final parsedDate = DateTime.tryParse('${json['submission_date']}') ??
        DateTime.now();
    return AdminRequest(
      id: (json['id'] ?? '').toString(),
      doctorId: (json['doctor_id'] ?? '').toString(),
      doctorName: (json['doctor_name'] ?? '').toString(),
      specialty: (json['specialty'] ?? '').toString(),
      clinicName: (json['clinic_name'] ?? '').toString(),
      address: (json['address'] ?? '').toString(),
      phone: (json['phone'] ?? '').toString(),
      whatsapp: (json['whatsapp'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      syndicateLicenseNumber:
          (json['syndicate_license_number'] ?? '').toString(),
      syndicateCardImage: json['syndicate_card_image']?.toString(),
      workingHours: (json['working_hours'] ?? '').toString(),
      type: _parseType(json['type']),
      status: _parseStatus(json['status']),
      submissionDate: parsedDate,
      timeAgo: (json['time_ago'] as String?) ?? _formatTimeAgo(parsedDate),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'doctor_id': doctorId,
      'doctor_name': doctorName,
      'specialty': specialty,
      'clinic_name': clinicName,
      'address': address,
      'phone': phone,
      'whatsapp': whatsapp,
      'email': email,
      'syndicate_license_number': syndicateLicenseNumber,
      'syndicate_card_image': syndicateCardImage,
      'working_hours': workingHours,
      'type': type == RequestType.profileUpdate
          ? 'profile_update'
          : 'new_registration',
      'status': status.name,
      'submission_date': submissionDate.toIso8601String(),
    };
  }
}
