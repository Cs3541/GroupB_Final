
import 'package:flutter/services.dart';
// ignore: unused_import
import 'package:csv/csv.dart';
import '../presenters/csv_parser.dart';

import '../models/job_record_model.dart';

class AIRiskPresenter {
  Future<List<JobRecord>> loadJobs() async {
    final csvText =
        await rootBundle.loadString('lib/CSV_Files/Future of Jobs AI Dataset sorted.csv');

    // ignore: no_leading_underscores_for_local_identifiers
    final CsvParser _csvParser = CsvParser();
    final rows = _csvParser.parseCsv(csvText);

    if (rows.isEmpty) return [];

    final headers =
        rows.first.map((header) => header.toString().trim()).toList();

    final jobs = <JobRecord>[];

    for (final row in rows.skip(1)) {
      if (row.length != headers.length) continue;
      final map = <String, dynamic>{};

      for (int i = 0; i < headers.length; i++) {
        map[headers[i]] = row[i];
      }

      jobs.add(JobRecord.fromMap(map));
    }

    return jobs;
  }

  List<String> getJobTitles(List<JobRecord> jobs) {
    final titles = jobs.map((job) => job.jobTitle).toSet().toList();

    titles.sort();
    return titles;
  }

  List<CountryJobSummary> filterJobsByTitle(
    List<JobRecord> jobs,
    String selectedJob,
  ) {
    final matchingJobs = jobs
        .where((job) => job.jobTitle == selectedJob)
        .toList();

    final Map<String, List<JobRecord>> groupedJobs = {};

    for (final job in matchingJobs) {
      groupedJobs.putIfAbsent(job.country, () => []);
      groupedJobs[job.country]!.add(job);
    }

    final results = <CountryJobSummary>[];

    groupedJobs.forEach((country, countryJobs) {
      // Calculate average AI risk score.
      final totalScore = countryJobs.fold<double>(
        0,
        (total, job) => total + job.aiRiskScore,
      );

      final averageScore = totalScore / countryJobs.length;

      // Find the most common AI risk category.
      final riskCounts = <String, int>{};

      for (final job in countryJobs) {
        riskCounts[job.aiRiskCategory] =
            (riskCounts[job.aiRiskCategory] ?? 0) + 1;
      }

      final mostCommonRisk = riskCounts.entries.reduce(
        (a, b) => a.value >= b.value ? a : b,
      );

      results.add(
        CountryJobSummary(
          country: country,
          averageAiRiskScore: averageScore,
          mostCommonRiskCategory: mostCommonRisk.key,
          recordCount: countryJobs.length,
        ),
      );
    });

    results.sort((a, b) => a.country.compareTo(b.country));

    return results;
  }
}
