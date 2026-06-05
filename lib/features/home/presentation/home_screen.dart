import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/async_states.dart';
import '../../../core/widgets/remote_image.dart';
import '../../discover/data/discover_repository.dart';
import '../../promotions/presentation/promotions_screen.dart' show showPromoDetail;
import '../../member/data/models/membership.dart';
import '../../member/providers/member_providers.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);
    final points = ref.watch(pointsProvider);
    final membership = ref.watch(primaryMembershipProvider);

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => refreshMemberData(ref),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
            children: [
              // Greeting
              Row(
                children: [
                  Expanded(
                    child: profile.when(
                      data: (m) => Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(_greeting(), style: const TextStyle(color: AppColors.textSecondary, fontSize: 14)),
                          Text(m.firstName.isEmpty ? 'Welcome' : m.firstName,
                              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800),),
                        ],
                      ),
                      loading: () => const ShimmerBox(height: 28, width: 160),
                      error: (_, __) => const Text('Welcome',
                          style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),),
                    ),
                  ),
                  IconButton(
                    onPressed: () => context.push('/notifications'),
                    icon: const Icon(Icons.notifications_none_rounded),
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.surface,
                      side: const BorderSide(color: AppColors.border),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Membership / points hero card
              _HeroCard(membership: membership, points: points),

              const SizedBox(height: 22),

              // Discover quick actions
              const _DiscoverGrid(),

              const SizedBox(height: 24),

              // Promotions carousel
              const _PromotionsCarousel(),
            ],
          ),
        ),
      ),
    );
  }

  static String _greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good morning';
    if (h < 18) return 'Good afternoon';
    return 'Good evening';
  }
}

class _DiscoverGrid extends StatelessWidget {
  const _DiscoverGrid();

  @override
  Widget build(BuildContext context) {
    final actions = [
      (Icons.storefront_rounded, 'Outlets', '/stores', AppColors.info),
      (Icons.card_giftcard_rounded, 'Rewards', '/rewards', AppColors.warning),
      (Icons.campaign_rounded, 'Promos', '/promotions', AppColors.violet),
      (Icons.help_outline_rounded, 'Support', '/support', AppColors.success),
    ];
    return Row(
      children: [
        for (final (icon, label, route, color) in actions)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: InkWell(
                onTap: () => context.push(route),
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    children: [
                      Container(
                        width: 40, height: 40,
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(icon, color: color, size: 20),
                      ),
                      const SizedBox(height: 8),
                      Text(label, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _PromotionsCarousel extends ConsumerWidget {
  const _PromotionsCarousel();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final promos = ref.watch(promotionsProvider);
    return promos.maybeWhen(
      data: (list) {
        if (list.isEmpty) return const SizedBox.shrink();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Promotions', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                TextButton(onPressed: () => context.push('/promotions'), child: const Text('See all')),
              ],
            ),
            const SizedBox(height: 4),
            SizedBox(
              height: 170,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: list.length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (_, i) {
                  final p = list[i];
                  return GestureDetector(
                    onTap: () => showPromoDetail(context, p),
                    child: Container(
                      width: 280,
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.border),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: RemoteImage(path: p.image)),
                          Padding(
                            padding: const EdgeInsets.all(10),
                            child: Text(p.title,
                                maxLines: 1, overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
      orElse: () => const SizedBox.shrink(),
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({required this.membership, required this.points});
  final AsyncValue<Membership?> membership;
  final AsyncValue points;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.slate900, AppColors.slate800, AppColors.slate700],
        ),
        boxShadow: [
          BoxShadow(color: AppColors.slate900.withValues(alpha: 0.25), blurRadius: 20, offset: const Offset(0, 10)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              membership.when(
                data: (m) => Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    m?.tier ?? 'No active card',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13),
                  ),
                ),
                loading: () => const ShimmerBox(height: 26, width: 90, radius: 999),
                error: (_, __) => const SizedBox.shrink(),
              ),
              const Icon(Icons.workspace_premium_rounded, color: Colors.white38, size: 28),
            ],
          ),
          const SizedBox(height: 24),
          const Text('Points balance', style: TextStyle(color: AppColors.slate400, fontSize: 13)),
          const SizedBox(height: 2),
          points.when(
            data: (p) => Text(
              NumberFormat.decimalPattern().format(p.totalPoints),
              style: const TextStyle(color: Colors.white, fontSize: 38, fontWeight: FontWeight.w800, height: 1.1),
            ),
            loading: () => const ShimmerBox(height: 40, width: 120),
            error: (_, __) => const Text('—', style: TextStyle(color: Colors.white, fontSize: 38, fontWeight: FontWeight.w800)),
          ),
          const SizedBox(height: 20),
          // Validity strip
          membership.maybeWhen(
            data: (m) {
              if (m == null) return const SizedBox.shrink();
              final exp = m.validUntil != null ? DateTime.tryParse(m.validUntil!) : null;
              final expText = exp != null ? DateFormat('MMM d, yyyy').format(exp) : '—';
              final days = m.daysLeft;
              final expiringSoon = days != null && days <= 30 && days >= 0;
              return Row(
                children: [
                  const Icon(Icons.event_rounded, color: AppColors.slate400, size: 16),
                  const SizedBox(width: 6),
                  Text('Valid until $expText',
                      style: const TextStyle(color: AppColors.slate300, fontSize: 13),),
                  if (expiringSoon) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.warning.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text('${days}d left',
                          style: const TextStyle(color: AppColors.warning, fontSize: 11, fontWeight: FontWeight.w700),),
                    ),
                  ],
                ],
              );
            },
            orElse: () => const SizedBox.shrink(),
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () => context.go('/card'),
              icon: const Icon(Icons.qr_code_2_rounded, size: 20),
              label: const Text('Show my card'),
              style: FilledButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: AppColors.slate900,
                minimumSize: const Size.fromHeight(48),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
