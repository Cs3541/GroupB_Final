
class JobRecord {
  final String jobTitle;
  final String country;
  final double aiRiskScore;
  final String aiRiskCategory;

  JobRecord({
    required this.jobTitle,
    required this.country,
    required this.aiRiskScore,
    required this.aiRiskCategory,
  });

  factory JobRecord.fromMap(Map<String, dynamic> map) {
    return JobRecord(
      jobTitle: map['job_title'].toString(),
      country: map['country'].toString(),
      aiRiskScore: double.parse(map['ai_risk_score'].toString()),
      aiRiskCategory: map['ai_risk_category'].toString(),
    );
  }
}

class CountryJobSummary {
  final String country;
  final double averageAiRiskScore;
  final String mostCommonRiskCategory;
  final int recordCount;

  CountryJobSummary({
    required this.country,
    required this.averageAiRiskScore,
    required this.mostCommonRiskCategory,
    required this.recordCount,
  });
}
