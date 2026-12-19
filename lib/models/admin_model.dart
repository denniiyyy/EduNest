class AdminModel {
  final int? adminId;
  final String username;
  final String passwordHash;
  final String fullName;

  AdminModel({
    this.adminId,
    required this.username,
    required this.passwordHash,
    required this.fullName,
  });

  Map<String, dynamic> toMap() {
    return {
      'admin_id': adminId,
      'username': username,
      'password_hash': passwordHash,
      'full_name': fullName,
    };
  }

  factory AdminModel.fromMap(Map<String, dynamic> map) {
    return AdminModel(
      adminId: map['admin_id'],
      username: map['username'],
      passwordHash: map['password_hash'],
      fullName: map['full_name'],
    );
  }
}
