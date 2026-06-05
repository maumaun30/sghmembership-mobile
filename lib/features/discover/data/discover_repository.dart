import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_providers.dart';
import '../../../core/api/dio_client.dart';
import 'models/discover_models.dart';

final discoverRepositoryProvider = Provider<DiscoverRepository>((ref) {
  return DiscoverRepository(ref.read(dioClientProvider));
});

class DiscoverRepository {
  DiscoverRepository(this._client);
  final DioClient _client;

  List<T> _list<T>(dynamic data, T Function(Map<String, dynamic>) fromJson) {
    return ((data as List?) ?? [])
        .map((e) => fromJson((e as Map).cast<String, dynamic>()))
        .toList();
  }

  Future<List<Promotion>> promotions() async {
    try {
      final res = await _client.raw.get('/promotions/feed');
      return _list(res.data['data'], Promotion.fromJson);
    } catch (e) {
      throw asApiException(e);
    }
  }

  Future<Promotion> promotion(int id) async {
    try {
      final res = await _client.raw.get('/promotions/$id');
      return Promotion.fromJson((res.data['data'] as Map).cast<String, dynamic>());
    } catch (e) {
      throw asApiException(e);
    }
  }

  Future<List<Store>> stores({String? search}) async {
    try {
      final res = await _client.raw.get('/stores', queryParameters: {
        if (search != null && search.isNotEmpty) 'search': search,
      },);
      return _list(res.data['data'], Store.fromJson);
    } catch (e) {
      throw asApiException(e);
    }
  }

  Future<Store> store(int id) async {
    try {
      final res = await _client.raw.get('/stores/$id');
      return Store.fromJson((res.data['data'] as Map).cast<String, dynamic>());
    } catch (e) {
      throw asApiException(e);
    }
  }

  Future<({List<Reward> rewards, int myPoints})> rewards() async {
    try {
      final res = await _client.raw.get('/rewards/catalog');
      return (
        rewards: _list(res.data['data'], Reward.fromJson),
        myPoints: (res.data['my_points'] as num?)?.toInt() ?? 0,
      );
    } catch (e) {
      throw asApiException(e);
    }
  }

  Future<List<AppNotification>> notifications() async {
    try {
      final res = await _client.raw.get('/me/notifications');
      return _list(res.data['data'], AppNotification.fromJson);
    } catch (e) {
      throw asApiException(e);
    }
  }

  Future<List<Faq>> faqs() async {
    try {
      final res = await _client.raw.get('/support/faqs');
      return _list(res.data['data'], Faq.fromJson);
    } catch (e) {
      throw asApiException(e);
    }
  }
}

// ── Providers ─────────────────────────────────────────────────
final promotionsProvider = FutureProvider<List<Promotion>>((ref) {
  return ref.read(discoverRepositoryProvider).promotions();
});

final storesProvider = FutureProvider.family<List<Store>, String>((ref, search) {
  return ref.read(discoverRepositoryProvider).stores(search: search);
});

final rewardsProvider = FutureProvider<({List<Reward> rewards, int myPoints})>((ref) {
  return ref.read(discoverRepositoryProvider).rewards();
});

final notificationsProvider = FutureProvider<List<AppNotification>>((ref) {
  return ref.read(discoverRepositoryProvider).notifications();
});

final faqsProvider = FutureProvider<List<Faq>>((ref) {
  return ref.read(discoverRepositoryProvider).faqs();
});
