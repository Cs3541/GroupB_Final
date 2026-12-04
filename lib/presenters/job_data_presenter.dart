import '../models/job_data_model.dart';

class JobDataPresenter {
  final List<JobData> _jobData = [];

  List<JobData> get jobData => _jobData;

  void addJobData(String name, String? description) {
    _jobData.add(JobData(name: name, description: description));
  }
}