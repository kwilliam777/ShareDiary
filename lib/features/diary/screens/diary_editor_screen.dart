import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class DiaryEditorScreen extends ConsumerStatefulWidget {
  const DiaryEditorScreen({super.key});

  @override
  ConsumerState<DiaryEditorScreen> createState() => _DiaryEditorScreenState();
}

class _DiaryEditorScreenState extends ConsumerState<DiaryEditorScreen> {
  final TextEditingController _contentController = TextEditingController();
  String? _selectedMood;
  bool _isShared = false;

  final List<String> _moods = [
    '☀️ Peaceful',
    '🌧️ Melancholy',
    '✨ Inspired',
    '🍃 Grateful',
    '🌙 Reflective',
    '🌪️ Anxious',
  ];

  @override
  void dispose() {
    _contentController.dispose();
    super.dispose();
  }

  void _saveDiary() {
    final content = _contentController.text.trim();
    if (content.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Your diary cannot be empty.')),
      );
      return;
    }
    
    // TODO: Implement local caching and remote save logic
    // ...
    
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        title: Text(
          'Write',
          style: TextStyle(
            color: Theme.of(context).colorScheme.primary,
            fontWeight: FontWeight.w500,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: Theme.of(context).colorScheme.primary),
        actions: [
          TextButton(
            onPressed: _saveDiary,
            child: const Text('Save'),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 12.0),
                child: TextField(
                  controller: _contentController,
                  maxLines: null,
                  expands: true,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    height: 1.6,
                    fontSize: 18,
                  ),
                  decoration: InputDecoration(
                    hintText: 'What is on your mind today?',
                    hintStyle: TextStyle(
                      color: Theme.of(context).colorScheme.primary.withOpacity(0.4),
                    ),
                    border: InputBorder.none,
                  ),
                ),
              ),
            ),
            _buildBottomToolbar(),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomToolbar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: Border(
          top: BorderSide(
            color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            // Mood Selector
            PopupMenuButton<String>(
              initialValue: _selectedMood,
              onSelected: (String item) {
                setState(() {
                  _selectedMood = item;
                });
              },
              itemBuilder: (BuildContext context) => _moods
                  .map((mood) => PopupMenuItem<String>(
                        value: mood,
                        child: Text(mood),
                      ))
                  .toList(),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(_selectedMood ?? 'Add Mood'),
                    const SizedBox(width: 4),
                    const Icon(Icons.arrow_drop_down, size: 20),
                  ],
                ),
              ),
            ),
            const Spacer(),
            // Privacy Toggle
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  _isShared ? Icons.public : Icons.lock_outline,
                  size: 16,
                  color: Theme.of(context).colorScheme.primary.withOpacity(0.6),
                ),
                const SizedBox(width: 8),
                Text(
                  _isShared ? 'Shared' : 'Private',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.primary.withOpacity(0.8),
                    fontSize: 14,
                  ),
                ),
                Switch(
                  value: _isShared,
                  onChanged: (value) {
                    setState(() {
                      _isShared = value;
                    });
                  },
                  activeColor: Theme.of(context).colorScheme.secondary,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
