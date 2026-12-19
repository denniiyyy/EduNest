class AcademicRecordModel {
  final int? recordId;
  final int studentId;
  final String? studentName; // Joined from students table for display
  final String semester;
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
    this.semester = 'Semester 1',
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
      studentName: map['student_name'],
      semester: (map['semester'] as String?) ?? 'Semester 1',
      totalSubjects: map['total_subjects'],
      totalCredits: map['total_credits'],
      calculatedGpa: (map['calculated_gpa'] as num).toDouble(),
      recommendedHours: map['recommended_hours'],
      eligibilityStatus: map['eligibility_status'],
      createdAt: map['created_at'],
    );
  }
}
