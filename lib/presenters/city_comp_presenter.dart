import '../models/job_data_model.dart';

class CityCompPresenter {
  final List<JobData> _jobData = [
    JobData(company: 'Company A', score: 5.0, job: 'Job A', city: 'City A', stateCountry: 'State A', date: '9d', salary: '\$50,000'),
    JobData(company: 'Company B', score: 3.4, job: 'Job B', city: 'City B', stateCountry: 'State B', date: '+30d', salary: '\$90,000'),
  ];

  List<JobData> get jobData => _jobData;

  List<JobData> filterByCity(String city) {
    return _jobData.where((job) => job.city == city).toList();
  }

  List<JobData> filterByJob(String job) {
    return _jobData.where((job) => job.job == job).toList();
  }

}