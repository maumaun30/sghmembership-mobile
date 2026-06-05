import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/config/app_config.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/async_states.dart';
import '../../member/data/me_repository.dart';
import '../../member/providers/member_providers.dart';

/// Full-screen digital membership card. The QR encodes a short-lived signed
/// token that auto-refreshes before the server TTL elapses.
class QrCardScreen extends ConsumerStatefulWidget {
  const QrCardScreen({super.key});

  @override
  ConsumerState<QrCardScreen> createState() => _QrCardScreenState();
}

class _QrCardScreenState extends ConsumerState<QrCardScreen> {
  String? _token;
  bool _loading = true;
  String? _error;
  Timer? _refreshTimer;
  Timer? _countdownTimer;
  int _secondsLeft = 0;

  @override
  void initState() {
    super.initState();
    _loadToken();
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    _countdownTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadToken() async {
    setState(() { _loading = _token == null; _error = null; });
    try {
      final res = await ref.read(meRepositoryProvider).getQrToken();
      if (!mounted) return;
      setState(() {
        _token = res.token;
        _loading = false;
        // Count down to our refresh point (kept below the server TTL).
        _secondsLeft = AppConfig.qrRefreshInterval.inSeconds;
      });
      _scheduleRefresh();
      _startCountdown();
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() { _error = e.message; _loading = false; });
    }
  }

  void _scheduleRefresh() {
    _refreshTimer?.cancel();
    _refreshTimer = Timer(AppConfig.qrRefreshInterval, _loadToken);
  }

  void _startCountdown() {
    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => _secondsLeft = (_secondsLeft - 1).clamp(0, 999));
    });
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(profileProvider);
    final membership = ref.watch(primaryMembershipProvider);
    final points = ref.watch(pointsProvider);

    return Scaffold(
      backgroundColor: AppColors.slate900,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        title: const Text('Membership Card', style: TextStyle(color: Colors.white)),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(color: Colors.black.withValues(alpha: 0.3), blurRadius: 30, offset: const Offset(0, 12)),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Tier badge
                  membership.when(
                    data: (m) => Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.slate900,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        m?.tier ?? 'Membership',
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13),
                      ),
                    ),
                    loading: () => const ShimmerBox(height: 28, width: 100, radius: 999),
                    error: (_, __) => const SizedBox.shrink(),
                  ),
                  const SizedBox(height: 24),

                  // QR
                  _qrArea(),

                  const SizedBox(height: 16),

                  // Rotating-token countdown
                  if (_token != null && _error == null)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 14, height: 14,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            value: (_secondsLeft / AppConfig.qrRefreshInterval.inSeconds).clamp(0.0, 1.0),
                            color: AppColors.success,
                            backgroundColor: AppColors.slate200,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text('Refreshes in ${_secondsLeft}s',
                            style: const TextStyle(color: AppColors.textMuted, fontSize: 12),),
                      ],
                    ),

                  const SizedBox(height: 20),
                  const Divider(),
                  const SizedBox(height: 16),

                  // Member identity
                  profile.when(
                    data: (m) => Column(
                      children: [
                        Text(m.fullName, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                        const SizedBox(height: 2),
                        Text(m.accountNo, style: const TextStyle(color: AppColors.textSecondary, fontFamily: 'monospace')),
                      ],
                    ),
                    loading: () => const Column(
                      children: [ShimmerBox(height: 22, width: 160), SizedBox(height: 6), ShimmerBox(height: 14, width: 100)],
                    ),
                    error: (_, __) => const SizedBox.shrink(),
                  ),

                  const SizedBox(height: 16),

                  // Points footer
                  points.when(
                    data: (p) => Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: AppColors.slate50,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        children: [
                          Text(NumberFormat.decimalPattern().format(p.totalPoints),
                              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),),
                          const Text('points', style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
                        ],
                      ),
                    ),
                    loading: () => const ShimmerBox(height: 60, radius: 12),
                    error: (_, __) => const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _qrArea() {
    if (_loading) {
      return const SizedBox(
        height: 240, width: 240,
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (_error != null) {
      return SizedBox(
        height: 240,
        child: ErrorRetry(message: _error!, onRetry: _loadToken),
      );
    }
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(16),
      ),
      child: QrImageView(
        data: _token ?? '',
        size: 220,
        backgroundColor: Colors.white,
        eyeStyle: const QrEyeStyle(eyeShape: QrEyeShape.square, color: AppColors.slate900),
        dataModuleStyle: const QrDataModuleStyle(
          dataModuleShape: QrDataModuleShape.square,
          color: AppColors.slate900,
        ),
      ),
    );
  }
}
