
class JobData {
  final String name;
  final String experienceLevel;
  final String educationLevel;
  final String company;
  final double? score;
  final String job;
  final String location;
  final String date;
  final Object? salary;
  final int id;
  final String? description;

  JobData({
    this.name = '',
    this.experienceLevel = 'Not specified',
    this.educationLevel = 'Not specified',
    this.company = '',
    this.score,
    this.job = '',
    this.location = '',
    this.date = '',
    this.salary,
    this.id = 0,
    this.description,
  });

  factory JobData.fromCsv(Map<String, String> row) {
    return JobData(
      name: row['job_title'] ?? '',
      experienceLevel:
          row['experience_level'] ?? 'Not specified',
      educationLevel:
          row['education_level'] ?? 'Not specified',
      salary: double.tryParse(row['salary'] ?? '') ?? 0.0,
    );
  }
}
