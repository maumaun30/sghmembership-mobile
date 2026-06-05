/// A membership privilege from GET /api/v1/me/privileges.
class Privilege {
  Privilege({
    required this.id,
    required this.name,
    this.description,
    this.type,
    this.typeImage,
    this.coverImage,
    required this.isOnceUsed,
    required this.numberOfUsage,
    required this.timesClaimed,
    required this.isExhausted,
  });

  final int id;
  final String name;
  final String? description;
  final String? type;
  final String? typeImage;
  final String? coverImage;
  final bool isOnceUsed;
  final int numberOfUsage;
  final int timesClaimed;
  final bool isExhausted;

  /// Remaining redemptions for capped privileges (null = unlimited usage).
  int? get remaining {
    if (isOnceUsed) return isExhausted ? 0 : 1;
    if (numberOfUsage <= 0) return null;
    return (numberOfUsage - timesClaimed).clamp(0, numberOfUsage);
  }

  factory Privilege.fromJson(Map<String, dynamic> json) => Privilege(
        id: _int(json['id']),
        name: (json['name'] ?? '').toString(),
        description: json['description'] as String?,
        type: json['type'] as String?,
        typeImage: json['type_image'] as String?,
        coverImage: json['cover_image'] as String?,
        isOnceUsed: json['is_once_used'] == true,
        numberOfUsage: _int(json['number_of_usage']),
        timesClaimed: _int(json['times_claimed']),
        isExhausted: json['is_exhausted'] == true,
      );
}

int _int(dynamic v) => v is int ? v : int.tryParse('$v') ?? 0;
