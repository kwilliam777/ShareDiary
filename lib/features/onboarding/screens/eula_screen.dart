import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

// Provider that reads an initialized instance of SharedPreferences
final eulaAcceptedProvider = StateProvider<bool>((ref) {
  // We'll initialize this normally during app startup, defaulting to false for now
  return false; 
});

class EulaScreen extends ConsumerStatefulWidget {
  const EulaScreen({super.key});

  @override
  ConsumerState<EulaScreen> createState() => _EulaScreenState();
}

class _EulaScreenState extends ConsumerState<EulaScreen> {
  bool _agreed = false;

  void _acceptEula() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('eula_accepted', true);
    ref.read(eulaAcceptedProvider.notifier).state = true;
    
    if (mounted) {
      context.go('/'); // Navigate to main layout
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Community Guidelines')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Text(
                    '''Welcome to ShareDiary. This is a safe space for emotional introspection.

By joining, you agree to:
1. Be kind, empathetic, and respectful.
2. Not post abusive, harassing, or toxic content.
3. Not post sexually explicit or violent content.
4. Not use this platform for spam or commercial purposes.

We maintain a zero-tolerance policy for objectionable content. Violators will be permanently banned without warning.

Age Requirement:
You must be at least 18 years old to use this app.''',
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Checkbox(
                    value: _agreed,
                    onChanged: (val) => setState(() => _agreed = val ?? false),
                    activeColor: Theme.of(context).colorScheme.secondary,
                  ),
                  const Expanded(
                    child: Text('I agree to the End User License Agreement and Rules.'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _agreed ? _acceptEula : null,
                child: const Text('Accept & Continue'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
