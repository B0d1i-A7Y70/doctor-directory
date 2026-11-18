import 'package:flutter/material.dart';

enum UserRole {
  public,
  doctor,
  admin,
}

class AuthService extends ChangeNotifier {
  UserRole _role = UserRole.public;
  String? _currentDoctorId;
  String? _currentUserEmail;

  UserRole get role => _role;
  String? get currentDoctorId => _currentDoctorId;
  String? get currentUserEmail => _currentUserEmail;

  bool get isDoctor => _role == UserRole.doctor;
  bool get isAdmin => _role == UserRole.admin;
  bool get isPublic => _role == UserRole.public;

  // Doctor Login
  bool loginDoctor(String identifier, String password) {
    // In production, this verifies with Supabase Auth or Backend REST
    // Demo accounts:
    // doc_6 is "د. مصطفى عبد السلام" (Doctor Dashboard demo)
    _role = UserRole.doctor;
    _currentDoctorId = 'doc_6';
    _currentUserEmail = identifier;
    notifyListeners();
    return true;
  }

  // Admin Login
  bool loginAdmin(String email, String password) {
    _role = UserRole.admin;
    _currentUserEmail = email;
    _currentDoctorId = null;
    notifyListeners();
    return true;
  }

  // Logout
  void logout() {
    _role = UserRole.public;
    _currentDoctorId = null;
    _currentUserEmail = null;
    notifyListeners();
  }
}
