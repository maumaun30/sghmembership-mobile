/// A purchased membership card from GET /api/v1/me/membership.
class Membership {
  Membership({
    required this.id,
    required this.tier,
    this.image,
    required this.amount,
    required this.statusId,
    required this.isExpired,
    required this.isPaid,
    this.validFrom,
    this.validUntil,
    this.orNumber,
  });

  final int id;
  final String tier;
  final String? image;
  final num amount;
  final int statusId;
  final bool isExpired;
  final bool isPaid;
  final String? validFrom;
  final String? validUntil;
  final String? orNumber;

  bool get isActive => isPaid && !isExpired;

  /// Days remaining until expiry (negative if already past).
  int? get daysLeft {
    if (validUntil == null) return null;
    final exp = DateTime.tryParse(validUntil!);
    if (exp == null) return null;
    return exp.difference(DateTime.now()).inDays;
  }

  factory Membership.fromJson(Map<String, dynamic> json) => Membership(
        id: _int(json['id']),
        tier: (json['tier'] ?? '').toString(),
        image: json['image'] as String?,
        amount: json['amount'] is num ? json['amount'] as num : num.tryParse('${json['amount']}') ?? 0,
        statusId: _int(json['status']),
        isExpired: json['is_expired'] == true,
        isPaid: json['is_paid'] == true,
        validFrom: json['valid_from'] as String?,
        validUntil: json['valid_until'] as String?,
        orNumber: json['or_number'] as String?,
      );
}

int _int(dynamic v) => v is int ? v : int.tryParse('$v') ?? 0;
