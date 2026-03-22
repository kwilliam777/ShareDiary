import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(Supabase.instance.client);
});

final authStateProvider = StreamProvider<AuthState>((ref) {
  return Supabase.instance.client.auth.onAuthStateChange;
});

class AuthRepository {
  final SupabaseClient _client;

  AuthRepository(this._client);

  User? get currentUser => _client.auth.currentUser;

  Future<AuthResponse> signInWithEmail(String email, String password) async {
    return await _client.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  Future<AuthResponse> signUp(String email, String password, String pseudonym, DateTime dob) async {
    final response = await _client.auth.signUp(
      email: email,
      password: password,
      data: {
        'pseudonym': pseudonym,
        'birth_date': dob.toIso8601String(),
      },
    );
    
    return response;
  }

  Future<void> signOut() async {
    await _client.auth.signOut();
  }

  Future<void> deleteAccount() async {
    final user = currentUser;
    if (user == null) return;
    
    // In Supabase, account deletion is better handled via an Edge Function 
    // to bypass restrictive delete RLS policies or calling admin API.
    // For MVP frontend, we will just call an RPC function.
    await _client.rpc('delete_user_account');
    await signOut();
  }
}
