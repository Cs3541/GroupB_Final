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
    List<JobData> cleanJob1 = [];
    List<int> duplicates = [];
    
    //deals with duplicate entries for the first database
    for (int i = 0; i < job.length; i++) {
      for (int j = 0; j < job.length; j++) {
        if (job[i].job.toLowerCase().replaceAll(' ', '') == job[j].job.toLowerCase().replaceAll(' ', '')
        && job[i] != job[j] && !duplicates.contains(j)) {
          if (potentialDupes.isEmpty){
          potentialDupes.add(job[i]);
          potentialDupes.add(job[j]);
          duplicates.add(i);
          duplicates.add(j);
          }
          else{
            potentialDupes.add(job[j]);
            duplicates.add(j);
          }
        }
      }
      if (potentialDupes.isNotEmpty) {
        cleanJob1.add(processDuplicates(potentialDupes));
        potentialDupes.clear();
      }
      else if (!duplicates.contains(i)){
        cleanJob1.add(job[i]);
      }
    }

    duplicates.clear();

    for (int i = 0; i < cleanJob1.length; i++) {
      matchingJobs.add(cleanJob1[i]);

      //Checks for matches between the first and second sets of jobData
      for (int j = 0; j < job2.length; j++) {
        if (cleanJob1[i].job.toLowerCase().replaceAll(' ', '') == job2[j].job.toLowerCase().replaceAll(' ', '')) {
          potentialDupes.add(job2[j]);
          duplicates.add(j);

        }
      }
      //combines duplicates into one entry, if there are any
      if (potentialDupes.isNotEmpty) {
        matchingJobs.add(processDuplicates(potentialDupes));
        potentialDupes.clear();
      }
      else if (potentialDupes.isEmpty && matchingJobs.contains(cleanJob1[i])) {
        //No Match Found Placeholder
        matchingJobs.add(JobData(company: '', score: -1.0, job: 'N/A', location: 'N/A', date: '', salary: 'N/A', id: -1));
      }
    }

    //adds all the parts of job2 that were missed during the previous section
    //Might turn this section off.
    for(int x = 0; x < job2.length; x++){
      if(!duplicates.contains(x)){
        matchingJobs.add(JobData(company: '', score: -1.0, job: 'N/A', location: 'N/A', date: '', salary: 'N/A', id: -1));
        matchingJobs.add(job2[x]);
      }
    }

    return matchingJobs;
  }

  //combines duplicate job entries by averaging the salaries
  JobData processDuplicates(List<JobData> jobs) {
    String lowestString = "I throw errors";
    String highestString = "I also throw errors";
    int lowestSalary = 0;
    int highestSalary = 0;
    //should also have something to track which sources were used for the average

    for (int i = 0; i < jobs.length; i++) {
      //Should start as '$100K - $158K (Glassdoor est.)'
      String salary = (jobs[i].salary?.toString() ?? '')
      .replaceAll('\$','')
      .replaceAll('(Glassdoor est.)','')
      .replaceAll('(Employer est.)', '')
      .replaceAll(' ', '')
      .trim();
      //Should be '100K-158K' by now, or '15.69PerHour'

      //adds "PerHour to the first split so it can be processed as an hourly wage"
      if (salary.contains("PerHour")){
      lowestString = salary.split('-').first;
      lowestString += "PerHour"; 
      
      highestString = salary.split('-').last;
      }
      else{
      // splits into '100K' and '158K'
      lowestString = salary.split('-').first;
      highestString = salary.split('-').last;

      }


      //If only one estimate is provided for the salary
      //Ex: $15.69 Per Hour (Employer est.) or $120K (Employer est.)
      if (lowestString == salary){
        highestString = lowestString;
      }


      //100000
      lowestSalary += convertSalaryStrings(lowestString);
      //158000
      highestSalary += convertSalaryStrings(highestString);


    }
    //Might want to do something to fix rounding losses
    lowestSalary = (lowestSalary/jobs.length).toInt();
    highestSalary = (highestSalary/jobs.length).toInt();

    //converts back into '$100K - $158K (Glassdoor est.)' and returns
    return JobData(company: '', score: -1.0, job: jobs[0].job, location: combineDupeLocations(jobs), date: '', 
    salary: "${convertSalaryInt(lowestSalary)} - ${convertSalaryInt(highestSalary)} (B Team est.)"
    , id: -1); //placeholder
  }


  //I think there's a bug with the math. check Software Engineer in Atlanta, GA.
  int convertSalaryStrings (String salary){
    int salAsInt = -9999999999999;
    
    if (salary.contains('K')){
      salary = salary.replaceAll('K','000');
      salAsInt = int.parse(salary);
    }
    else if (salary.contains('PerHour')){
      double hourlyToSal = double.parse(salary.replaceAll('PerHour', ''));
      
      // using 43 hours per week to convert into a salary https://devsdata.com/how-many-hours-do-software-engineers-work-life-balance-across-regions/
      hourlyToSal = hourlyToSal * 43;
      // Averaging 52 weeks a year      
      hourlyToSal = hourlyToSal * 52;

      salAsInt = hourlyToSal.round();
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
    //rounds the salary to the nearest $1000
    else if (salary >= 1000){
      double temp = salary/1000;
      stringSal = temp.toStringAsFixed(1);
      stringSal += 'K';
    }
    
    return "\$$stringSal";
  }

  String combineDupeLocations (List<JobData> jobs){
    String combinedLoc = '';
    String stateCountry = '';

    for (int i = 0; i < jobs.length; i++) {
      if (combinedLoc.isEmpty){
        combinedLoc += jobs[i].location.split(',').first;
        stateCountry += jobs[i].location.split(',').last;
      }
      else{
        //Prevents duplicate cities from polluting the location bar.
        if (!combinedLoc.contains(jobs[i].location.split(',').first)){
          combinedLoc += ' / ${jobs[i].location.split(',').first}';
        }
        //Prevents duplicate states/countries from polluting the location bar.
        if (!stateCountry.contains(jobs[i].location.split(',').last)){
          stateCountry += ', ${jobs[i].location.split(',').last}';
        }
      } 
    }

    return '$combinedLoc$stateCountry';
  }

}