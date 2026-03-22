import 'package:flutter/material.dart';
import '../../../core/models/diary_entry.dart';
import '../../diary/repositories/diary_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../widgets/diary_card.dart';

final sharedFeedProvider = FutureProvider<List<DiaryEntry>>((ref) async {
  final repo = ref.watch(diaryRepositoryProvider);
  return repo.fetchSharedFeed();
});

class FeedScreen extends ConsumerWidget {
  const FeedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final feedAsync = ref.watch(sharedFeedProvider);

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        title: Text(
          'Whispers',
          style: TextStyle(
            color: Theme.of(context).colorScheme.primary,
            fontWeight: FontWeight.w600,
            fontStyle: FontStyle.italic,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: feedAsync.when(
        data: (diaries) {
          if (diaries.isEmpty) {
            return const Center(child: Text('No whispers right now.'));
          }
          return PageView.builder(
            scrollDirection: Axis.vertical,
            itemCount: diaries.length,
            itemBuilder: (context, index) {
              final diary = diaries[index];
              return DiaryCard(diary: diary);
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
      ),
    );
  }
}
