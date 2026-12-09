class JobData {
  // AI Career Search fields
  final String name;
  final String experienceLevel;
  final String educationLevel;

  // Teammate's job search fields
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
}