import 'package:flutter_riverpod/flutter_riverpod.dart';

final moderationServiceProvider = Provider<ModerationService>((ref) {
  return ModerationService();
});

class ModerationService {
  
  /// Checks text against a basic blocklist or external AI moderation API (Perspective/OpenAI)
  Future<bool> isContentSafe(String content) async {
    // 1. Basic instantaneous client-side check for MVP
    final lowerContent = content.toLowerCase();
    
    // Simplified blocklist for MVP safety
    const List<String> blocklist = [
      'kill', 'suicide', 'rape', 'murder'
      // Extend with exhaustive list or call external API via Supabase Edge Function
    ];
    
    for (final word in blocklist) {
      if (lowerContent.contains(word)) {
        return false;
      }
    }
    
    // 2. Call Supabase Edge Function for AI Moderation (Placeholder)
    // final response = await Supabase.instance.client.functions.invoke('moderate', body: {'text': content});
    // return response.data['isSafe'] as bool;
    
    return true;
  }
}
