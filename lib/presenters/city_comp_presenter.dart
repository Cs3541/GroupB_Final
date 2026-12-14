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


  List<JobData> searchJobs(String location, String jobTitle) {
    //If the user did not enter a location, return nothing
    if(location.toString().isEmpty) {
      return [];
    }
    //If the user entered a job title, filter by both location and job title
    if(jobTitle.toString().isNotEmpty) {
    final matchingJobs = _jobData.where((job) {
      return job.job.toLowerCase().contains(jobTitle.toLowerCase()) 
      && job.location.toLowerCase().contains(location.toLowerCase());
    }).toList();

    return matchingJobs;
    }
    //filters by location only
    final matchingJobs = _jobData.where((job) {
      return job.location.toLowerCase().contains(location.toLowerCase());
    }).toList();
    return matchingJobs;
  }
  

  List<JobData> matchJobs(List<JobData> job, List<JobData> job2) {
    List<JobData> matchingJobs = [];
    List<JobData> potentialDupes = [];
    
    for (int i = 0; i < job.length; i++) {
      matchingJobs.add(job[i]);
      
      for (int j = 0; j < job2.length; j++) {
        if (job[i].job.toLowerCase() == job2[j].job.toLowerCase()) {
          potentialDupes.add(job2[j]);
        }
      }
      //combines duplicates into one entry, if there are any
      if (potentialDupes.isNotEmpty) {
        matchingJobs.add(processDuplicates(potentialDupes));
        potentialDupes.clear();
      }
      else if (potentialDupes.isEmpty && !matchingJobs.contains(job[i])) {
        //No Match Found Placeholder
        matchingJobs.add(JobData(company: '', score: -1.0, job: 'N/A', location: 'N/A', date: '', salary: 'N/A', id: -1));
      }
    }
    return matchingJobs;
  }

  //combines duplicate job entries by averaging the salaries
  //potential error if hourly and yearly salaries are mixed
  JobData processDuplicates(List<JobData> jobs) {

    int lowestSalary = 0;
    int highestSalary = 0;
    //should also have something to track which sources were used for the averag

    for (int i = 0; i < jobs.length; i++) {
      //Should start as '$100K - $158K (Glassdoor est.)'
      String salary = jobs[i].salary.toString()
        .replaceAll('\$', '')
        .replaceAll(' (Glassdoor est.)', '')
        .replaceAll(' (Employer est.)', '')
        .trim();
      //Should be '100K-158K' by now, or '15.69PerHour'

      // splits into '100K' and '158K'
      String lowestString = salary.split('-').first;

      //If only one estimate is provided for the salary
      
      //Ex: $15.69 Per Hour (Employer est.) or $120K (Employer est.)
      if (lowestString == salary){
      //Is something actually needed here
      }

      String highestString = salary.split('-').last;

      //100000
      lowestSalary += convertSalaryStrings(lowestString);
      //158000
      highestSalary += convertSalaryStrings(highestString);


    }
    //Might want to do something to fix rounding losses
    lowestSalary = (lowestSalary/jobs.length).toInt();
    highestSalary = (highestSalary/jobs.length).toInt();

    //converts back into '$100K - $158K (Glassdoor est.)' and returns
    return JobData(company: '', score: -1.0, job: jobs[0].job, location: jobs[0].location, date: '', 
    salary: "${convertSalaryInt((lowestSalary/jobs.length).toInt())}) - ${convertSalaryInt((highestSalary/jobs.length).toInt())} (B Team est.)"
    , id: -1); //placeholder
  }

  int convertSalaryStrings (String salary){
    int salAsInt = -9999999999999;
    
    if (salary.contains('K')){
      salAsInt = int.parse(salary.replaceAll('k','000'));
    }
    else if (salary.contains('PerHour')){
      // woe upon the coder who must code me


    }
    else {
      salAsInt = int.parse(salary);
    }
    
    return salAsInt;
  }

  String convertSalaryInt (int salary){
    String stringSal = salary.toString();
    
    if (stringSal.contains('000')){
      stringSal = stringSal.replaceAll('000', 'K');
    }
    
    return "\$$stringSal";
  }

}