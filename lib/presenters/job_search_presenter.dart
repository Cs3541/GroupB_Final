import '../models/job_data_model.dart';
import 'package:csv/csv.dart';
import 'package:flutter/services.dart';

class JobSearchPresenter {
  final List<JobData> jobs = [];
  final rows = CsvDecoder().convert("Software Engineer Salaries Cleaned.csv");


  Future<void> loadCsv() async {
    final csvString = await rootBundle.loadString('lib/CSV_Files/Software Engineer Salaries Cleaned.csv');
    final rows = CsvDecoder().convert(csvString);

    for(int i = 1; i < rows.length; i++) {
    final row = rows[i];
    jobs.add(JobData(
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

  List<JobData> searchJobs(String query) {
    if(query.toString().isEmpty) {
      return jobs;
    }
    final matchingJobs = jobs.where((job) {
      return job.job.toLowerCase().contains(query.toLowerCase()) ||
      job.company.toLowerCase().contains(query.toLowerCase()) ||
      job.location.toLowerCase().contains(query.toLowerCase());
    }).toList();
    return matchingJobs;
  }
  
  

}