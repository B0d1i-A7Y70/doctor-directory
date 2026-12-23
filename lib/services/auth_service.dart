import 'dart:async';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/supabase_config.dart';
import 'supabase_data_service.dart';

enum UserRole {
  public,
  doctor,
  admin,
}

class AuthService extends ChangeNotifier {
  final SupabaseDataService _dataService;
  StreamSubscription<AuthState>? _authSub;

  UserRole _role = UserRole.public;
  String? _currentDoctorId;
  String? _currentUserId;
  String? _currentUserEmail;
  bool _isLoading = false;
  String? _errorMessage;

  AuthService({SupabaseDataService? dataService})
      : _dataService = dataService ?? SupabaseDataService() {
    _initAuthListener();
  }

  UserRole get role => _role;
  String? get currentDoctorId => _currentDoctorId;
  String? get currentUserId => _currentUserId;
  String? get currentUserEmail => _currentUserEmail;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  bool get isDoctor => _role == UserRole.doctor;
  bool get isAdmin => _role == UserRole.admin;
  bool get isPublic => _role == UserRole.public;

  void _initAuthListener() {
    final client = SupabaseConfig.client;
    if (client == null) return;

    final currentSession = client.auth.currentSession;
    if (currentSession != null) {
      unawaited(_syncSessionUser(currentSession.user));
    }

    _authSub = client.auth.onAuthStateChange.listen((data) {
      final user = data.session?.user;
      if (user == null) {
        _resetToPublic();
      } else {
        unawaited(_syncSessionUser(user));
      }
    });
  }

  Future<void> _syncSessionUser(User user) async {
    try {
      _currentUserId = user.id;
      _currentUserEmail = user.email;
      final profileRole = await _dataService.fetchUserRole(user.id);
      if (profileRole == 'admin') {
        _role = UserRole.admin;
        _currentDoctorId = null;
      } else {
        _role = UserRole.doctor;
        var doc = await _dataService.fetchDoctorByUserId(user.id);
        if (doc == null) {
          final linkedId = await _dataService.linkMyDoctorProfile();
          if (linkedId != null) {
            doc = await _dataService.fetchDoctorById(linkedId);
          }
        }
        _currentDoctorId = doc?.id;
      }
      notifyListeners();
    } catch (_) {
      // Keep current state if offline
    }
  }

  /// Authenticates a doctor or admin via Supabase Auth (`signInWithPassword`),
  /// reads their role from `public.profiles`, and links their `doctors` record.
  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final trimmedEmail = email.trim();
    if (!_dataService.isAvailable) {
      // Offline/unconfigured fallback for UI-only testing
      _role = trimmedEmail.contains('admin') ? UserRole.admin : UserRole.doctor;
      _currentDoctorId = _role == UserRole.doctor ? 'doc_6' : null;
      _currentUserEmail = trimmedEmail;
      _isLoading = false;
      notifyListeners();
      return true;
    }

    try {
      final response = await _dataService.signInWithEmail(
        email: trimmedEmail,
        password: password,
      );
      final user = response.user;
      if (user == null) {
        _errorMessage = 'تعذر تسجيل الدخول. يرجى التحقق من البيانات.';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      _currentUserId = user.id;
      _currentUserEmail = user.email ?? trimmedEmail;

      final profileRole = await _dataService.fetchUserRole(user.id);
      if (profileRole == 'admin') {
        _role = UserRole.admin;
        _currentDoctorId = null;
      } else {
        _role = UserRole.doctor;
        var doc = await _dataService.fetchDoctorByUserId(user.id);
        if (doc == null) {
          try {
            final linkedId = await _dataService.linkMyDoctorProfile();
            if (linkedId != null) {
              doc = await _dataService.fetchDoctorById(linkedId);
            }
          } catch (_) {}
        }
        _currentDoctorId = doc?.id;
      }

      _isLoading = false;
      notifyListeners();
      return true;
    } on AuthException catch (e) {
      _errorMessage = _mapAuthError(e.message);
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = 'حدث خطأ أثناء الاتصال بالخادم. يرجى المحاولة لاحقاً.';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Backward-compatible wrapper for doctor login.
  Future<bool> loginDoctor(String identifier, String password) =>
      login(identifier, password);

  /// Backward-compatible wrapper for admin login.
  Future<bool> loginAdmin(String email, String password) =>
      login(email, password);

  Future<void> logout() async {
    try {
      await _dataService.signOut();
    } finally {
      _resetToPublic();
    }
  }

  void _resetToPublic() {
    _role = UserRole.public;
    _currentDoctorId = null;
    _currentUserId = null;
    _currentUserEmail = null;
    _errorMessage = null;
    notifyListeners();
  }

  String _mapAuthError(String raw) {
    final lower = raw.toLowerCase();
    if (lower.contains('invalid login credentials')) {
      return 'البريد الإلكتروني أو كلمة المرور غير صحيحة.';
    }
    if (lower.contains('email not confirmed')) {
      return 'يرجى تأكيد البريد الإلكتروني أولاً.';
    }
    if (lower.contains('network')) {
      return 'تحقق من اتصالك بالإنترنت وحاول مجدداً.';
    }
    return 'تعذر تسجيل الدخول: $raw';
  }

  @override
  void dispose() {
    _authSub?.cancel();
    super.dispose();
  }
}
