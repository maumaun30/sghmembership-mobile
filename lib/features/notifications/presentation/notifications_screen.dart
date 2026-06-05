import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/async_states.dart';
import '../../discover/data/discover_repository.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifs = ref.watch(notificationsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Notifications')),
      body: notifs.when(
        data: (list) => list.isEmpty
            ? const EmptyState(icon: Icons.notifications_none_rounded, message: 'You’re all caught up', subtitle: 'New updates will show here.')
            : RefreshIndicator(
                onRefresh: () async => ref.invalidate(notificationsProvider),
                child: ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: list.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (_, i) {
                    final n = list[i];
                    return Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 40, height: 40,
                            decoration: BoxDecoration(
                              color: AppColors.brand.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(Icons.campaign_rounded, color: AppColors.brand, size: 20),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(n.title, style: const TextStyle(fontWeight: FontWeight.w700)),
                                if (n.body != null && n.body!.isNotEmpty) ...[
                                  const SizedBox(height: 3),
                                  Text(n.body!, style: const TextStyle(color: AppColors.textSecondary, fontSize: 13, height: 1.4)),
                                ],
                                if (n.date != null) ...[
                                  const SizedBox(height: 6),
                                  Text(DateFormat('MMM d, yyyy · h:mm a').format(n.date!),
                                      style: const TextStyle(color: AppColors.textMuted, fontSize: 11),),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
        loading: () => ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: 5,
          separatorBuilder: (_, __) => const SizedBox(height: 10),
          itemBuilder: (_, __) => const ShimmerBox(height: 72, radius: 14),
        ),
        error: (e, __) => ErrorRetry(
          message: e is ApiException ? e.message : 'Failed to load notifications.',
          onRetry: () => ref.invalidate(notificationsProvider),
        ),
      ),
    );
  }
}
