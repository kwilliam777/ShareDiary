import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/models/reaction.dart';
import '../../../core/models/comment.dart';

final reactionRepositoryProvider = Provider<ReactionRepository>((ref) {
  return ReactionRepository(Supabase.instance.client);
});

class ReactionRepository {
  final SupabaseClient _client;

  ReactionRepository(this._client);

  Future<void> addReaction(Reaction reaction) async {
    await _client.from('reactions').insert(reaction.toJson());
  }

  Future<void> removeReaction(String diaryId) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return;
    
    await _client
        .from('reactions')
        .delete()
        .eq('diary_id', diaryId)
        .eq('user_id', userId);
  }

  Future<void> addComment(Comment comment) async {
    await _client.from('comments').insert(comment.toJson());
  }

  Future<List<Comment>> fetchComments(String diaryId) async {
    final response = await _client
        .from('comments')
        .select('*, profiles(pseudonym, avatar_url)')
        .eq('diary_id', diaryId)
        .order('created_at', ascending: true);
        
    return (response as List).map((e) => Comment.fromJson(e)).toList();
  }
}
