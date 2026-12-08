
class JobData {
  final String name;
  final String experienceLevel;
  final String educationLevel;
  final double salary;

  JobData({
    required this.name,
    required this.experienceLevel,
    required this.educationLevel,
    required this.salary,
  });

  factory JobData.fromCsv(Map<String, String> row) {
    return JobData(
      name: row['job_title'] ?? '',
      experienceLevel: row['experience_level'] ?? 'Not specified',
      educationLevel: row['education_level'] ?? 'Not specified',
      salary: double.tryParse(row['salary'] ?? '') ?? 0.0,
    );
  }
}
