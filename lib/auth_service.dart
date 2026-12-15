
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthService {
  final SupabaseClient auth = Supabase.instance.client;

  // Register a new user
  Future<User?> register(String email, String password) async {
    try {
      final result = await auth.auth.signUp(
        email: email,
        password: password,
      );

      return result.user;
    } on AuthException catch (e) {
      print('Registration error: ${e.message}');
      rethrow;
    }
  }

  // Log in an existing user
  Future<User?> login(String email, String password) async {
    try {
      final result = await auth.auth.signInWithPassword(
        email: email,
        password: password,
      );

      return result.user;
    } on AuthException catch (e) {
      print('Login error: ${e.message}');
      return null;
    }
  }

  // Log out the current user
  Future<void> logout() async {
    await auth.auth.signOut();
  }
}
