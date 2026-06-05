/// A points-earning claim from GET /api/v1/me/transactions.
class MemberTransaction {
  MemberTransaction({
    required this.id,
    required this.privilegeName,
    this.description,
    this.storeName,
    this.storePhoto,
    this.coverImage,
    required this.pointsEarned,
    required this.totalAmount,
    this.dateClaimed,
  });

  final int id;
  final String privilegeName;
  final String? description;
  final String? storeName;
  final String? storePhoto;
  final String? coverImage;
  final int pointsEarned;
  final num totalAmount;
  final String? dateClaimed;

  DateTime? get claimedAt => dateClaimed == null ? null : DateTime.tryParse(dateClaimed!);

  factory MemberTransaction.fromJson(Map<String, dynamic> json) => MemberTransaction(
        id: _int(json['id']),
        privilegeName: (json['member_privilege_name'] ?? '').toString(),
        description: json['member_lop_description'] as String?,
        storeName: json['store_name'] as String?,
        storePhoto: json['store_photo'] as String?,
        coverImage: json['cover_image'] as String?,
        pointsEarned: _int(json['points_earned']),
        totalAmount: json['total_amount'] is num
            ? json['total_amount'] as num
            : num.tryParse('${json['total_amount']}') ?? 0,
        dateClaimed: json['date_claimed'] as String?,
      );
}

int _int(dynamic v) => v is int ? v : int.tryParse('$v') ?? 0;
