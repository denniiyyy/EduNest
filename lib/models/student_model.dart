class StudentModel {
  final int? studentId;
  final String name;
  final String email;
  final String educationLevel;
  final String createdAt;

  StudentModel({
    this.studentId,
    required this.name,
    required this.email,
    required this.educationLevel,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'student_id': studentId,
      'name': name,
      'email': email,
      'education_level': educationLevel,
      'created_at': createdAt,
    };
  }

  factory StudentModel.fromMap(Map<String, dynamic> map) {
    return StudentModel(
      studentId: map['student_id'],
      name: map['name'],
      email: map['email'],
      educationLevel: map['education_level'],
      createdAt: map['created_at'],
    );
  }
}
