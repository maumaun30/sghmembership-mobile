import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/async_states.dart';
import '../../../core/widgets/remote_image.dart';
import '../../discover/data/discover_repository.dart';

class StoresScreen extends ConsumerStatefulWidget {
  const StoresScreen({super.key});

  @override
  ConsumerState<StoresScreen> createState() => _StoresScreenState();
}

class _StoresScreenState extends ConsumerState<StoresScreen> {
  String _search = '';

  @override
  Widget build(BuildContext context) {
    final stores = ref.watch(storesProvider(_search));
    return Scaffold(
      appBar: AppBar(title: const Text('Partner Outlets')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Search outlets…',
                prefixIcon: Icon(Icons.search_rounded, size: 20),
              ),
              onChanged: (v) => setState(() => _search = v),
            ),
          ),
          Expanded(
            child: stores.when(
              data: (list) => list.isEmpty
                  ? const EmptyState(icon: Icons.storefront_rounded, message: 'No outlets found')
                  : RefreshIndicator(
                      onRefresh: () async => ref.invalidate(storesProvider(_search)),
                      child: GridView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          childAspectRatio: 0.85,
                        ),
                        itemCount: list.length,
                        itemBuilder: (_, i) {
                          final s = list[i];
                          return Container(
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: AppColors.border),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Expanded(child: RemoteImage(path: s.image, fallbackIcon: Icons.storefront_rounded)),
                                Padding(
                                  padding: const EdgeInsets.all(10),
                                  child: Text(
                                    s.name,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
              loading: () => GridView.builder(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2, mainAxisSpacing: 12, crossAxisSpacing: 12, childAspectRatio: 0.85,),
                itemCount: 6,
                itemBuilder: (_, __) => const ShimmerBox(height: 180, radius: 16),
              ),
              error: (e, __) => ErrorRetry(
                message: e is ApiException ? e.message : 'Failed to load outlets.',
                onRetry: () => ref.invalidate(storesProvider(_search)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
