import '../models/job_trends_model.dart';

class JobTrendPresenter {
  final List<JobTrend> _jobTrends = [];

  List<JobTrend> get jobTrends => _jobTrends;

  void addJobTrend(String title) {
    if (title.trim().isNotEmpty) {
      _jobTrends.add(JobTrend(title: title));
    }
  }

  void toggleCompleted(int index) {
      _jobTrends[index].isCompleted = !_jobTrends[index].isCompleted;
  }
}