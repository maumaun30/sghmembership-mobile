import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/async_states.dart';
import '../../discover/data/discover_repository.dart';

class SupportScreen extends ConsumerWidget {
  const SupportScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final faqs = ref.watch(faqsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Help & Support')),
      body: faqs.when(
        data: (list) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Contact card
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Need help?', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                  const SizedBox(height: 4),
                  const Text('Our team is here for you.',
                      style: TextStyle(color: AppColors.textSecondary, fontSize: 13),),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {},
                          icon: const Icon(Icons.call_rounded, size: 18),
                          label: const Text('Call'),
                          style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(44)),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {},
                          icon: const Icon(Icons.mail_outline_rounded, size: 18),
                          label: const Text('Email'),
                          style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(44)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            const Text('Frequently Asked Questions',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),),
            const SizedBox(height: 10),
            if (list.isEmpty)
              const Padding(
                padding: EdgeInsets.only(top: 24),
                child: EmptyState(icon: Icons.help_outline_rounded, message: 'No FAQs yet'),
              )
            else
              ...list.map((f) => Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.border),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: ExpansionTile(
                      shape: const RoundedRectangleBorder(side: BorderSide.none),
                      collapsedShape: const RoundedRectangleBorder(side: BorderSide.none),
                      tilePadding: const EdgeInsets.symmetric(horizontal: 16),
                      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      title: Text(f.question, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                      children: [
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(f.answer, style: const TextStyle(color: AppColors.textSecondary, height: 1.5, fontSize: 13)),
                        ),
                      ],
                    ),
                  ),),
          ],
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, __) => ErrorRetry(
          message: e is ApiException ? e.message : 'Failed to load support.',
          onRetry: () => ref.invalidate(faqsProvider),
        ),
      ),
    );
  }
}
