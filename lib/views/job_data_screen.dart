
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

  // Load job data from CSV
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
        _errorMessage =
            'Could not load the job dataset: $error';
      });
    }
  }

  // Search jobs by title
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

  // Format salary information
  String _formatSalary(Object? salary) {
    if (salary == null) {
      return 'Not available';
    }

    if (salary is num) {
      return '\$${salary.toStringAsFixed(2)}';
    }

    return salary.toString();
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
                    // Search bar
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: TextField(
                        controller: _searchController,
                        onChanged: _searchJobs,
                        decoration: InputDecoration(
                          hintText:
                              'Search for a job title...',
                          prefixIcon:
                              const Icon(Icons.search),

                          suffixIcon: IconButton(
                            icon: const Icon(Icons.close),
                            onPressed: () {
                              _searchController.clear();
                              _searchJobs('');
                            },
                          ),

                          border: OutlineInputBorder(
                            borderRadius:
                                BorderRadius.circular(12),
                            borderRadius: BorderRadius.circular(5),
                          ),
                        ),
                      ),
                    ),

                    // Search results
                    // Job listings
                    Expanded(
                      child: _searchController.text
                              .trim()
                              .isEmpty

                      child: _searchResults.isEmpty
                          ? const Center(
                              child: Text(
                                'Enter a job title to find career information.',
                                textAlign: TextAlign.center,
                              ),
                            )

                          : _searchResults.isEmpty
                              ? const Center(
                                  child: Text(
                                    'No matching jobs found. Try another title.',
                                  ),
                                )

                              : ListView.builder(
                                  padding:
                                      const EdgeInsets.symmetric(
                                    horizontal: 16,
                                  ),

                                  itemCount:
                                      _searchResults.length,

                                  itemBuilder: (context, index) {
                                    final job =
                                        _searchResults[index];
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
                                      margin:
                                          const EdgeInsets.only(
                                        bottom: 12,
                                      ),
                                      elevation: 3,

                                      child: Padding(
                                        padding:
                                            const EdgeInsets.all(16),

                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,

                                          children: [

                                            // Job title
                                            Text(
                                              job.name,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .titleLarge
                                                  ?.copyWith(
                                                    fontWeight:
                                                        FontWeight.bold,
                                                  ),
                                            ),

                                            const SizedBox(height: 12),

                                            // Experience level
                                            _buildInfoRow(
                                              Icons.work_outline,
                                              'Experience Level',
                                              job.experienceLevel,
                                            ),

                                            const SizedBox(height: 8),

                                            // Education requirement
                                            _buildInfoRow(
                                              Icons.school_outlined,
                                              'Education Requirement',
                                              job.educationLevel,
                                            ),

                                            const SizedBox(height: 8),

                                            // Salary
                                            _buildInfoRow(
                                              Icons.attach_money,
                                              'Salary',
                                              _formatSalary(job.salary),
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ),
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

  // Build individual job information rows
  Widget _buildInfoRow(
    IconData icon,
    String label,
    String value,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        Icon(icon, size: 20),

        const SizedBox(width: 8),

        Expanded(
          child: RichText(
            text: TextSpan(
              style: DefaultTextStyle.of(context).style,

              children: [
                TextSpan(
                  text: '$label: ',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),

                TextSpan(text: value),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
