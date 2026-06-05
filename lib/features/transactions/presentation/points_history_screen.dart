import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/async_states.dart';
import '../../member/data/me_repository.dart';
import '../../member/data/models/transaction.dart';

class PointsHistoryScreen extends ConsumerStatefulWidget {
  const PointsHistoryScreen({super.key});

  @override
  ConsumerState<PointsHistoryScreen> createState() => _PointsHistoryScreenState();
}

class _PointsHistoryScreenState extends ConsumerState<PointsHistoryScreen> {
  final _scroll = ScrollController();
  final List<MemberTransaction> _items = [];
  int _page = 1;
  int _lastPage = 1;
  bool _loading = false;
  bool _initialLoad = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
    _load(reset: true);
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scroll.position.pixels > _scroll.position.maxScrollExtent - 300 &&
        !_loading &&
        _page < _lastPage) {
      _page++;
      _load();
    }
  }

  Future<void> _load({bool reset = false}) async {
    if (_loading) return;
    setState(() { _loading = true; _error = null; });
    try {
      if (reset) { _page = 1; }
      final res = await ref.read(meRepositoryProvider).getTransactions(page: _page);
      if (!mounted) return;
      setState(() {
        if (reset) _items.clear();
        _items.addAll(res.items);
        _lastPage = res.lastPage;
        _initialLoad = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() { _error = e.message; _initialLoad = false; });
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Points History')),
      body: _body(),
    );
  }

  Widget _body() {
    if (_initialLoad) {
      return ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: 8,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (_, __) => const ShimmerBox(height: 64, radius: 14),
      );
    }
    if (_error != null && _items.isEmpty) {
      return ErrorRetry(message: _error!, onRetry: () => _load(reset: true));
    }
    if (_items.isEmpty) {
      return const EmptyState(
        icon: Icons.receipt_long_rounded,
        message: 'No transactions yet',
        subtitle: 'Claim privileges in-store to start earning points.',
      );
    }

    return RefreshIndicator(
      onRefresh: () => _load(reset: true),
      child: ListView.builder(
        controller: _scroll,
        padding: const EdgeInsets.all(16),
        itemCount: _items.length + (_page < _lastPage ? 1 : 0),
        itemBuilder: (context, i) {
          if (i >= _items.length) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
            );
          }
          final t = _items[i];
          final showDate = i == 0 || _dayKey(_items[i - 1]) != _dayKey(t);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (showDate)
                Padding(
                  padding: EdgeInsets.only(top: i == 0 ? 0 : 16, bottom: 8),
                  child: Text(_dayLabel(t),
                      style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.textSecondary, fontSize: 13),),
                ),
              _TxnTile(txn: t),
              const SizedBox(height: 8),
            ],
          );
        },
      ),
    );
  }

  String _dayKey(MemberTransaction t) {
    final d = t.claimedAt;
    return d == null ? 'unknown' : DateFormat('yyyy-MM-dd').format(d);
  }

  String _dayLabel(MemberTransaction t) {
    final d = t.claimedAt;
    if (d == null) return 'Earlier';
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final that = DateTime(d.year, d.month, d.day);
    final diff = today.difference(that).inDays;
    if (diff == 0) return 'Today';
    if (diff == 1) return 'Yesterday';
    return DateFormat('MMMM d, yyyy').format(d);
  }
}

class _TxnTile extends StatelessWidget {
  const _TxnTile({required this.txn});
  final MemberTransaction txn;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 42, height: 42,
            decoration: BoxDecoration(
              color: AppColors.slate100,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.local_activity_rounded, color: AppColors.slate500, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(txn.privilegeName,
                    maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w600),),
                const SizedBox(height: 2),
                Text(
                  [
                    if (txn.storeName != null && txn.storeName!.isNotEmpty) txn.storeName,
                    if (txn.claimedAt != null) DateFormat('h:mm a').format(txn.claimedAt!),
                  ].whereType<String>().join(' · '),
                  style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('+${txn.pointsEarned}',
                  style: const TextStyle(color: AppColors.success, fontWeight: FontWeight.w800, fontSize: 15),),
              if (txn.totalAmount > 0)
                Text('₱${NumberFormat.decimalPattern().format(txn.totalAmount)}',
                    style: const TextStyle(color: AppColors.textMuted, fontSize: 12),),
            ],
          ),
        ],
      ),
    );
  }
}
