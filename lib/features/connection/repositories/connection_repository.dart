import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/models/connection_request.dart';

final connectionRepositoryProvider = Provider<ConnectionRepository>((ref) {
  return ConnectionRepository(Supabase.instance.client);
});

class ConnectionRepository {
  final SupabaseClient _client;

  ConnectionRepository(this._client);

  Future<void> sendRequest(ConnectionRequest request) async {
    // Check if max 3 requests per day constraint is violated (for MVP, handled in DB or here)
    // Send request
    await _client.from('connection_requests').insert(request.toJson());
  }

  Future<List<ConnectionRequest>> fetchPendingRequests() async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return [];

    final response = await _client
        .from('connection_requests')
        .select('*, profiles:sender_id(pseudonym, avatar_url)')
        .eq('receiver_id', userId)
        .eq('status', 'pending');
        
    return (response as List).map((e) => ConnectionRequest.fromJson(e)).toList();
  }

  Future<void> acceptRequest(String requestId, String senderId, String receiverId) async {
    // 1. Update request status
    await _client
        .from('connection_requests')
        .update({'status': 'accepted'})
        .eq('id', requestId);
        
    // 2. Create the Match
    final matchResponse = await _client
        .from('matches')
        .insert({
          'user1_id': senderId,
          'user2_id': receiverId,
        })
        .select()
        .single();
        
    // 3. Create initial Chat Room
    await _client.from('chat_rooms').insert({
      'match_id': matchResponse['id'],
    });
  }

  Future<void> rejectRequest(String requestId) async {
    await _client
        .from('connection_requests')
        .update({'status': 'rejected'})
        .eq('id', requestId);
  }
}
