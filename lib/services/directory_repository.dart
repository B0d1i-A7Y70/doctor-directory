import 'dart:async';
import 'package:flutter/material.dart';
import '../models/admin_request.dart';
import '../models/doctor.dart';
import '../models/specialty.dart';
import 'supabase_data_service.dart';

class DirectoryRepository extends ChangeNotifier {
  final SupabaseDataService _dataService;

  static const Specialty _allSpecialty =
      Specialty(id: 'all', name: 'الكل', iconEmoji: '✨');
  static const String _allArea = 'الكل';

  bool _isLoading = false;
  bool _isSubmitting = false;
  String? _errorMessage;

  List<Specialty> _specialties = [
    _allSpecialty,
    const Specialty(id: 'pediatrics', name: 'أطفال', iconEmoji: '👶'),
    const Specialty(id: 'internal', name: 'باطنة', iconEmoji: '🩺'),
    const Specialty(id: 'dermatology', name: 'جلدية', iconEmoji: '✨'),
    const Specialty(id: 'orthopedics', name: 'عظام', iconEmoji: '🦴'),
    const Specialty(id: 'cardiology', name: 'قلب', iconEmoji: '❤️'),
    const Specialty(id: 'ophthalmology', name: 'عيون', iconEmoji: '👁️'),
    const Specialty(id: 'dentistry', name: 'أسنان', iconEmoji: '🦷'),
    const Specialty(id: 'gynecology', name: 'نساء وتوليد', iconEmoji: '🤰'),
    const Specialty(id: 'ent', name: 'أنف وأذن', iconEmoji: '👂'),
    const Specialty(id: 'neurology', name: 'مخ وأعصاب', iconEmoji: '🧠'),
    const Specialty(id: 'urology', name: 'مسالك بولية', iconEmoji: '💧'),
    const Specialty(id: 'physiotherapy', name: 'علاج طبيعي', iconEmoji: '🏃'),
    const Specialty(id: 'surgery', name: 'جراحة عامة', iconEmoji: '🩹'),
  ];

  List<String> _areas = [
    _allArea,
    'شارع السادات',
    'كورنيش النيل',
    'ميدان المحطة',
    'شارع أطلس',
    'طريق الخزان',
    'كسر الحجر',
    'ميدان العقاد',
    'المحمودية',
    'السيل الجديد',
    'دراو',
    'كوم أمبو',
    'إدفو',
    'صحاري',
  ];

  List<Doctor> _doctors = [];
  List<AdminRequest> _adminRequests = [];

  DirectoryRepository({SupabaseDataService? dataService})
      : _dataService = dataService ?? SupabaseDataService() {
    if (_dataService.isAvailable) {
      unawaited(loadDirectory());
    }
  }

  // Getters
  bool get isLoading => _isLoading;
  bool get isSubmitting => _isSubmitting;
  String? get errorMessage => _errorMessage;

  List<Specialty> get specialties => List.unmodifiable(_specialties);
  List<String> get areas => List.unmodifiable(_areas);

  List<Doctor> get approvedDoctors =>
      _doctors.where((d) => d.status == DoctorStatus.approved).toList();

  List<AdminRequest> get pendingRequests =>
      _adminRequests.where((r) => r.status == RequestStatus.pending).toList();

  List<AdminRequest> get allRequests => List.unmodifiable(_adminRequests);

  int get approvedDoctorsCount => approvedDoctors.length;
  int get pendingCount =>
      _adminRequests.where((r) => r.status == RequestStatus.pending).length;
  int get inactiveCount => _doctors
      .where((d) => d.status == DoctorStatus.rejected || d.isVacation)
      .length;

  // ---------------------------------------------------------------------------
  // LOAD DATA FROM SUPABASE
  // ---------------------------------------------------------------------------
  Future<void> loadDirectory() async {
    if (!_dataService.isAvailable) return;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        _dataService.fetchSpecialties(),
        _dataService.fetchAreas(),
        _dataService.fetchDoctors(onlyApproved: true),
      ]);

      final fetchedSpecialties = results[0] as List<Specialty>;
      final fetchedAreas = results[1] as List<String>;
      final fetchedDoctors = results[2] as List<Doctor>;

      _specialties = [
        _allSpecialty,
        ...fetchedSpecialties.where((s) => s.id != 'all'),
      ];
      _areas = [
        _allArea,
        ...fetchedAreas.where((a) => a != _allArea),
      ];
      _doctors = fetchedDoctors;
    } catch (e) {
      _errorMessage = 'تعذر تحميل بيانات الدليل. تحقق من الاتصال بالإنترنت.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadAdminData() async {
    if (!_dataService.isAvailable) return;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        _dataService.fetchSpecialties(),
        _dataService.fetchDoctors(onlyApproved: false),
        _dataService.fetchAdminRequests(),
      ]);

      final fetchedSpecialties = results[0] as List<Specialty>;
      _specialties = [
        _allSpecialty,
        ...fetchedSpecialties.where((s) => s.id != 'all'),
      ];
      _doctors = results[1] as List<Doctor>;
      _adminRequests = results[2] as List<AdminRequest>;
    } catch (e) {
      _errorMessage = 'تعذر تحميل بيانات لوحة الإدارة.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<Doctor?> loadDoctorForDashboard({
    String? doctorId,
    String? userId,
  }) async {
    if (!_dataService.isAvailable) {
      return doctorId != null ? getDoctorById(doctorId) : null;
    }

    try {
      Doctor? doc;
      if (userId != null) {
        doc = await _dataService.fetchDoctorByUserId(userId);
      }
      doc ??= doctorId != null ? await _dataService.fetchDoctorById(doctorId) : null;

      if (doc != null) {
        final idx = _doctors.indexWhere((d) => d.id == doc!.id);
        if (idx != -1) {
          _doctors[idx] = doc;
        } else {
          _doctors.add(doc);
        }
        notifyListeners();
      }
      return doc;
    } catch (_) {
      return doctorId != null ? getDoctorById(doctorId) : null;
    }
  }

  // ---------------------------------------------------------------------------
  // SEARCH & FILTER
  // ---------------------------------------------------------------------------
  List<Doctor> searchDoctors({
    String query = '',
    String specialty = 'الكل',
    String area = 'الكل',
    bool onlyOpenNow = false,
  }) {
    final normalizedQuery = query.trim();
    return approvedDoctors.where((doc) {
      final matchesQuery = normalizedQuery.isEmpty ||
          doc.name.contains(normalizedQuery) ||
          doc.clinicName.contains(normalizedQuery) ||
          doc.specialty.contains(normalizedQuery) ||
          doc.address.contains(normalizedQuery);

      final matchesSpecialty = specialty == 'الكل' || doc.specialty == specialty;
      final matchesArea =
          area == 'الكل' || doc.area == area || doc.address.contains(area);
      final matchesOpen = !onlyOpenNow || (doc.isOpenNow && !doc.isVacation);

      return matchesQuery && matchesSpecialty && matchesArea && matchesOpen;
    }).toList();
  }

  Doctor? getDoctorById(String id) {
    try {
      return _doctors.firstWhere((d) => d.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<void> trackMetric(String doctorId, String metric) async {
    final idx = _doctors.indexWhere((d) => d.id == doctorId);
    if (idx != -1) {
      if (metric == 'profile_views') _doctors[idx].profileViews++;
      if (metric == 'direct_calls') _doctors[idx].directCalls++;
      if (metric == 'whatsapp_chats') _doctors[idx].whatsappChats++;
      notifyListeners();
    }
    try {
      await _dataService.incrementMetric(doctorId, metric);
    } catch (_) {}
  }

  // ---------------------------------------------------------------------------
  // DOCTOR REGISTRATION
  // ---------------------------------------------------------------------------
  Future<bool> submitDoctorRegistration({
    required String name,
    required String specialty,
    required String clinicName,
    required String phone,
    required String whatsapp,
    required String address,
    required String email,
    required String password,
  }) async {
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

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
      photoUrl:
          'https://images.unsplash.com/photo-1622253692010-333f2da6031d?w=300&auto=format&fit=crop&q=80',
      syndicateLicenseNumber: 'قيد الاعتماد / نقابة أطباء أسوان',
      status: DoctorStatus.pending,
      isVerified: false,
      profileViews: 0,
      directCalls: 0,
      whatsappChats: 0,
      email: email,
    );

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

    try {
      if (_dataService.isAvailable) {
        String? userId;
        try {
          final authRes = await _dataService.signUpDoctor(
            email: email,
            password: password,
          );
          userId = authRes.user?.id;
        } catch (e) {
          _errorMessage = 'تعذر إنشاء حساب المصادقة: $e';
          _isSubmitting = false;
          notifyListeners();
          return false;
        }

        await _dataService.submitDoctorRegistration(
          doctor: newDoctor,
          request: request,
          userId: userId,
        );
      }

      _doctors.add(newDoctor);
      _adminRequests.insert(0, request);
      _isSubmitting = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'حدث خطأ أثناء إرسال طلب التسجيل. حاول مجدداً.';
      _isSubmitting = false;
      notifyListeners();
      return false;
    }
  }

  // ---------------------------------------------------------------------------
  // ADMIN ACTIONS
  // ---------------------------------------------------------------------------
  Future<bool> approveRequest(String requestId) async {
    final index = _adminRequests.indexWhere((r) => r.id == requestId);
    if (index == -1) return false;
    final req = _adminRequests[index];

    try {
      if (_dataService.isAvailable) {
        await _dataService.approveRequest(req);
      }
      req.status = RequestStatus.approved;

      final docIndex = _doctors.indexWhere((d) => d.id == req.doctorId);
      if (docIndex != -1) {
        if (req.type == RequestType.newRegistration) {
          _doctors[docIndex].status = DoctorStatus.approved;
          _doctors[docIndex].isVerified = true;
        } else {
          _doctors[docIndex].address = req.address;
          _doctors[docIndex].sensitiveUpdatePending = false;
          _doctors[docIndex].pendingAddressUpdate = null;
        }
      }
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'تعذر اعتماد الطلب. تأكد من صلاحيات الأدمن.';
      notifyListeners();
      return false;
    }
  }

  Future<bool> rejectRequest(String requestId) async {
    final index = _adminRequests.indexWhere((r) => r.id == requestId);
    if (index == -1) return false;
    final req = _adminRequests[index];

    try {
      if (_dataService.isAvailable) {
        await _dataService.rejectRequest(req);
      }
      req.status = RequestStatus.rejected;
      final docIndex = _doctors.indexWhere((d) => d.id == req.doctorId);
      if (docIndex != -1) {
        if (req.type == RequestType.newRegistration) {
          _doctors[docIndex].status = DoctorStatus.rejected;
        } else {
          _doctors[docIndex].sensitiveUpdatePending = false;
          _doctors[docIndex].pendingAddressUpdate = null;
        }
      }
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'تعذر رفض الطلب. تأكد من صلاحيات الأدمن.';
      notifyListeners();
      return false;
    }
  }

  // ---------------------------------------------------------------------------
  // DOCTOR UPDATES
  // ---------------------------------------------------------------------------
  Future<bool> updateDoctorProfile(
    String doctorId, {
    required String phone,
    required String whatsapp,
    String? landline,
    required String address,
    required String morningHours,
    required String eveningHours,
  }) async {
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      if (_dataService.isAvailable) {
        await _dataService.updateDoctorProfile(
          doctorId,
          phone: phone,
          whatsapp: whatsapp,
          landline: landline,
          address: address,
          morningHours: morningHours,
          eveningHours: eveningHours,
        );
      }

      final index = _doctors.indexWhere((d) => d.id == doctorId);
      if (index != -1) {
        final doc = _doctors[index];
        doc.phone = phone;
        doc.whatsapp = whatsapp;
        doc.landline = landline;
        doc.address = address;
        doc.workingHoursMorning = morningHours;
        doc.workingHoursEvening = eveningHours;
      }
      _isSubmitting = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'تعذر حفظ التغييرات. يرجى المحاولة مرة أخرى.';
      _isSubmitting = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> toggleDoctorVacation(String doctorId) async {
    final index = _doctors.indexWhere((d) => d.id == doctorId);
    if (index == -1) return false;

    final doc = _doctors[index];
    final nextVacation = !doc.isVacation;
    final nextOpenNow = nextVacation ? false : _computeIsOpenNow(doc);
    try {
      if (_dataService.isAvailable) {
        await _dataService.toggleDoctorVacation(
          doctorId,
          nextVacation,
          isOpenNow: nextOpenNow,
        );
      }
      doc.isVacation = nextVacation;
      doc.isOpenNow = nextOpenNow;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'تعذر تحديث حالة الإجازة.';
      notifyListeners();
      return false;
    }
  }

  /// Recalculates whether the clinic is currently open based on working days
  /// and Arabic morning/evening working hour ranges when returning from vacation.
  bool _computeIsOpenNow(Doctor doc) {
    final now = DateTime.now();
    if (now.weekday == DateTime.friday &&
        (doc.workingDays.contains('عدا الجمعة') ||
            !doc.workingDays.contains('الجمعة'))) {
      return false;
    }

    final ranges = [
      _parseHoursRange(doc.workingHoursMorning),
      _parseHoursRange(doc.workingHoursEvening),
    ].whereType<(int, int)>().toList();

    if (ranges.isEmpty) return true;
    final currentMinutes = now.hour * 60 + now.minute;
    for (final (startMin, endMin) in ranges) {
      if (currentMinutes >= startMin && currentMinutes <= endMin) {
        return true;
      }
    }
    return false;
  }

  (int, int)? _parseHoursRange(String text) {
    if (text.contains('مغلق')) return null;
    final matches =
        RegExp(r'(\d{1,2}):(\d{2})\s*(ص|م|صباحاً|مساءً|ظهراً)?').allMatches(text).toList();
    if (matches.length < 2) return null;

    int toMinutes(RegExpMatch m, {String? fallbackPeriod}) {
      var hour = int.tryParse(m.group(1) ?? '') ?? 0;
      final minute = int.tryParse(m.group(2) ?? '') ?? 0;
      final period = m.group(3) ?? fallbackPeriod ?? '';
      final isPm = period == 'م' || period == 'مساءً' || period == 'ظهراً';
      final isAm = period == 'ص' || period == 'صباحاً';
      if (isPm && hour < 12) hour += 12;
      if (isAm && hour == 12) hour = 0;
      return hour * 60 + minute;
    }

    final firstPeriod = matches[0].group(3);
    final start = toMinutes(matches[0]);
    final end = toMinutes(matches[1], fallbackPeriod: firstPeriod);
    if (end <= start) return null;
    return (start, end);
  }

  Future<bool> requestSensitiveUpdate(String doctorId, String newDetails) async {
    final index = _doctors.indexWhere((d) => d.id == doctorId);
    if (index == -1) return false;

    try {
      if (_dataService.isAvailable) {
        await _dataService.requestSensitiveUpdate(
          doctor: _doctors[index],
          newDetails: newDetails,
        );
      }
      _doctors[index].sensitiveUpdatePending = true;
      _doctors[index].pendingAddressUpdate = newDetails;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'تعذر إرسال طلب التعديل للإدارة.';
      notifyListeners();
      return false;
    }
  }

  // ---------------------------------------------------------------------------
  // SPECIALTIES MANAGEMENT (ADMIN)
  // ---------------------------------------------------------------------------
  Future<bool> addSpecialty(String name, String emoji) async {
    final id = 'spec_${DateTime.now().millisecondsSinceEpoch}';
    try {
      if (_dataService.isAvailable) {
        final created = await _dataService.addSpecialty(
          id: id,
          name: name,
          iconEmoji: emoji.isEmpty ? '🩺' : emoji,
        );
        _specialties.add(created);
      } else {
        _specialties.add(Specialty(
          id: id,
          name: name,
          iconEmoji: emoji.isEmpty ? '🩺' : emoji,
        ));
      }
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'تعذر إضافة التخصص الجديد.';
      notifyListeners();
      return false;
    }
  }

  Future<bool> removeSpecialty(String id) async {
    if (id == 'all') return false;
    try {
      if (_dataService.isAvailable) {
        await _dataService.removeSpecialty(id);
      }
      _specialties.removeWhere((s) => s.id == id);
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'تعذر حذف التخصص.';
      notifyListeners();
      return false;
    }
  }
}
