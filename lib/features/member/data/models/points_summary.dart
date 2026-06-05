/// Points totals from GET /api/v1/me/points.
class PointsSummary {
  PointsSummary({
    required this.totalPoints,
    required this.everySpent,
    required this.breakdown,
  });

  final int totalPoints;
  final int everySpent; // pesos that earn 1 point
  final List<PointsBreakdown> breakdown;

  factory PointsSummary.fromJson(Map<String, dynamic> json) => PointsSummary(
        totalPoints: _int(json['total_points']),
        everySpent: _int(json['every_spent']),
        breakdown: ((json['breakdown'] as List?) ?? [])
            .map((e) => PointsBreakdown.fromJson(e as Map<String, dynamic>))
            .toList(),
      );

  static PointsSummary empty() => PointsSummary(totalPoints: 0, everySpent: 100, breakdown: const []);
}

class PointsBreakdown {
  PointsBreakdown({required this.memberPromoId, required this.tier, required this.points});

  final int memberPromoId;
  final String tier;
  final int points;

  factory PointsBreakdown.fromJson(Map<String, dynamic> json) => PointsBreakdown(
        memberPromoId: _int(json['member_promo_id']),
        tier: (json['tier'] ?? '').toString(),
        points: _int(json['points']),
      );
}

int _int(dynamic v) => v is int ? v : int.tryParse('$v') ?? 0;
