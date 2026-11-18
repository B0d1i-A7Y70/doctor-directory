import 'package:flutter/material.dart';
import '../models/doctor.dart';
import '../models/specialty.dart';
import '../models/admin_request.dart';

class DirectoryRepository extends ChangeNotifier {
  // Specialties list
  final List<Specialty> _specialties = [
    const Specialty(id: 'all', name: 'الكل', iconEmoji: '✨'),
    const Specialty(id: 'pediatrics', name: 'أطفال', iconEmoji: '👶'),
    const Specialty(id: 'internal', name: 'باطنة', iconEmoji: '🩺'),
    const Specialty(id: 'dermatology', name: 'جلدية', iconEmoji: '✨'),
    const Specialty(id: 'orthopedics', name: 'عظام', iconEmoji: '🦴'),
    const Specialty(id: 'cardiology', name: 'قلب', iconEmoji: '❤️'),
    const Specialty(id: 'ophthalmology', name: 'عيون', iconEmoji: '👁️'),
    const Specialty(id: 'dentistry', name: 'أسنان', iconEmoji: '🦷'),
    const Specialty(id: 'gynecology', name: 'نساء وتوليد', iconEmoji: '🤰'),
    const Specialty(id: 'ent', name: 'أنف وأذن', iconEmoji: '👂'),
  ];

  // Aswan Areas
  final List<String> _areas = [
    'الكل',
    'شارع السادات',
    'كورنيش النيل',
    'ميدان المحطة',
    'شارع أطلس',
    'طريق الخزان',
    'كسر الحجر',
    'ميدان العقاد',
  ];

  // Doctors list (Approved ones shown in public directory)
  final List<Doctor> _doctors = [
    Doctor(
      id: 'doc_1',
      name: 'د. أحمد حسن',
      title: 'استشاري طب الأطفال وحديثي الولادة',
      specialty: 'أطفال',
      clinicName: 'عيادة السادات للأطفال',
      address: 'شارع السادات، بجوار التأمين الصحي، أسوان',
      area: 'شارع السادات',
      phone: '01145678910',
      whatsapp: '01145678910',
      landline: '0972345678',
      photoUrl: 'https://images.unsplash.com/photo-1622253692010-333f2da6031d?w=300&auto=format&fit=crop&q=80',
      rating: 4.9,
      reviewsCount: 120,
      isOpenNow: true,
      workingHoursMorning: 'من 10:00 ص حتى 02:00 م',
      workingHoursEvening: 'من 04:00 م حتى 10:00 م',
      workingDays: 'السبت - الخميس',
      syndicateLicenseNumber: '54982 / أسوان',
      status: DoctorStatus.approved,
      isVerified: true,
      profileViews: 1420,
      directCalls: 312,
      whatsappChats: 184,
      email: 'ahmed.hassan@aswanmed.com',
      bio: 'استشاري طب الأطفال وحديثي الولادة، خبرة أكثر من 15 عاماً في تشخيص وعلاج أمراض الأطفال ومتابعة النمو والتطور الحركي والذهني.',
    ),
    Doctor(
      id: 'doc_2',
      name: 'د. سارة عبد الرحمن',
      title: 'أخصائية الأمراض الباطنية والجهاز الهضمي',
      specialty: 'باطنة',
      clinicName: 'مجمع النيل الطبي',
      address: 'كورنيش النيل، برج الأطباء، أسوان',
      area: 'كورنيش النيل',
      phone: '01098765432',
      whatsapp: '01098765432',
      landline: '0972314567',
      photoUrl: 'https://images.unsplash.com/photo-1594824813589-3543b5936440?w=300&auto=format&fit=crop&q=80',
      rating: 4.8,
      reviewsCount: 88,
      isOpenNow: true,
      workingHoursMorning: 'من 11:00 ص حتى 03:00 م',
      workingHoursEvening: 'من 05:00 م حتى 11:00 م',
      workingDays: 'السبت - الأربعاء',
      syndicateLicenseNumber: '61230 / أسوان',
      status: DoctorStatus.approved,
      isVerified: true,
      profileViews: 980,
      directCalls: 215,
      whatsappChats: 130,
      email: 'sara.rahman@aswanmed.com',
      bio: 'علاج أمراض الجهاز الهضمي والكبد، علاج القولون العصبي وجرثومة المعدة، ومتابعة مرضى السكري وضغط الدم بأحدث البروتوكولات العلاجية.',
    ),
    Doctor(
      id: 'doc_3',
      name: 'د. محمود القناوي',
      title: 'استشاري الأمراض الجلدية والليزر',
      specialty: 'جلدية',
      clinicName: 'عيادات الشفا التخصصية',
      address: 'طريق الخزان، عمارة الأمل، أسوان',
      area: 'طريق الخزان',
      phone: '01234567890',
      whatsapp: '01234567890',
      landline: '0972389123',
      photoUrl: 'https://images.unsplash.com/photo-1537368910025-700350fe46c7?w=300&auto=format&fit=crop&q=80',
      rating: 4.7,
      reviewsCount: 64,
      isOpenNow: false,
      workingHoursMorning: 'مغلق صباحاً',
      workingHoursEvening: 'يفتح غداً 2 ظهراً (02:00 م - 09:00 م)',
      workingDays: 'السبت - الخميس',
      syndicateLicenseNumber: '48901 / أسوان',
      status: DoctorStatus.approved,
      isVerified: true,
      profileViews: 750,
      directCalls: 140,
      whatsappChats: 85,
      email: 'mahmoud.qenawy@aswanmed.com',
      bio: 'استشاري الأمراض الجلدية والتناسلية والليزر، علاج حب الشباب والصدفية وتساقط الشعر والعناية بالبشرة.',
    ),
    Doctor(
      id: 'doc_4',
      name: 'د. مينا إبراهيم',
      title: 'أخصائي طب وجراحة الأطفال',
      specialty: 'أطفال',
      clinicName: 'عيادة الأمل للأطفال',
      address: 'شارع أطلس، عمارة برج أسوان',
      area: 'شارع أطلس',
      phone: '01123498765',
      whatsapp: '01123498765',
      photoUrl: 'https://images.unsplash.com/photo-1612349317150-e413f6a5b16d?w=300&auto=format&fit=crop&q=80',
      rating: 4.9,
      reviewsCount: 95,
      isOpenNow: true,
      workingHoursMorning: 'من 09:30 ص حتى 01:30 م',
      workingHoursEvening: 'من 04:00 م حتى 09:00 م',
      workingDays: 'السبت - الخميس',
      syndicateLicenseNumber: '73412 / أسوان',
      status: DoctorStatus.approved,
      isVerified: true,
      profileViews: 1100,
      directCalls: 240,
      whatsappChats: 160,
      email: 'mina.ibrahim@aswanmed.com',
    ),
    Doctor(
      id: 'doc_5',
      name: 'د. فاطمة الزهراء علي',
      title: 'استشاري كلى وأطفال حديثي الولادة',
      specialty: 'أطفال',
      clinicName: 'مركز النيل التخصصي',
      address: 'طريق الكورنيش، ميدان المحطة، أسوان',
      area: 'ميدان المحطة',
      phone: '01011223344',
      whatsapp: '01011223344',
      photoUrl: 'https://images.unsplash.com/photo-1559839734-2b71ea197ec2?w=300&auto=format&fit=crop&q=80',
      rating: 4.8,
      reviewsCount: 72,
      isOpenNow: false,
      workingHoursMorning: 'مغلق صباحاً',
      workingHoursEvening: 'يفتح اليوم 6:00 مساءً',
      workingDays: 'السبت - الأربعاء',
      syndicateLicenseNumber: '58902 / أسوان',
      status: DoctorStatus.approved,
      isVerified: true,
      profileViews: 890,
      directCalls: 195,
      whatsappChats: 110,
      email: 'fatma.ali@aswanmed.com',
    ),
    Doctor(
      id: 'doc_6',
      name: 'د. مصطفى عبد السلام كمال الدين',
      title: 'استشاري أمراض القلب والقسطرة التداخلية',
      specialty: 'قلب',
      clinicName: 'عيادات النيل التخصصية لأمراض القلب والأوعية الدموية',
      address: 'أسوان، طريق الكورنيش، برج الأطباء والنيل سيتي، الدور الثالث',
      area: 'كورنيش النيل',
      phone: '01145678910',
      whatsapp: '01098765432',
      landline: '0972314567',
      photoUrl: 'https://images.unsplash.com/photo-1582750433449-648ed127bb54?w=300&auto=format&fit=crop&q=80',
      rating: 5.0,
      reviewsCount: 154,
      isOpenNow: true,
      workingHoursMorning: 'من 10:00 ص حتى 02:00 ظهراً',
      workingHoursEvening: 'من 06:00 م حتى 10:30 مساءً',
      workingDays: 'السبت - الخميس (يومياً عدا الجمعة)',
      syndicateLicenseNumber: '54982 / أسوان',
      status: DoctorStatus.approved,
      isVerified: true,
      profileViews: 1420,
      directCalls: 312,
      whatsappChats: 184,
      email: 'doctor@aswanmed.com',
      bio: 'استشاري أمراض القلب والأوعية الدموية والقسطرة التداخلية. حاصل على زمالة القلب المصرية وعضو الجمعية المصرية لأمراض القلب.',
    ),
    Doctor(
      id: 'doc_7',
      name: 'د. أحمد عبد الوهاب البدراني',
      title: 'استشاري جراحة العظام والمفاصل',
      specialty: 'عظام',
      clinicName: 'مجمع الأمل لجراحة العظام',
      address: 'أسوان، ميدان العقاد، مجمع الأمل، كشف العيادة بالدور الثاني',
      area: 'ميدان العقاد',
      phone: '01087654321',
      whatsapp: '01087654321',
      photoUrl: 'https://images.unsplash.com/photo-1622253692010-333f2da6031d?w=300&auto=format&fit=crop&q=80',
      rating: 4.9,
      reviewsCount: 130,
      isOpenNow: true,
      workingHoursMorning: 'من 11:00 ص حتى 02:00 م',
      workingHoursEvening: 'مفتوح الآن حتى 10:00 م',
      workingDays: 'السبت - الخميس',
      syndicateLicenseNumber: '39081 / أسوان',
      status: DoctorStatus.approved,
      isVerified: true,
      email: 'badrani@aswanmed.com',
    ),
  ];

  // Admin Pending Requests
  final List<AdminRequest> _adminRequests = [
    AdminRequest(
      id: 'req_1',
      doctorId: 'doc_pending_1',
      doctorName: 'د. كريم الأدفوي',
      specialty: 'باطنة وجهاز هضمي ومناظير',
      clinicName: 'عيادة النيل التخصصية',
      address: 'كورنيش النيل، أسوان',
      phone: '097-2345678',
      whatsapp: '01123456789',
      email: 'karim.edfawi@aswanmed.com',
      syndicateLicenseNumber: '84920 / نقابة أطباء مصر',
      workingHours: 'يومياً 5م - 10م',
      submissionDate: DateTime.now().subtract(const Duration(hours: 2)),
      timeAgo: 'منذ ساعتين',
      status: RequestStatus.pending,
    ),
    AdminRequest(
      id: 'req_2',
      doctorId: 'doc_pending_2',
      doctorName: 'د. مريم يوسف',
      specialty: 'استشاري طب وجراحة العيون',
      clinicName: 'مركز أسوان للعيون',
      address: 'ميدان المحطة، أسوان',
      phone: '01123498765',
      whatsapp: '01123498765',
      email: 'maryam.youssef@aswanmed.com',
      syndicateLicenseNumber: '79214 / نقابة أطباء مصر',
      workingHours: 'السبت - الأربعاء 4م',
      submissionDate: DateTime.now().subtract(const Duration(hours: 5)),
      timeAgo: 'اليوم',
      status: RequestStatus.pending,
    ),
    AdminRequest(
      id: 'req_3',
      doctorId: 'doc_pending_3',
      doctorName: 'د. ياسر منصور',
      specialty: 'أخصائي جراحة العظام والمفاصل',
      clinicName: 'عيادة السادات للعظام',
      address: 'شارع كسر الحجر، أسوان',
      phone: '01098765432',
      whatsapp: '01098765432',
      email: 'yasser.mansour@aswanmed.com',
      syndicateLicenseNumber: '68512 / نقابة أطباء مصر',
      workingHours: 'الأحد - الخميس 6م',
      submissionDate: DateTime.now().subtract(const Duration(days: 1)),
      timeAgo: 'أمس',
      status: RequestStatus.pending,
    ),
  ];

  // Getters
  List<Specialty> get specialties => List.unmodifiable(_specialties);
  List<String> get areas => List.unmodifiable(_areas);
  
  List<Doctor> get approvedDoctors =>
      _doctors.where((d) => d.status == DoctorStatus.approved).toList();

  List<AdminRequest> get pendingRequests =>
      _adminRequests.where((r) => r.status == RequestStatus.pending).toList();

  List<AdminRequest> get allRequests => List.unmodifiable(_adminRequests);

  int get approvedDoctorsCount => 128; // Display stats from design
  int get pendingCount => _adminRequests.where((r) => r.status == RequestStatus.pending).length;
  int get inactiveCount => 6;

  // Search and filter
  List<Doctor> searchDoctors({
    String query = '',
    String specialty = 'الكل',
    String area = 'الكل',
    bool onlyOpenNow = false,
  }) {
    return approvedDoctors.where((doc) {
      final matchesQuery = query.isEmpty ||
          doc.name.contains(query) ||
          doc.clinicName.contains(query) ||
          doc.specialty.contains(query) ||
          doc.address.contains(query);

      final matchesSpecialty = specialty == 'الكل' || doc.specialty == specialty;
      final matchesArea = area == 'الكل' || doc.area == area || doc.address.contains(area);
      final matchesOpen = !onlyOpenNow || doc.isOpenNow;

      return matchesQuery && matchesSpecialty && matchesArea && matchesOpen;
    }).toList();
  }

  // Doctor by ID
  Doctor? getDoctorById(String id) {
    try {
      return _doctors.firstWhere((d) => d.id == id);
    } catch (_) {
      return null;
    }
  }

  // Doctor Registration (adds to pending requests)
  void submitDoctorRegistration({
    required String name,
    required String specialty,
    required String clinicName,
    required String phone,
    required String whatsapp,
    required String address,
    required String email,
    required String password,
  }) {
    final newId = 'doc_${DateTime.now().millisecondsSinceEpoch}';
    final newDoctor = Doctor(
      id: newId,
      name: name,
      title: 'أخصائي $specialty',
      specialty: specialty,
      clinicName: clinicName,
      address: address,
      area: 'أسوان',
      phone: phone,
      whatsapp: whatsapp,
      photoUrl: 'https://images.unsplash.com/photo-1622253692010-333f2da6031d?w=300&auto=format&fit=crop&q=80',
      syndicateLicenseNumber: 'قيد الاعتماد / نقابة أطباء أسوان',
      status: DoctorStatus.pending,
      isVerified: false,
      email: email,
    );

    _doctors.add(newDoctor);

    final request = AdminRequest(
      id: 'req_${DateTime.now().millisecondsSinceEpoch}',
      doctorId: newId,
      doctorName: name,
      specialty: specialty,
      clinicName: clinicName,
      address: address,
      phone: phone,
      whatsapp: whatsapp,
      email: email,
      syndicateLicenseNumber: 'قيد المراجعة',
      workingHours: 'من 05:00 م حتى 10:00 م',
      submissionDate: DateTime.now(),
      timeAgo: 'الآن',
      status: RequestStatus.pending,
    );

    _adminRequests.insert(0, request);
    notifyListeners();
  }

  // Admin Actions
  void approveRequest(String requestId) {
    final index = _adminRequests.indexWhere((r) => r.id == requestId);
    if (index != -1) {
      final req = _adminRequests[index];
      req.status = RequestStatus.approved;

      final docIndex = _doctors.indexWhere((d) => d.id == req.doctorId);
      if (docIndex != -1) {
        _doctors[docIndex].status = DoctorStatus.approved;
        _doctors[docIndex].isVerified = true;
      } else {
        // If doctor was added as new registration
        _doctors.add(
          Doctor(
            id: req.doctorId,
            name: req.doctorName,
            title: req.specialty,
            specialty: req.specialty,
            clinicName: req.clinicName,
            address: req.address,
            area: 'أسوان',
            phone: req.phone,
            whatsapp: req.whatsapp,
            photoUrl: 'https://images.unsplash.com/photo-1622253692010-333f2da6031d?w=300&auto=format&fit=crop&q=80',
            syndicateLicenseNumber: req.syndicateLicenseNumber,
            status: DoctorStatus.approved,
            isVerified: true,
            email: req.email,
          ),
        );
      }
      notifyListeners();
    }
  }

  void rejectRequest(String requestId) {
    final index = _adminRequests.indexWhere((r) => r.id == requestId);
    if (index != -1) {
      _adminRequests[index].status = RequestStatus.rejected;
      final docIndex = _doctors.indexWhere((d) => d.id == _adminRequests[index].doctorId);
      if (docIndex != -1) {
        _doctors[docIndex].status = DoctorStatus.rejected;
      }
      notifyListeners();
    }
  }

  // Doctor Updates
  void updateDoctorProfile(String doctorId, {
    required String phone,
    required String whatsapp,
    String? landline,
    required String address,
    required String morningHours,
    required String eveningHours,
  }) {
    final index = _doctors.indexWhere((d) => d.id == doctorId);
    if (index != -1) {
      final doc = _doctors[index];
      doc.phone = phone;
      doc.whatsapp = whatsapp;
      doc.landline = landline;
      doc.address = address;
      doc.workingHoursMorning = morningHours;
      doc.workingHoursEvening = eveningHours;
      notifyListeners();
    }
  }

  void toggleDoctorVacation(String doctorId) {
    final index = _doctors.indexWhere((d) => d.id == doctorId);
    if (index != -1) {
      _doctors[index].isVacation = !_doctors[index].isVacation;
      if (_doctors[index].isVacation) {
        _doctors[index].isOpenNow = false;
      }
      notifyListeners();
    }
  }

  void requestSensitiveUpdate(String doctorId, String newDetails) {
    final index = _doctors.indexWhere((d) => d.id == doctorId);
    if (index != -1) {
      _doctors[index].sensitiveUpdatePending = true;
      notifyListeners();
    }
  }

  // Manage Specialties (Admin)
  void addSpecialty(String name, String emoji) {
    _specialties.add(Specialty(
      id: 'spec_${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      iconEmoji: emoji,
    ));
    notifyListeners();
  }

  void removeSpecialty(String id) {
    _specialties.removeWhere((s) => s.id == id && s.id != 'all');
    notifyListeners();
  }
}
