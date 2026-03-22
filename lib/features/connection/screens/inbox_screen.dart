import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../repositories/connection_repository.dart';

final pendingRequestsProvider = FutureProvider((ref) {
  final repo = ref.watch(connectionRepositoryProvider);
  return repo.fetchPendingRequests();
});

class InboxScreen extends ConsumerStatefulWidget {
  const InboxScreen({super.key});

  @override
  ConsumerState<InboxScreen> createState() => _InboxScreenState();
}

class _InboxScreenState extends ConsumerState<InboxScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        title: Text(
          'Connections',
          style: TextStyle(
            color: Theme.of(context).colorScheme.primary,
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          labelColor: Theme.of(context).colorScheme.primary,
          unselectedLabelColor: Theme.of(context).colorScheme.primary.withOpacity(0.5),
          indicatorColor: Theme.of(context).colorScheme.secondary,
          tabs: const [
            Tab(text: 'Pending'),
            Tab(text: 'Matched'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildPendingTab(),
          _buildMatchedTab(),
        ],
      ),
    );
  }

  Widget _buildPendingTab() {
    final pendingAsync = ref.watch(pendingRequestsProvider);

    return pendingAsync.when(
      data: (requests) {
        if (requests.isEmpty) {
          return const Center(child: Text('No new whispers.'));
        }
        return ListView.builder(
          itemCount: requests.length,
          itemBuilder: (context, index) {
            final req = requests[index];
            final senderName = req.senderProfile?['pseudonym'] ?? 'Someone';
            return ListTile(
              leading: CircleAvatar(
                backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                child: const Icon(Icons.person_outline),
              ),
              title: Text('$senderName resonated with your diary'),
              subtitle: Text(
                '"${req.message}"',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontStyle: FontStyle.italic),
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.check_circle_outline, color: Colors.green),
                    onPressed: () {
                      ref.read(connectionRepositoryProvider)
                         .acceptRequest(req.id!, req.senderId, req.receiverId);
                      ref.invalidate(pendingRequestsProvider);
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.cancel_outlined, color: Colors.red),
                    onPressed: () {
                      ref.read(connectionRepositoryProvider).rejectRequest(req.id!);
                      ref.invalidate(pendingRequestsProvider);
                    },
                  ),
                ],
              ),
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, st) => Center(child: Text('Error: $e')),
    );
  }

  Widget _buildMatchedTab() {
    // In a real app we'd fetch actual matches from 'matches' joined with profiles
    return const Center(
      child: Text('Your trusted connections appear here.'),
    );
  }
}
