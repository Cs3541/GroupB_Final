class AiJobRecord {
  final String jobTitle;
  final String country;
  final String experienceLevel;
  final String educationLevel;
  final int year;
  final double salary;
  final double aiRiskScore;
  final String primarySkill;
  final double skillDemandScore;
  final double jobOpenings;
  final String jobSurvivalClass;
  final String salaryBucket;
  final String aiRiskCategory;

  const AiJobRecord({
    required this.jobTitle,
    required this.country,
    required this.experienceLevel,
    required this.educationLevel,
    required this.year,
    required this.salary,
    required this.aiRiskScore,
    required this.primarySkill,
    required this.skillDemandScore,
    required this.jobOpenings,
    required this.jobSurvivalClass,
    required this.salaryBucket,
    required this.aiRiskCategory,
  });
}

class SoftwareJobListing {
  final String company;
  final double? companyScore;
  final String jobTitle;
  final String location;
  final String dateText;
  final DateTime? date;
  final double? salary;

  const SoftwareJobListing({
    required this.company,
    required this.companyScore,
    required this.jobTitle,
    required this.location,
    required this.dateText,
    required this.date,
    required this.salary,
  });
}