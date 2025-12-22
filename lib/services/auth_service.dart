import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthService {
  final firebase_auth.FirebaseAuth _firebaseAuth = firebase_auth.FirebaseAuth.instance;
  final SupabaseClient _supabase = Supabase.instance.client;

  // Đăng ký với Firebase
  Future<firebase_auth.UserCredential?> registerWithFirebase({
    required String email,
    required String password,
    required String name,
  }) async {
    try {
      final userCredential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Cập nhật display name
      await userCredential.user?.updateDisplayName(name);

      // Gửi email xác thực
      await userCredential.user?.sendEmailVerification();

      return userCredential;
    } catch (e) {
      rethrow;
    }
  }

  // Đăng nhập với Firebase
  Future<firebase_auth.UserCredential?> loginWithFirebase({
    required String email,
    required String password,
  }) async {
    try {
      final userCredential = await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return userCredential;
    } catch (e) {
      rethrow;
    }
  }

  // Đăng ký với Supabase
  Future<AuthResponse> registerWithSupabase({
    required String email,
    required String password,
    required String name,
  }) async {
    try {
      final response = await _supabase.auth.signUp(
        email: email,
        password: password,
        data: {'name': name},
        emailRedirectTo: null, // Tắt email confirmation
      );
      return response;
    } catch (e) {
      rethrow;
    }
  }

  // Đăng nhập với Supabase
  Future<AuthResponse> loginWithSupabase({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );
      return response;
    } catch (e) {
      rethrow;
    }
  }

  // Đăng xuất Firebase
  Future<void> signOutFirebase() async {
    await _firebaseAuth.signOut();
  }

  // Đăng xuất Supabase
  Future<void> signOutSupabase() async {
    await _supabase.auth.signOut();
  }

  // Đăng xuất cả hai
  Future<void> signOutAll() async {
    await Future.wait([
      signOutFirebase(),
      signOutSupabase(),
    ]);
  }

  // Lấy user hiện tại từ Firebase
  firebase_auth.User? get currentFirebaseUser => _firebaseAuth.currentUser;

  // Lấy user hiện tại từ Supabase
  User? get currentSupabaseUser => _supabase.auth.currentUser;

  // Stream theo dõi trạng thái Firebase
  Stream<firebase_auth.User?> get firebaseAuthStateChanges => 
      _firebaseAuth.authStateChanges();

  // Stream theo dõi trạng thái Supabase
  Stream<AuthState> get supabaseAuthStateChanges => 
      _supabase.auth.onAuthStateChange;

  // Reset mật khẩu Firebase
  Future<void> resetPasswordFirebase(String email) async {
    await _firebaseAuth.sendPasswordResetEmail(email: email);
  }

  // Reset mật khẩu Supabase
  Future<void> resetPasswordSupabase(String email) async {
    await _supabase.auth.resetPasswordForEmail(email);
  }
}
