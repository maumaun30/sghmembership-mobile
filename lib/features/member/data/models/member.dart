/// Customer profile from GET /api/v1/me.
class Member {
  Member({
    required this.id,
    required this.accountNo,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.contactNo,
    this.address,
    this.cityName,
    this.provinceName,
    this.photo,
    this.statusId,
  });

  final int id;
  final String accountNo;
  final String firstName;
  final String lastName;
  final String email;
  final String contactNo;
  final String? address;
  final String? cityName;
  final String? provinceName;
  final String? photo;
  final int? statusId;

  String get fullName => '$firstName $lastName'.trim();

  String get initials {
    final f = firstName.isNotEmpty ? firstName[0] : '';
    final l = lastName.isNotEmpty ? lastName[0] : '';
    return '$f$l'.toUpperCase();
  }

  factory Member.fromJson(Map<String, dynamic> json) {
    // Tolerates both snake_case API shapes used across me/* endpoints.
    return Member(
      id: _int(json['id']),
      accountNo: _str(json['account_no']),
      firstName: _str(json['member_fname'] ?? json['first_name']),
      lastName: _str(json['member_lname'] ?? json['last_name']),
      email: _str(json['member_email'] ?? json['email']),
      contactNo: _str(json['member_contactno'] ?? json['phone']),
      address: json['member_address'] as String?,
      cityName: json['city_name'] as String?,
      provinceName: json['province_name'] as String?,
      photo: json['member_photo'] as String?,
      statusId: json['member_status_id'] == null ? null : _int(json['member_status_id']),
    );
  }
}

int _int(dynamic v) => v is int ? v : int.tryParse('$v') ?? 0;
String _str(dynamic v) => v == null ? '' : '$v';
