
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
      _searchResults = presenter.searchJobs(query);
    });
  }

  String _formatSalary(Object? salary) {
    if (salary == null) {
      return 'Not specified';
    }

    if (salary is num) {
      return '\$${salary.toStringAsFixed(2)}';
    }

    final salaryText = salary.toString().trim();

    return salaryText.isEmpty
        ? 'Not specified'
        : salaryText;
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
        centerTitle: false,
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
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),

                    // Search results
                    Expanded(
                      child: _searchController.text.trim().isEmpty
                          ? const Center(
                              child: Text(
                                'Search for a job title to see results.',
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
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 4,
                                  ),
                                  itemCount: _searchResults.length,
                                  itemBuilder: (context, index) {
                                    final job = _searchResults[index];

                                    return Card(
                                      margin: const EdgeInsets.only(
                                        bottom: 12,
                                      ),
                                      elevation: 2,
                                      shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(14),
                                      ),
                                      child: Padding(
                                        padding: const EdgeInsets.all(16),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            // Job title
                                            Text(
                                              job.name,
                                              style: const TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),

                                            const SizedBox(height: 10),

                                            // Experience
                                            _buildInfo(
                                              'Experience Level',
                                              job.experienceLevel,
                                            ),

                                            // Education
                                            _buildInfo(
                                              'Education Requirement',
                                              job.educationLevel,
                                            ),

                                            // Salary
                                            _buildInfo(
                                              'Salary',
                                              _formatSalary(double.tryParse(job.salary.toString()) ?? 0),
                                            ),
                                          ],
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

  Widget _buildInfo(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Text(
        '$label: $value',
        style: TextStyle(
          fontSize: 14,
          color: Colors.grey.shade700,
          height: 1.4,
        ),
      ),
    );
  }
}
