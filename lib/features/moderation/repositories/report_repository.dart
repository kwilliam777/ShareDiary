import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/models/report.dart';

final reportRepositoryProvider = Provider<ReportRepository>((ref) {
  return ReportRepository(Supabase.instance.client);
});

class ReportRepository {
  final SupabaseClient _client;

  ReportRepository(this._client);

  Future<void> submitReport(Report report) async {
    // 1. Insert report
    await _client.from('reports').insert(report.toJson());
    
    // 2. Client-side auto-hide logic could go here, 
    // but the DB handles hide logic for safety.
    // E.g., block the user automatically so their content vanishes locally.
  }

  Future<void> blockUser(String blockedId) async {
    final blockerId = _client.auth.currentUser?.id;
    if (blockerId == null) return;

    await _client.from('blocks').insert({
      'blocker_id': blockerId,
      'blocked_id': blockedId,
    });
  }
}
