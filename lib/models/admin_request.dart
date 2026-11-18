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
}
