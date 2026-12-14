
import 'package:flutter/material.dart';

import '../models/job_record_model.dart';
import '../presenters/ai_risk_presenter.dart';

class AIRiskScreen extends StatefulWidget {
  const AIRiskScreen({super.key});

  @override
  State<AIRiskScreen> createState() => _AIRiskScreenState();
}

class _AIRiskScreenState extends State<AIRiskScreen> {
  final AIRiskPresenter _presenter = AIRiskPresenter();

  List<JobRecord> _jobs = [];
  List<String> _jobTitles = [];
  List<CountryJobSummary> _results = [];

  String? _selectedJob;

  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadJobs();
  }

  Future<void> _loadJobs() async {
    try {
      final jobs = await _presenter.loadJobs();

      if (!mounted) return;

      final titles = _presenter.getJobTitles(jobs);

      setState(() {
        _jobs = jobs;
        _jobTitles = titles;
        _selectedJob = titles.isNotEmpty ? titles.first : null;

        if (_selectedJob != null) {
          _results = _presenter.filterJobsByTitle(
            _jobs,
            _selectedJob!,
          );
        }

        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _errorMessage = 'Unable to load the job dataset: $e';
        _isLoading = false;
      });
    }
  }

  void _filterJobs(String? jobTitle) {
    if (jobTitle == null) return;

    setState(() {
      _selectedJob = jobTitle;
      _results = _presenter.filterJobsByTitle(
        _jobs,
        jobTitle,
      );
    });
  }

  Color _getRiskColor(String category) {
    switch (category) {
      case 'Low Risk':
        return Colors.green;
      case 'Medium Risk':
        return Colors.orange;
      case 'High Risk':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Risk Analysis'),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
              ? Center(child: Text(_errorMessage!))
              : _jobTitles.isEmpty
                  ? const Center(child: Text('No jobs found.'))
                  : _buildJobSearch(),

    );
  }

  Widget _buildJobSearch() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Find Jobs by Title',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          const Text(
            'Select a job to compare its AI risk across countries.',
          ),

          const SizedBox(height: 20),

          DropdownButtonFormField<String>(
            // ignore: deprecated_member_use
            value: _selectedJob,
            isExpanded: true,
            decoration: const InputDecoration(
              labelText: 'Select Job Title',
              border: OutlineInputBorder(),
            ),
            items: _jobTitles.map((title) {
              return DropdownMenuItem(
                value: title,
                child: Text(title),
              );
            }).toList(),
            onChanged: _filterJobs,
          ),

          const SizedBox(height: 24),

          Text(
            'Countries with $_selectedJob',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 12),

          Expanded(
            child: _results.isEmpty
                ? const Center(
                    child: Text('No matching countries found.'),
                  )
                : ListView.builder(
                    itemCount: _results.length,
                    itemBuilder: (context, index) {
                      final result = _results[index];

                      final riskColor =
                          _getRiskColor(result.mostCommonRiskCategory);

                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        elevation: 3,
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              Text(
                                result.country,
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),

                              const SizedBox(height: 12),

                              Text(
                                'Average AI Risk Score: '
                                '${result.averageAiRiskScore.toStringAsFixed(2)}',
                                style: const TextStyle(fontSize: 16),
                              ),

                              const SizedBox(height: 8),

                              Row(
                                children: [
                                  const Text(
                                    'AI Risk Category: ',
                                    style: TextStyle(fontSize: 16),
                                  ),
                                  Chip(
                                    label: Text(
                                      result.mostCommonRiskCategory,
                                      style: const TextStyle(
                                        color: Colors.white,
                                      ),
                                    ),
                                    backgroundColor: riskColor,
                                  ),
                                ],
                              ),

                              const SizedBox(height: 4),

                              Text(
                                'Dataset records: ${result.recordCount}',
                                style: const TextStyle(
                                  color: Colors.grey,
                                ),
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
}
