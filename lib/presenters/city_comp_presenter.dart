import '../models/job_data_model.dart';
import 'package:csv/csv.dart';
import 'package:flutter/services.dart';


class CityCompPresenter {
  final List<JobData> _jobData = [];

  Future<void> loadCsv() async {
    final csvString = await rootBundle.loadString('lib/CSV_Files/Software Engineer Salaries Cleaned.csv');
    final rows = CsvDecoder().convert(csvString);

    for(int i = 1; i < rows.length; i++) {
    final row = rows[i];
    _jobData.add(JobData(
      company: row[0] as String,
      score: double.tryParse(row[1].toString()),
      job: row[2] as String,
      location: row[3] as String,
      date: row[4] as String,
      salary: row[5] as String,
      id: i,
    ));
    }
  }

  List<JobData> searchJobsByLocation(String query) {
    if(query.toString().isEmpty) {
      return _jobData;
    }
    final matchingJobs = _jobData.where((job) {
      return job.location.toLowerCase().contains(query.toLowerCase());
    }).toList();
    return matchingJobs;
  }

}