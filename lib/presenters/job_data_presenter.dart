
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';
import 'package:csv/csv.dart';

import '../models/job_data_model.dart';

class JobDataPresenter {
  final List<JobData> _jobData = [];

  List<JobData> get jobData => List.unmodifiable(_jobData);

  // Load the AI Career Search CSV dataset.
  Future<void> loadJobData() async {
    const csvPath =
        'lib/CSV_Files/Future of Jobs AI Dataset sorted.csv';

    final csvString = await rootBundle.loadString(csvPath);

    // Decode the CSV using csv package version 8.
    final rows = Csv().decode(csvString);
    final rows = const CsvDecoder().convert(csvString);

    if (rows.isEmpty) {
      _jobData.clear();
      return;
    }

    // Read and clean the CSV headers.
    final headers = rows.first.map((header) {
      return header
          .toString()
          .replaceAll('\uFEFF', '')
          .replaceAll('"', '')
          .trim()
          .toLowerCase();
    }).toList();

    debugPrint('CSV HEADERS FOUND: $headers');

    final titleIndex = headers.indexOf('job_title');
    final experienceIndex = headers.indexOf('experience_level');
    final educationIndex = headers.indexOf('education_level');
    final salaryIndex = headers.indexOf('salary');

    if (titleIndex == -1 ||
        experienceIndex == -1 ||
        educationIndex == -1 ||
        salaryIndex == -1) {
      throw Exception(
        'The CSV is missing required columns. Found: $headers',
      );
    }

    _jobData.clear();

    final requiredIndex = [
      titleIndex,
      experienceIndex,
      educationIndex,
      salaryIndex,
    ].reduce((int a, int b) => a > b ? a : b);

    for (final row in rows.skip(1)) {
      if (row.length <= requiredIndex) {
        continue;
      }

      final job = JobData(
        name: row[titleIndex].toString().trim(),
        experienceLevel: row[experienceIndex].toString().trim(),
        educationLevel: row[educationIndex].toString().trim(),
        salary: double.tryParse(
              row[salaryIndex].toString().trim(),
            ) ??
            0.0,
      );

      if (job.name.isNotEmpty) {
        _jobData.add(job);
      }
    }

    debugPrint('JOBS LOADED: ${_jobData.length}');
  }

  // Search job titles.
  List<JobData> searchJobs(String searchText) {
    final query = searchText.trim().toLowerCase();

    if (query.isEmpty) {
      return [];
    }

    return _jobData.where((job) {
      return job.name.toLowerCase().contains(query);
    }).toList();
  }
}
