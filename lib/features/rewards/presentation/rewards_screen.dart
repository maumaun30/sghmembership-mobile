import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/async_states.dart';
import '../../discover/data/discover_repository.dart';

class RewardsScreen extends ConsumerWidget {
  const RewardsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catalog = ref.watch(rewardsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Rewards')),
      body: catalog.when(
        data: (data) {
          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(rewardsProvider),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Points balance banner
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    gradient: const LinearGradient(
                      colors: [AppColors.slate900, AppColors.slate700],
                      begin: Alignment.topLeft, end: Alignment.bottomRight,
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.stars_rounded, color: AppColors.warning, size: 34),
                      const SizedBox(width: 14),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Your points', style: TextStyle(color: AppColors.slate400, fontSize: 13)),
                          Text(NumberFormat.decimalPattern().format(data.myPoints),
                              style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w800),),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                if (data.rewards.isEmpty)
                  const Padding(
                    padding: EdgeInsets.only(top: 40),
                    child: EmptyState(
                      icon: Icons.card_giftcard_rounded,
                      message: 'No rewards available yet',
                      subtitle: 'New member rewards will appear here.',
                    ),
                  )
                else
                  ...data.rewards.map((r) => Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 48, height: 48,
                              decoration: BoxDecoration(
                                color: AppColors.warning.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(Icons.card_giftcard_rounded, color: AppColors.warning),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(r.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      const Icon(Icons.stars_rounded, size: 15, color: AppColors.warning),
                                      const SizedBox(width: 4),
                                      Text('${r.points} pts',
                                          style: const TextStyle(color: AppColors.textSecondary, fontWeight: FontWeight.w600, fontSize: 13),),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(
                                color: r.isAffordable ? AppColors.success.withValues(alpha: 0.1) : AppColors.slate100,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                r.isAffordable ? 'Eligible' : 'Locked',
                                style: TextStyle(
                                  fontSize: 11, fontWeight: FontWeight.w700,
                                  color: r.isAffordable ? AppColors.success : AppColors.textMuted,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, __) => ErrorRetry(
          message: e is ApiException ? e.message : 'Failed to load rewards.',
          onRetry: () => ref.invalidate(rewardsProvider),
        ),
      ),
    );
  }
}
