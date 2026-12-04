import 'package:flutter/material.dart';
import '../presenters/job_data_presenter.dart';

class JobDataScreen extends StatefulWidget {
  const JobDataScreen({super.key});

  @override
  State<JobDataScreen> createState() => _JobDataScreenState();
}

class _JobDataScreenState extends State<JobDataScreen> {
  final JobDataPresenter presenter = JobDataPresenter();

  void _showAddJobDataDialog() {
    String name = '';
    String? description;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Add Job Data'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                autofocus: true,
                decoration: const InputDecoration(labelText: 'Job name'),
                onChanged: (value) => name = value,
              ),
              TextField(
                decoration: const InputDecoration(labelText: 'Description (optional)'),
                onChanged: (value) => description = value,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context), //Cancel button
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                if (name.trim().isNotEmpty) {
                  setState(() {
                    presenter.addJobData(name.trim(), description?.trim());
                  });
                  Navigator.pop(context); //Close dialog
                }
              },
              child: const Text('Add'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final jobData = presenter.jobData;

    return Scaffold(
      appBar: AppBar(title: const Text('Job Data')),
      body: ListView.builder(
        itemCount: jobData.length,
        itemBuilder: (context, index) {
          final job = jobData[index];
          return ListTile(
            title: Text(job.name),
            subtitle: job.description != null ? Text(job.description!) : null,
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddJobDataDialog,
        child: const Icon(Icons.add),
      ),
    );
  }
}