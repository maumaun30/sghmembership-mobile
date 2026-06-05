int _int(dynamic v) => v is int ? v : int.tryParse('$v') ?? 0;
String _str(dynamic v) => v == null ? '' : '$v';

/// Promotion banner (GET /promotions/feed, /promotions/{id}).
class Promotion {
  Promotion({
    required this.id,
    required this.title,
    this.image,
    this.validUntil,
    this.description,
  });

  final int id;
  final String title;
  final String? image;
  final String? validUntil;
  final String? description;

  factory Promotion.fromJson(Map<String, dynamic> j) => Promotion(
        id: _int(j['id']),
        title: _str(j['title']),
        image: j['image'] as String?,
        validUntil: j['valid_until'] as String?,
        description: j['description'] as String?,
      );
}

/// Partner outlet (GET /stores, /stores/{id}).
class Store {
  Store({required this.id, required this.name, this.group, this.image});

  final int id;
  final String name;
  final String? group;
  final String? image;

  factory Store.fromJson(Map<String, dynamic> j) => Store(
        id: _int(j['id']),
        name: _str(j['name']),
        group: j['group'] as String?,
        image: j['image'] as String?,
      );
}

/// Reward catalog item (GET /rewards/catalog, /rewards/{id}).
class Reward {
  Reward({
    required this.id,
    required this.name,
    required this.points,
    required this.isAffordable,
  });

  final int id;
  final String name;
  final int points;
  final bool isAffordable;

  factory Reward.fromJson(Map<String, dynamic> j) => Reward(
        id: _int(j['id']),
        name: _str(j['name']),
        points: _int(j['points']),
        isAffordable: j['is_affordable'] == true,
      );
}

/// Broadcast notification (GET /me/notifications).
class AppNotification {
  AppNotification({
    required this.id,
    required this.title,
    this.body,
    this.image,
    this.createdAt,
  });

  final int id;
  final String title;
  final String? body;
  final String? image;
  final String? createdAt;

  DateTime? get date => createdAt == null ? null : DateTime.tryParse(createdAt!);

  factory AppNotification.fromJson(Map<String, dynamic> j) => AppNotification(
        id: _int(j['id']),
        title: _str(j['title']),
        body: j['body'] as String?,
        image: j['image'] as String?,
        createdAt: j['created_at'] as String?,
      );
}

/// FAQ entry (GET /support/faqs).
class Faq {
  Faq({required this.id, required this.question, required this.answer});

  final int id;
  final String question;
  final String answer;

  factory Faq.fromJson(Map<String, dynamic> j) => Faq(
        id: _int(j['id']),
        question: _str(j['question']),
        answer: _str(j['answer']),
      );
}
