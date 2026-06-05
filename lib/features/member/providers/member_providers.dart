import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/me_repository.dart';
import '../data/models/member.dart';
import '../data/models/membership.dart';
import '../data/models/points_summary.dart';
import '../data/models/privilege.dart';

final profileProvider = FutureProvider<Member>((ref) {
  return ref.read(meRepositoryProvider).getProfile();
});

final membershipsProvider = FutureProvider<List<Membership>>((ref) {
  return ref.read(meRepositoryProvider).getMemberships();
});

/// The current/primary membership (first active, else most recent).
final primaryMembershipProvider = Provider<AsyncValue<Membership?>>((ref) {
  final memberships = ref.watch(membershipsProvider);
  return memberships.whenData((list) {
    if (list.isEmpty) return null;
    return list.firstWhere((m) => m.isActive, orElse: () => list.first);
  });
});

final pointsProvider = FutureProvider<PointsSummary>((ref) {
  return ref.read(meRepositoryProvider).getPoints();
});

final privilegesProvider = FutureProvider<List<Privilege>>((ref) {
  return ref.read(meRepositoryProvider).getPrivileges();
});

/// Convenience to refresh all home-relevant data on pull-to-refresh.
Future<void> refreshMemberData(WidgetRef ref) async {
  ref.invalidate(profileProvider);
  ref.invalidate(membershipsProvider);
  ref.invalidate(pointsProvider);
  await Future.wait([
    ref.read(profileProvider.future),
    ref.read(membershipsProvider.future),
    ref.read(pointsProvider.future),
  ]);
}
