import 'package:flutter/material.dart';
import '../../../core/models/diary_entry.dart';

class DiaryCard extends StatelessWidget {
  final DiaryEntry diary;

  const DiaryCard({super.key, required this.diary});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (diary.mood != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 16.0),
              child: Text(
                diary.mood!,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.secondary,
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                ),
              ),
            ),
          Expanded(
            child: SingleChildScrollView(
              child: Text(
                diary.content,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  height: 1.8,
                  fontSize: 20,
                  color: Theme.of(context).colorScheme.primary.withOpacity(0.9),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          _buildActionRow(context),
        ],
      ),
    );
  }

  Widget _buildActionRow(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        IconButton(
          icon: const Icon(Icons.favorite_outline),
          onPressed: () {
            // TODO: React
          },
          tooltip: 'Resonate',
        ),
        IconButton(
          icon: const Icon(Icons.chat_bubble_outline),
          onPressed: () {
            // TODO: Leave a gentle comment
          },
          tooltip: 'Comment',
        ),
        TextButton.icon(
          onPressed: () {
            // TODO: Open Reach Out / Connection request modal
          },
          icon: const Icon(Icons.send_outlined),
          label: const Text('Reach Out'),
        ),
      ],
    );
  }
}
