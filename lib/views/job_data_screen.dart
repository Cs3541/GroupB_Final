
import 'package:flutter/material.dart';

import '../presenters/job_data_presenter.dart';
import '../models/job_data_model.dart';

class JobDataScreen extends StatefulWidget {
  const JobDataScreen({super.key});

  @override
  State<JobDataScreen> createState() => _JobDataScreenState();
}

class _JobDataScreenState extends State<JobDataScreen> {
  final JobDataPresenter presenter = JobDataPresenter();

  final TextEditingController _searchController =
      TextEditingController();

  List<JobData> _searchResults = [];

  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadJobs();
  }

  Future<void> _loadJobs() async {
    try {
      await presenter.loadJobData();

      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _errorMessage = null;

        // Show every job immediately when the page opens.
        _searchResults = presenter.jobData;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _errorMessage = 'Could not load the job dataset: $error';
      });
    }
  }

  void _searchJobs(String query) {
    setState(() {
      if (query.trim().isEmpty) {
        // Clearing the search restores the full job list.
        _searchResults = presenter.jobData;
      } else {
        _searchResults = presenter.searchJobs(query);
      }
    });
  }

  String _formatSalary(Object? salary) {
    if (salary == null) {
      return 'Not specified';
    }

    if (salary is num) {
      return '${salary.toStringAsFixed(2)} per month';
    }

    final salaryText = salary.toString().trim();

    return salaryText.isEmpty
        ? 'Not specified'
        : '$salaryText per month';
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Career Search'),
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : _errorMessage != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Text(
                      _errorMessage!,
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
              : Column(
                  children: [
                    // Search bar
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: TextField(
                        controller: _searchController,
                        onChanged: _searchJobs,
                        decoration: InputDecoration(
                          hintText: 'Search for a job title...',
                          prefixIcon: const Icon(Icons.search),
                          suffixIcon: IconButton(
                            icon: const Icon(Icons.close),
                            onPressed: () {
                              _searchController.clear();
                              _searchJobs('');
                            },
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(5),
                          ),
                        ),
                      ),
                    ),

                    // Job listings
                    Expanded(
                      child: _searchResults.isEmpty
                          ? const Center(
                              child: Text(
                                'No jobs available.',
                              ),
                            )
                          : ListView.builder(
                              itemCount: _searchResults.length,
                              padding: const EdgeInsets.only(
                                bottom: 12,
                              ),
                              itemBuilder: (context, index) {
                                final job = _searchResults[index];

                                return Card(
                                  margin: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  child: ListTile(
                                    contentPadding:
                                        const EdgeInsets.all(16),
                                    title: Text(
                                      job.name,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    subtitle: Padding(
                                      padding: const EdgeInsets.only(
                                        top: 8,
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Experience: ${job.experienceLevel}',
                                          ),
                                          Text(
                                            'Education: ${job.educationLevel}',
                                          ),
                                          Text(
                                            'Salary: ${_formatSalary(job.salary)}',
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                ),
    );
  }
}
