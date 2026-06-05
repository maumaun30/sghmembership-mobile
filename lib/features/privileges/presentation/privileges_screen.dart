import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/url_helper.dart';
import '../../../core/widgets/async_states.dart';
import '../../member/data/me_repository.dart';
import '../../member/data/models/privilege.dart';
import '../../member/providers/member_providers.dart';

class PrivilegesScreen extends ConsumerWidget {
  const PrivilegesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final privileges = ref.watch(privilegesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('My Privileges')),
      body: privileges.when(
        data: (list) {
          if (list.isEmpty) {
            return const EmptyState(
              icon: Icons.local_activity_rounded,
              message: 'No privileges available',
              subtitle: 'Privileges appear once you have an active membership card.',
            );
          }
          final active = list.where((p) => !p.isExhausted).toList();
          final used = list.where((p) => p.isExhausted).toList();
          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(privilegesProvider),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (active.isNotEmpty) ...[
                  const _SectionLabel('Available'),
                  for (final p in active) _PrivilegeCard(privilege: p),
                ],
                if (used.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  const _SectionLabel('Used'),
                  for (final p in used) _PrivilegeCard(privilege: p),
                ],
              ],
            ),
          );
        },
        loading: () => ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: 5,
          separatorBuilder: (_, __) => const SizedBox(height: 10),
          itemBuilder: (_, __) => const ShimmerBox(height: 88, radius: 16),
        ),
        error: (e, __) => ErrorRetry(
          message: e is ApiException ? e.message : 'Failed to load privileges.',
          onRetry: () => ref.invalidate(privilegesProvider),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 10, top: 4),
        child: Text(text.toUpperCase(),
            style: const TextStyle(
              fontSize: 12, fontWeight: FontWeight.w700,
              color: AppColors.textMuted, letterSpacing: 0.5,
            ),),
      );
}

class _PrivilegeCard extends ConsumerWidget {
  const _PrivilegeCard({required this.privilege});
  final Privilege privilege;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final exhausted = privilege.isExhausted;
    final cover = resolveImageUrl(privilege.coverImage);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(
                width: 52, height: 52,
                child: cover != null
                    ? Image.network(cover, fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => _iconBox(exhausted),)
                    : _iconBox(exhausted),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(privilege.name,
                      maxLines: 2, overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: exhausted ? AppColors.textMuted : AppColors.textPrimary,
                      ),),
                  if (privilege.type != null) ...[
                    const SizedBox(height: 2),
                    Text(privilege.type!, style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
                  ],
                  const SizedBox(height: 6),
                  _usageBadge(),
                ],
              ),
            ),
            const SizedBox(width: 8),
            if (!exhausted)
              FilledButton(
                onPressed: () => _claim(context, ref),
                style: FilledButton.styleFrom(
                  minimumSize: const Size(72, 40),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                ),
                child: const Text('Claim'),
              )
            else
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.slate100,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: const Text('Used',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textMuted),),
              ),
          ],
        ),
      ),
    );
  }

  Widget _iconBox(bool exhausted) => Container(
        color: AppColors.slate100,
        child: Icon(Icons.local_activity_rounded,
            color: exhausted ? AppColors.slate300 : AppColors.slate500, size: 22,),
      );

  Widget _usageBadge() {
    final remaining = privilege.remaining;
    final label = privilege.isOnceUsed
        ? 'One-time use'
        : remaining == null
            ? 'Unlimited'
            : '$remaining of ${privilege.numberOfUsage} left';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.slate100,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.slate600)),
    );
  }

  Future<void> _claim(BuildContext context, WidgetRef ref) async {
    // Confirm
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Claim privilege?'),
        content: Text('Show the next screen to staff to redeem "${privilege.name}".'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(minimumSize: const Size(80, 44)),
            child: const Text('Claim'),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;

    // Loading
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );

    try {
      final res = await ref.read(meRepositoryProvider).claimPrivilege(privilege.id);
      if (!context.mounted) return;
      Navigator.pop(context); // dismiss loader
      final data = (res['data'] as Map?)?.cast<String, dynamic>() ?? {};
      _showClaimSheet(context, data);
      ref.invalidate(privilegesProvider);
    } on ApiException catch (e) {
      if (!context.mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message), backgroundColor: AppColors.danger),
      );
    }
  }

  void _showClaimSheet(BuildContext context, Map<String, dynamic> data) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 40, height: 4, decoration: BoxDecoration(
              color: AppColors.slate200, borderRadius: BorderRadius.circular(2),),),
            const SizedBox(height: 20),
            const Icon(Icons.verified_rounded, color: AppColors.success, size: 40),
            const SizedBox(height: 12),
            Text(data['privilege_name']?.toString() ?? privilege.name,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),),
            const SizedBox(height: 4),
            const Text('Show this to staff to redeem',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 13),),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.border),
                borderRadius: BorderRadius.circular(16),
              ),
              child: QrImageView(
                data: data['claim_token']?.toString() ?? '',
                size: 200,
              ),
            ),
            const SizedBox(height: 16),
            Text(data['account_no']?.toString() ?? '',
                style: const TextStyle(fontFamily: 'monospace', color: AppColors.textSecondary),),
            const SizedBox(height: 8),
            const Text('Valid for 5 minutes',
                style: TextStyle(color: AppColors.textMuted, fontSize: 12),),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Done'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
