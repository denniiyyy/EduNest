class StudentModel {
  final int? studentId;
  final String name;
  final String studentCode;
  final String educationLevel;
  final String createdAt;

  StudentModel({
    this.studentId,
    required this.name,
    required this.studentCode,
    required this.educationLevel,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'student_id': studentId,
      'name': name,
      'student_code': studentCode,
      'education_level': educationLevel,
      'created_at': createdAt,
    };
  }

  factory StudentModel.fromMap(Map<String, dynamic> map) {
    return StudentModel(
      studentId: map['student_id'],
      name: map['name'],
      studentCode: (map['student_code'] as String?) ?? '',
      educationLevel: map['education_level'],
      createdAt: map['created_at'],
    );
  }
}
