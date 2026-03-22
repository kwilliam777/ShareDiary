import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/moderation/repositories/report_repository.dart';

// StateProvider to hold IDs of users blocked during the current session
// This ensures content disappears immediately upon tapping 'Block' or 'Report'
// without waiting for a backend refresh.
final hiddenUsersProvider = StateNotifierProvider<HiddenUsersNotifier, Set<String>>((ref) {
  return HiddenUsersNotifier();
});

class HiddenUsersNotifier extends StateNotifier<Set<String>> {
  HiddenUsersNotifier() : super({});

  void hideUser(String userId) {
    state = {...state, userId};
  }
}

// Intercepts the add/report logic to auto-hide locally
final safetyControllerProvider = Provider<SafetyController>((ref) {
  return SafetyController(ref);
});

class SafetyController {
  final Ref _ref;
  
  SafetyController(this._ref);

  Future<void> blockAndHideUser(String userId) async {
    // 1. Instantly hide locally
    _ref.read(hiddenUsersProvider.notifier).hideUser(userId);
    
    // 2. Persist to Supabase
    await _ref.read(reportRepositoryProvider).blockUser(userId);
  }
}
