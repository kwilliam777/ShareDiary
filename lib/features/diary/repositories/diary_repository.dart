import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/models/diary_entry.dart';

final supabaseClientProvider = Provider<SupabaseClient>((ref) {
  return Supabase.instance.client;
});

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('Initialize in main.dart first');
});

final diaryRepositoryProvider = Provider<DiaryRepository>((ref) {
  return DiaryRepository(
    ref.watch(supabaseClientProvider),
    ref.watch(sharedPreferencesProvider),
  );
});

class DiaryRepository {
  final SupabaseClient _client;
  final SharedPreferences _prefs;
  static const String _cacheKey = 'local_diary_cache';

  DiaryRepository(this._client, this._prefs);

  Future<void> saveDiaryEntry(DiaryEntry entry) async {
    // 1. Save to local cache first
    await _saveToLocalCache(entry);

    // 2. Try to sync to Supabase remote
    try {
      await _client.from('diary_entries').insert(entry.toJson());
    } catch (e) {
      // If offline, it stays in local cache to sync later
      // TODO: Implement background sync worker
      print('Failed to sync to remote: $e');
    }
  }

  Future<void> _saveToLocalCache(DiaryEntry entry) async {
    final cached = _prefs.getStringList(_cacheKey) ?? [];
    cached.add(jsonEncode(entry.toJson()));
    await _prefs.setStringList(_cacheKey, cached);
  }

  Future<List<DiaryEntry>> fetchMyDiaries() async {
    try {
      final response = await _client
          .from('diary_entries')
          .select()
          .eq('user_id', _client.auth.currentUser?.id ?? '')
          .order('created_at', ascending: false);
      
      return (response as List).map((e) => DiaryEntry.fromJson(e)).toList();
    } catch (e) {
      // Fallback to local cache
      final cached = _prefs.getStringList(_cacheKey) ?? [];
      return cached.map((c) => DiaryEntry.fromJson(jsonDecode(c))).toList();
    }
  }

  Future<List<DiaryEntry>> fetchSharedFeed() async {
    final response = await _client
        .from('diary_entries')
        .select('*, profiles(pseudonym, avatar_url)')
        .eq('is_shared', true)
        .order('created_at', ascending: false)
        .limit(20);
    
    return (response as List).map((e) => DiaryEntry.fromJson(e)).toList();
  }
}
