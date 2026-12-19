class LearningResourceModel {
  final int? resourceId;
  final int adminId;
  final String title;
  final String author;
  final String category;
  final String description;
  final String createdAt;

  LearningResourceModel({
    this.resourceId,
    required this.adminId,
    required this.title,
    required this.author,
    required this.category,
    required this.description,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'resource_id': resourceId,
      'admin_id': adminId,
      'title': title,
      'author': author,
      'category': category,
      'description': description,
      'created_at': createdAt,
    };
  }

  factory LearningResourceModel.fromMap(Map<String, dynamic> map) {
    return LearningResourceModel(
      resourceId: map['resource_id'],
      adminId: map['admin_id'],
      title: map['title'],
      author: map['author'],
      category: map['category'],
      description: map['description'],
      createdAt: map['created_at'],
    );
  }
}
