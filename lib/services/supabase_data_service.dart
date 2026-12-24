import 'dart:typed_data';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/supabase_config.dart';
import '../models/admin_request.dart';
import '../models/doctor.dart';
import '../models/specialty.dart';

/// Data access layer for Supabase PostgreSQL, Auth, and Storage.
///
/// Keeps network/database operations cleanly separated from UI widgets and
/// `ChangeNotifier` state management (`DirectoryRepository`, `AuthService`).
class SupabaseDataService {
  SupabaseClient? get _client => SupabaseConfig.client;

  bool get isAvailable => _client != null;

  // ---------------------------------------------------------------------------
  // AUTHENTICATION
  // ---------------------------------------------------------------------------
  User? get currentUser => _client?.auth.currentUser;

  Future<AuthResponse> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final client = _requireClient();
    return client.auth.signInWithPassword(email: email, password: password);
  }

  Future<AuthResponse> signUpDoctor({
    required String email,
    required String password,
  }) async {
    final client = _requireClient();
    return client.auth.signUp(
      email: email,
      password: password,
      data: {'role': 'doctor'},
    );
  }

  Future<void> signOut() async {
    await _client?.auth.signOut();
  }

  Future<String?> fetchUserRole(String userId) async {
    final client = _requireClient();
    final row = await client
        .from('profiles')
        .select('role')
        .eq('id', userId)
        .maybeSingle();
    return row?['role']?.toString();
  }

  // ---------------------------------------------------------------------------
  // SPECIALTIES & AREAS
  // ---------------------------------------------------------------------------
  Future<List<Specialty>> fetchSpecialties() async {
    final client = _requireClient();
    final rows = await client
        .from('specialties')
        .select()
        .order('sort_order', ascending: true);
    return (rows as List<dynamic>)
        .map((e) => Specialty.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<List<String>> fetchAreas() async {
    final client = _requireClient();
    final rows = await client
        .from('areas')
        .select('name')
        .order('sort_order', ascending: true);
    return (rows as List<dynamic>)
        .map((e) => (e as Map)['name'].toString())
        .toList();
  }

  Future<Specialty> addSpecialty({
    required String id,
    required String name,
    required String iconEmoji,
  }) async {
    final client = _requireClient();
    final inserted = await client
        .from('specialties')
        .insert({
          'id': id,
          'name': name,
          'icon_emoji': iconEmoji,
        })
        .select()
        .single();
    return Specialty.fromJson(Map<String, dynamic>.from(inserted));
  }

  Future<void> removeSpecialty(String id) async {
    final client = _requireClient();
    await client.from('specialties').delete().eq('id', id);
  }

  // ---------------------------------------------------------------------------
  // DOCTORS
  // ---------------------------------------------------------------------------
  Future<List<Doctor>> fetchDoctors({bool onlyApproved = true}) async {
    final client = _requireClient();
    final query = client.from('doctors').select();
    final rows = onlyApproved
        ? await query.eq('status', 'approved').order('rating', ascending: false)
        : await query.order('created_at', ascending: false);

    return (rows as List<dynamic>)
        .map((e) => Doctor.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<Doctor?> fetchDoctorByUserId(String userId) async {
    final client = _requireClient();
    final row = await client
        .from('doctors')
        .select()
        .eq('user_id', userId)
        .maybeSingle();
    if (row == null) return null;
    return Doctor.fromJson(Map<String, dynamic>.from(row));
  }

  Future<Doctor?> fetchDoctorByEmail(String email) async {
    final client = _requireClient();
    final row = await client
        .from('doctors')
        .select()
        .eq('email', email)
        .maybeSingle();
    if (row == null) return null;
    return Doctor.fromJson(Map<String, dynamic>.from(row));
  }

  Future<Doctor?> fetchDoctorById(String doctorId) async {
    final client = _requireClient();
    final row = await client
        .from('doctors')
        .select()
        .eq('id', doctorId)
        .maybeSingle();
    if (row == null) return null;
    return Doctor.fromJson(Map<String, dynamic>.from(row));
  }

  Future<String?> linkMyDoctorProfile() async {
    final client = _requireClient();
    final res = await client.rpc('link_my_doctor_profile');
    return res?.toString();
  }

  Future<void> updateDoctorProfile(
    String doctorId, {
    required String phone,
    required String whatsapp,
    String? landline,
    required String address,
    required String morningHours,
    required String eveningHours,
  }) async {
    final client = _requireClient();
    final updated = await client
        .from('doctors')
        .update({
          'phone': phone,
          'whatsapp': whatsapp,
          'landline': landline,
          'address': address,
          'working_hours_morning': morningHours,
          'working_hours_evening': eveningHours,
        })
        .eq('id', doctorId)
        .select('id')
        .maybeSingle();
    if (updated == null) {
      throw StateError('تعذر تحديث بيانات الطبيب (لا توجد صلاحية أو السجل غير موجود).');
    }
  }

  Future<void> toggleDoctorVacation(
    String doctorId,
    bool isVacation, {
    required bool isOpenNow,
  }) async {
    final client = _requireClient();
    final updated = await client
        .from('doctors')
        .update({
          'is_vacation': isVacation,
          'is_open_now': isVacation ? false : isOpenNow,
        })
        .eq('id', doctorId)
        .select('id')
        .maybeSingle();
    if (updated == null) {
      throw StateError('تعذر تحديث حالة الإجازة (لا توجد صلاحية أو السجل غير موجود).');
    }
  }

  // ---------------------------------------------------------------------------
  // STORAGE (Doctor photos & Syndicate license cards)
  // ---------------------------------------------------------------------------
  Future<String> uploadDoctorPhoto({
    required String doctorId,
    required Uint8List bytes,
    required String fileName,
  }) async {
    final client = _requireClient();
    final userId = currentUser?.id;
    if (userId == null) {
      throw StateError('يجب تسجيل الدخول أولاً لرفع الصورة.');
    }
    final ext = _extractExtension(fileName);
    final path = '$userId/profile_${DateTime.now().millisecondsSinceEpoch}.$ext';

    await client.storage.from('doctor-photos').uploadBinary(
          path,
          bytes,
          fileOptions: FileOptions(
            upsert: true,
            contentType: _mimeFromExt(ext),
          ),
        );

    final publicUrl = client.storage.from('doctor-photos').getPublicUrl(path);
    final updated = await client
        .from('doctors')
        .update({'photo_url': publicUrl})
        .eq('id', doctorId)
        .select('id')
        .maybeSingle();
    if (updated == null) {
      throw StateError('تعذر حفظ رابط الصورة في ملف الطبيب.');
    }
    return publicUrl;
  }

  Future<String> uploadSyndicateCard({
    required Uint8List bytes,
    required String fileName,
    String? doctorId,
  }) async {
    final client = _requireClient();
    final userId = currentUser?.id;
    if (userId == null) {
      throw StateError('يجب تسجيل الدخول أولاً لرفع كارنيه النقابة.');
    }
    final ext = _extractExtension(fileName);
    final path = '$userId/syndicate_${DateTime.now().millisecondsSinceEpoch}.$ext';

    await client.storage.from('syndicate-cards').uploadBinary(
          path,
          bytes,
          fileOptions: FileOptions(
            upsert: true,
            contentType: _mimeFromExt(ext),
          ),
        );

    if (doctorId != null) {
      final updated = await client
          .from('doctors')
          .update({'syndicate_card_image': path})
          .eq('id', doctorId)
          .select('id')
          .maybeSingle();
      if (updated == null) {
        throw StateError('تعذر حفظ صورة الكارنيه في ملف الطبيب.');
      }
    }
    return path;
  }

  Future<String?> getSyndicateCardSignedUrl(String pathOrUrl) async {
    if (pathOrUrl.isEmpty) return null;
    if (pathOrUrl.startsWith('http://') || pathOrUrl.startsWith('https://')) {
      return pathOrUrl;
    }
    final client = _requireClient();
    return client.storage
        .from('syndicate-cards')
        .createSignedUrl(pathOrUrl, 3600);
  }

  String _extractExtension(String fileName) {
    final parts = fileName.split('.');
    if (parts.length < 2) return 'jpg';
    final ext = parts.last.toLowerCase();
    if (ext == 'png' || ext == 'jpg' || ext == 'jpeg' || ext == 'webp') {
      return ext;
    }
    return 'jpg';
  }

  String _mimeFromExt(String ext) {
    switch (ext) {
      case 'png':
        return 'image/png';
      case 'webp':
        return 'image/webp';
      default:
        return 'image/jpeg';
    }
  }

  Future<void> incrementMetric(String doctorId, String metric) async {
    final client = _client;
    if (client == null) return;
    await client.rpc('increment_doctor_metric', params: {
      'p_doctor_id': doctorId,
      'p_metric': metric,
    });
  }

  // ---------------------------------------------------------------------------
  // REGISTRATION & ADMIN REQUESTS
  // ---------------------------------------------------------------------------
  Future<List<AdminRequest>> fetchAdminRequests() async {
    final client = _requireClient();
    final rows = await client
        .from('admin_requests')
        .select()
        .order('submission_date', ascending: false);
    return (rows as List<dynamic>)
        .map((e) => AdminRequest.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<void> submitDoctorRegistration({
    required Doctor doctor,
    required AdminRequest request,
    String? userId,
  }) async {
    final client = _requireClient();
    final doctorPayload = doctor.toJson();
    if (userId != null) {
      doctorPayload['user_id'] = userId;
    }

    await client.from('doctors').insert(doctorPayload);
    await client.from('admin_requests').insert(request.toJson());
  }

  Future<void> requestSensitiveUpdate({
    required Doctor doctor,
    required String newDetails,
  }) async {
    final client = _requireClient();
    final updated = await client
        .from('doctors')
        .update({
          'sensitive_update_pending': true,
          'pending_address_update': newDetails,
        })
        .eq('id', doctor.id)
        .select('id')
        .maybeSingle();
    if (updated == null) {
      throw StateError('تعذر إرسال طلب التعديل (لا توجد صلاحية على السجل).');
    }

    await client.from('admin_requests').insert({
      'doctor_id': doctor.id,
      'doctor_name': doctor.name,
      'specialty': doctor.specialty,
      'clinic_name': doctor.clinicName,
      'address': newDetails,
      'phone': doctor.phone,
      'whatsapp': doctor.whatsapp,
      'email': doctor.email,
      'syndicate_license_number': doctor.syndicateLicenseNumber,
      'working_hours':
          '${doctor.workingHoursMorning} | ${doctor.workingHoursEvening}',
      'type': 'profile_update',
      'status': 'pending',
      'requested_changes': {'details': newDetails},
    });
  }

  Future<void> approveRequest(AdminRequest request) async {
    final client = _requireClient();
    final updatedReq = await client
        .from('admin_requests')
        .update({
          'status': 'approved',
          'reviewed_by': currentUser?.id,
          'reviewed_at': DateTime.now().toIso8601String(),
        })
        .eq('id', request.id)
        .select('id')
        .maybeSingle();
    if (updatedReq == null) {
      throw StateError('تعذر اعتماد الطلب (يتطلب صلاحيات أدمن).');
    }

    if (request.type == RequestType.newRegistration) {
      await client.from('doctors').update({
        'status': 'approved',
        'is_verified': true,
      }).eq('id', request.doctorId);
    } else {
      await client.from('doctors').update({
        'address': request.address,
        'sensitive_update_pending': false,
        'pending_address_update': null,
      }).eq('id', request.doctorId);
    }
  }

  Future<void> rejectRequest(AdminRequest request) async {
    final client = _requireClient();
    final updatedReq = await client
        .from('admin_requests')
        .update({
          'status': 'rejected',
          'reviewed_by': currentUser?.id,
          'reviewed_at': DateTime.now().toIso8601String(),
        })
        .eq('id', request.id)
        .select('id')
        .maybeSingle();
    if (updatedReq == null) {
      throw StateError('تعذر رفض الطلب (يتطلب صلاحيات أدمن).');
    }

    if (request.type == RequestType.newRegistration) {
      await client.from('doctors').update({
        'status': 'rejected',
      }).eq('id', request.doctorId);
    } else {
      await client.from('doctors').update({
        'sensitive_update_pending': false,
        'pending_address_update': null,
      }).eq('id', request.doctorId);
    }
  }

  SupabaseClient _requireClient() {
    final client = _client;
    if (client == null) {
      throw StateError(
        'Supabase is not initialized. Run with --dart-define-from-file=.env.',
      );
    }
    return client;
  }
}
