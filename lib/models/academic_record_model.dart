class AcademicRecordModel {
  final int? recordId;
  final int studentId;
  final String? studentName; // Joined from students table
  final String? studentEmail; // Joined from students table
  final String? educationLevel; // Joined from students table
  final String semester;
  final String subjectsSummary;
  final int totalSubjects;
  final int totalCredits;
  final double calculatedGpa;
  final int recommendedHours;
  final String eligibilityStatus;
  final String createdAt;

  AcademicRecordModel({
    this.recordId,
    required this.studentId,
    this.studentName,
    this.studentEmail,
    this.educationLevel,
    this.semester = 'Semester 1',
    this.subjectsSummary = '',
    required this.totalSubjects,
    required this.totalCredits,
    required this.calculatedGpa,
    required this.recommendedHours,
    required this.eligibilityStatus,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'record_id': recordId,
      'student_id': studentId,
      'semester': semester,
      'subjects_summary': subjectsSummary,
      'total_subjects': totalSubjects,
      'total_credits': totalCredits,
      'calculated_gpa': calculatedGpa,
      'recommended_hours': recommendedHours,
      'eligibility_status': eligibilityStatus,
      'created_at': createdAt,
    };
  }

  factory AcademicRecordModel.fromMap(Map<String, dynamic> map) {
    return AcademicRecordModel(
      recordId: map['record_id'],
      studentId: map['student_id'],
      studentName: map['student_name'] as String?,
      studentEmail: map['student_email'] as String?,
      educationLevel: map['education_level'] as String?,
      semester: (map['semester'] as String?) ?? 'Semester 1',
      subjectsSummary: (map['subjects_summary'] as String?) ?? '',
      totalSubjects: map['total_subjects'],
      totalCredits: map['total_credits'],
      calculatedGpa: (map['calculated_gpa'] as num).toDouble(),
      recommendedHours: map['recommended_hours'],
      eligibilityStatus: map['eligibility_status'],
      createdAt: map['created_at'],
    );
  }
}
