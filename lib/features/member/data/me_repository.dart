import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_providers.dart';
import '../../../core/api/dio_client.dart';
import 'models/member.dart';
import 'models/membership.dart';
import 'models/points_summary.dart';
import 'models/privilege.dart';
import 'models/transaction.dart';

final meRepositoryProvider = Provider<MeRepository>((ref) {
  return MeRepository(ref.read(dioClientProvider));
});

/// Paged transaction result.
class TransactionPage {
  TransactionPage({required this.items, required this.currentPage, required this.lastPage});
  final List<MemberTransaction> items;
  final int currentPage;
  final int lastPage;
  bool get hasMore => currentPage < lastPage;
}

class MeRepository {
  MeRepository(this._client);
  final DioClient _client;

  Future<Member> getProfile() async {
    try {
      final res = await _client.raw.get('/me');
      return Member.fromJson((res.data['data'] as Map).cast<String, dynamic>());
    } catch (e) {
      throw asApiException(e);
    }
  }

  Future<void> updateProfile(Map<String, dynamic> body) async {
    try {
      await _client.raw.patch('/me', data: body);
    } catch (e) {
      throw asApiException(e);
    }
  }

  Future<List<Membership>> getMemberships() async {
    try {
      final res = await _client.raw.get('/me/membership');
      return ((res.data['data'] as List?) ?? [])
          .map((e) => Membership.fromJson((e as Map).cast<String, dynamic>()))
          .toList();
    } catch (e) {
      throw asApiException(e);
    }
  }

  Future<PointsSummary> getPoints() async {
    try {
      final res = await _client.raw.get('/me/points');
      return PointsSummary.fromJson((res.data['data'] as Map).cast<String, dynamic>());
    } catch (e) {
      throw asApiException(e);
    }
  }

  /// Short-lived rotating token encoded in the membership QR.
  Future<({String token, int expiresIn})> getQrToken() async {
    try {
      final res = await _client.raw.get('/me/qr/token');
      final data = (res.data['data'] as Map).cast<String, dynamic>();
      return (
        token: data['token'] as String,
        expiresIn: (data['expires_in'] as num).toInt(),
      );
    } catch (e) {
      throw asApiException(e);
    }
  }

  Future<TransactionPage> getTransactions({int page = 1, int perPage = 20}) async {
    try {
      final res = await _client.raw.get('/me/transactions', queryParameters: {
        'page': page,
        'per_page': perPage,
      },);
      final items = ((res.data['data'] as List?) ?? [])
          .map((e) => MemberTransaction.fromJson((e as Map).cast<String, dynamic>()))
          .toList();
      final meta = (res.data['meta'] as Map?)?.cast<String, dynamic>() ?? {};
      return TransactionPage(
        items: items,
        currentPage: (meta['current_page'] as num?)?.toInt() ?? page,
        lastPage: (meta['last_page'] as num?)?.toInt() ?? page,
      );
    } catch (e) {
      throw asApiException(e);
    }
  }

  Future<List<Privilege>> getPrivileges() async {
    try {
      final res = await _client.raw.get('/me/privileges');
      return ((res.data['data'] as List?) ?? [])
          .map((e) => Privilege.fromJson((e as Map).cast<String, dynamic>()))
          .toList();
    } catch (e) {
      throw asApiException(e);
    }
  }

  /// Claim a privilege; returns the claim code/payload from the server.
  Future<Map<String, dynamic>> claimPrivilege(int id) async {
    try {
      final res = await _client.raw.post('/me/privileges/$id/claim');
      return (res.data as Map).cast<String, dynamic>();
    } catch (e) {
      throw asApiException(e);
    }
  }
}
