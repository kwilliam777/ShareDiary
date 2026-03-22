import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/models/chat_message.dart';

final chatRepositoryProvider = Provider<ChatRepository>((ref) {
  return ChatRepository(Supabase.instance.client);
});

class ChatRepository {
  final SupabaseClient _client;

  ChatRepository(this._client);

  /// Streams real-time messages for a specific chat room
  Stream<List<ChatMessage>> listenToMessages(String roomId) {
    return _client
        .from('chat_messages')
        .stream(primaryKey: ['id'])
        .eq('room_id', roomId)
        .order('created_at', ascending: true) // oldest top, newest bottom
        .map((data) => data.map((e) => ChatMessage.fromJson(e)).toList());
  }

  Future<void> sendMessage(ChatMessage message) async {
    await _client.from('chat_messages').insert(message.toJson());
  }
}
