import 'package:flutter/material.dart';
import '../models/job_data_model.dart';
import '../presenters/job_search_presenter.dart';

class JobSearchScreen extends StatefulWidget {
  const JobSearchScreen({super.key});

  @override
  State<JobSearchScreen> createState() => _JobSearchScreenState();
}

class _JobSearchScreenState extends State<JobSearchScreen> {
  final JobSearchPresenter _presenter = JobSearchPresenter();

  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadJobs();
  }

  Future<void> _loadJobs() async {
    await _presenter.loadCsv();

    if(mounted){
      setState(() {});
    }
  }

  Widget _buildJobCard(JobData job) {
    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: 12, 
        vertical: 6
        ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        title: Text(
          job.job, 
          style: const TextStyle(
            fontWeight: FontWeight.bold
              )
            ),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Company: ${job.company}'),
                  Text('Location: ${job.location}'),
                  Text('Date: ${job.date}'),
                  Text('Salary: ${job.salary}'),
                ]
              )
            )
        ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final jobs = _presenter.searchJobs(_searchQuery);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Job Search'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              }
            )
          ),
          Expanded(
            child: jobs.isEmpty
            ? Center(
              child: Text(_searchQuery.isEmpty
              ? 'No jobs available.'
              : 'No jobs found for "$_searchQuery".',
              textAlign: TextAlign.center,
              ),
            )
            : ListView.builder(
              itemCount: jobs.length,
              itemBuilder: (context, index) {
                return _buildJobCard(jobs[index]);
              }
            )
          )
        ]
      )
    );
  }
}