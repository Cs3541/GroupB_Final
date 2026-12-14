
import 'package:flutter/services.dart';
import 'package:csv/csv.dart';

import '../models/career_insights_model.dart';

class CareerInsightsPresenter {
  static const String aiDatasetPath =
      'lib/CSV_Files/Future of Jobs AI Dataset sorted.csv';
  static const String softwareDatasetPath =
      'lib/CSV_Files/Software Engineer Salaries Cleaned.csv';

  Future<CareerInsightsData> loadInsights() async {
    final aiCsv = await rootBundle.loadString(aiDatasetPath);
    final softwareCsv = await rootBundle.loadString(softwareDatasetPath);

    final aiRows = Csv().decode(aiCsv);
    final softwareRows = Csv().decode(softwareCsv);

    return CareerInsightsData(
      aiJobs: _parseAiJobs(aiRows),
      softwareListings: _parseSoftwareListings(softwareRows),
    );
  }

  List<AiJobRecord> _parseAiJobs(List<List<dynamic>> rows) {
    if (rows.length < 2) return [];

    final headers = _cleanHeaders(rows.first);
    final title = _index(headers, ['job_title', 'job title']);
    final country = _index(headers, ['country']);
    final experience = _index(headers, ['experience_level', 'experience level']);
    final education = _index(headers, ['education_level', 'education level']);
    final year = _index(headers, ['year']);
    final salary = _index(headers, ['salary']);
    final risk = _index(headers, ['ai_risk_score', 'ai risk score']);
    final skill = _index(headers, ['primary_skill', 'primary skill']);
    final demand = _index(headers, ['skill_demand_score', 'skill demand score']);
    final openings = _index(headers, ['job_openings', 'job openings']);
    final survival = _index(headers, ['job_survival_class', 'job survival class']);
    final salaryBucket = _index(headers, ['salary_bucket', 'salary bucket']);
    final riskCategory = _index(headers, ['ai_risk_category', 'ai risk category']);

    if ([title, salary, risk, demand, openings].any((i) => i == -1)) {
      throw FormatException(
        'The AI dataset is missing one or more required columns. '
        'Found headers: ${headers.join(', ')}',
      );
    }

    final jobs = <AiJobRecord>[];

    for (final row in rows.skip(1)) {
      if (row.length <= title) continue;

      final jobTitle = _value(row, title);
      if (jobTitle.isEmpty) continue;

      jobs.add(AiJobRecord(
        jobTitle: jobTitle,
        country: _value(row, country),
        experienceLevel: _value(row, experience),
        educationLevel: _value(row, education),
        year: _number(_value(row, year)).round(),
        salary: _number(_value(row, salary)),
        aiRiskScore: _number(_value(row, risk)),
        primarySkill: _value(row, skill),
        skillDemandScore: _number(_value(row, demand)),
        jobOpenings: _number(_value(row, openings)),
        jobSurvivalClass: _value(row, survival),
        salaryBucket: _value(row, salaryBucket),
        aiRiskCategory: _value(row, riskCategory),
      ));
    }

    return jobs;
  }

  List<SoftwareJobListing> _parseSoftwareListings(
      List<List<dynamic>> rows) {
    if (rows.length < 2) return [];

    final headers = _cleanHeaders(rows.first);
    final company = _index(headers, ['company', 'company_name', 'company name']);
    final score = _index(headers, ['company_score', 'company score', 'rating']);
    final title = _index(headers, ['job_title', 'job title', 'title']);
    final location = _index(headers, [
      'city_state_country',
      'city, state/country',
      'location',
      'city'
    ]);
    final date = _index(headers, [
      'date',
      'listing_date',
      'listing date',
      'posted'
    ]);
    final salary = _index(headers, [
      'salary',
      'salary_estimate',
      'salary estimate'
    ]);

    if (title == -1) {
      throw FormatException(
        'The software-engineering dataset needs a Job Title column. '
        'Found headers: ${headers.join(', ')},',
      );
    }

    final listings = <SoftwareJobListing>[];

    for (final row in rows.skip(1)) {
      if (row.length <= title) continue;

      final jobTitle = _value(row, title);
      if (jobTitle.isEmpty) continue;

      final dateText = _value(row, date);

      listings.add(SoftwareJobListing(
        company: _value(row, company),
        companyScore:
            score == -1 ? null : _nullableNumber(_value(row, score)),
        jobTitle: jobTitle,
        location: _value(row, location),
        dateText: dateText,
        date: DateTime.tryParse(dateText),
        salary: salary == -1 ? null : _nullableNumber(_value(row, salary)),
      ));
    }

    return listings;
  }

  List<String> _cleanHeaders(List<dynamic> row) => row.map((cell) {
        return cell
            .toString()
            .replaceAll('\uFEFF', '')
            .replaceAll('"', '')
            .trim()
            .toLowerCase()
            .replaceAll(RegExp(r'\s+'), ' ');
      }).toList();

  int _index(List<String> headers, List<String> names) {
    for (final name in names) {
      final index = headers.indexOf(name.toLowerCase());
      if (index != -1) return index;
    }
    return -1;
  }

  String _value(List<dynamic> row, int index) {
    if (index < 0 || index >= row.length) return '';
    return row[index].toString().trim();
  }

  double _number(String value) => _nullableNumber(value) ?? 0;

  double? _nullableNumber(String value) {
    if (value.trim().isEmpty) return null;

    final cleaned = value
        .replaceAll(',', '')
        .replaceAll(r'$', '')
        .trim();

    final match = RegExp(r'-?\d+(?:\.\d+)?').firstMatch(cleaned);

    if (match == null) return null;

    var result = double.tryParse(match.group(0)!);

    if (result == null) return null;

    final remainingText = cleaned.substring(match.end).trimLeft();

    if (RegExp(r'^k\b', caseSensitive: false)
        .hasMatch(remainingText)) {
      result *= 1000;
    } else if (RegExp(r'^m\b', caseSensitive: false)
        .hasMatch(remainingText)) {
      result *= 1000000;
    }

    return result;
  }
}

class CareerInsightsData {
  final List<AiJobRecord> aiJobs;
  final List<SoftwareJobListing> softwareListings;

  const CareerInsightsData({
    required this.aiJobs,
    required this.softwareListings,
  });

  double get averageAiRisk =>
      _average(aiJobs.map((job) => job.aiRiskScore));

  double get averageAiSalary =>
      _average(aiJobs.map((job) => job.salary));

  double get averageSkillDemand =>
      _average(aiJobs.map((job) => job.skillDemandScore));

  double get averageSoftwareSalary =>
      _average(softwareListings
          .where((job) => job.salary != null)
          .map((job) => job.salary!));

  double get averageCompanyScore =>
      _average(softwareListings
          .where((job) => job.companyScore != null)
          .map((job) => job.companyScore!));

  Map<String, double> averageRiskByExperience() =>
      _averageBy(
        aiJobs,
        (job) => job.experienceLevel,
        (job) => job.aiRiskScore,
      );

  Map<String, double> averageSalaryByRisk() =>
      _averageBy(
        aiJobs,
        (job) => job.aiRiskCategory,
        (job) => job.salary,
      );

  Map<String, double> averageDemandBySurvival() =>
      _averageBy(
        aiJobs,
        (job) => job.jobSurvivalClass,
        (job) => job.skillDemandScore,
      );

  Map<String, double> averageOpeningsByRisk() =>
      _averageBy(
        aiJobs,
        (job) => job.aiRiskCategory,
        (job) => job.jobOpenings,
      );

  // Count jobs according to their skill demand score.
  Map<String, double> skillDemandCountsByRange() {
    final counts = <String, double>{
      '70–79': 0,
      '80–89': 0,
      '90–99': 0,
      'Above 99': 0,
    };

    for (final job in aiJobs) {
      final score = job.skillDemandScore;

      if (score >= 70 && score < 80) {
        counts['70–79'] = counts['70–79']! + 1;
      } else if (score >= 80 && score < 90) {
        counts['80–89'] = counts['80–89']! + 1;
      } else if (score >= 90 && score <= 99) {
        counts['90–99'] = counts['90–99']! + 1;
      } else if (score > 99) {
        counts['Above 99'] = counts['Above 99']! + 1;
      }
    }

    return counts;
  }

  Map<String, int> listingsByCompany() {
    final result = <String, int>{};

    for (final listing in softwareListings) {
      final company = listing.company.trim().isEmpty
          ? 'Unknown company'
          : listing.company.trim();

      result[company] = (result[company] ?? 0) + 1;
    }

    return result;
  }

  List<CorrelationResult> get correlations {
    final results = <CorrelationResult>[
      _correlation(
        'AI risk and salary',
        aiJobs.map((j) => j.aiRiskScore).toList(),
        aiJobs.map((j) => j.salary).toList(),
      ),
      _correlation(
        'AI risk and job openings',
        aiJobs.map((j) => j.aiRiskScore).toList(),
        aiJobs.map((j) => j.jobOpenings).toList(),
      ),
      _correlation(
        'Skill demand and salary',
        aiJobs.map((j) => j.skillDemandScore).toList(),
        aiJobs.map((j) => j.salary).toList(),
      ),
      _correlation(
        'Skill demand and job openings',
        aiJobs.map((j) => j.skillDemandScore).toList(),
        aiJobs.map((j) => j.jobOpenings).toList(),
      ),
    ];

    return results.where((item) => item.value != null).toList();
  }

  static double _average(Iterable<double> values) {
    final list = values.toList();

    if (list.isEmpty) return 0;

    return list.reduce((a, b) => a + b) / list.length;
  }

  static Map<String, double> _averageBy<T>(
    List<T> items,
    String Function(T) group,
    double Function(T) value,
  ) {
    final totals = <String, double>{};
    final counts = <String, int>{};

    for (final item in items) {
      final key = group(item).trim().isEmpty ? 'Unknown' : group(item);

      totals[key] = (totals[key] ?? 0) + value(item);
      counts[key] = (counts[key] ?? 0) + 1;
    }

    final result = <String, double>{};

    for (final key in totals.keys) {
      result[key] = totals[key]! / counts[key]!;
    }

    return result;
  }

  static CorrelationResult _correlation(
    String label,
    List<double> x,
    List<double> y,
  ) {
    final count = x.length < y.length ? x.length : y.length;

    if (count < 2) {
      return CorrelationResult(label: label, value: null);
    }

    final meanX = _average(x.take(count));
    final meanY = _average(y.take(count));

    double numerator = 0;
    double sumX = 0;
    double sumY = 0;

    for (var i = 0; i < count; i++) {
      final dx = x[i] - meanX;
      final dy = y[i] - meanY;

      numerator += dx * dy;
      sumX += dx * dx;
      sumY += dy * dy;
    }

    final denominator = (sumX * sumY).sqrt();

    if (denominator == 0) {
      return CorrelationResult(label: label, value: null);
    }

    return CorrelationResult(
      label: label,
      value: numerator / denominator,
    );
  }
}

class CorrelationResult {
  final String label;
  final double? value;

  const CorrelationResult({
    required this.label,
    required this.value,
  });
}

extension on double {
  double sqrt() {
    if (this <= 0) return 0;

    var guess = this;

    for (var i = 0; i < 12; i++) {
      guess = (guess + this / guess) / 2;
    }

    return guess;
  }
}
