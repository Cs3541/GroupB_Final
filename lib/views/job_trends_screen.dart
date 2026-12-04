import 'package:flutter/material.dart';
import '../presenters/job_trends_presenter.dart';

class AssignmentListScreen extends StatefulWidget {
  const AssignmentListScreen({super.key});

  @override
  State<AssignmentListScreen> createState() => _AssignmentListScreenState();
}

class _AssignmentListScreenState extends State<AssignmentListScreen> {
  final JobTrendPresenter _presenter = JobTrendPresenter();

  void _showAddAssignmentDialog() {
    String newAssignmentTitle = '';

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Add Assignment'),
          content: TextField(
            autofocus: true,
            decoration: const InputDecoration(hintText: 'Enter assignment title'),
            onChanged: (value) {
                  newAssignmentTitle = value;
                },
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context), //Cancel button
                    child: const Text('Cancel'),
                ),
                TextButton(
                  onPressed: () {
                    if (newAssignmentTitle.trim().isNotEmpty) {
                      setState(() {
                        _presenter.addJobTrend(newAssignmentTitle.trim());
                      });
                    }
                    Navigator.pop(context); //Close dialong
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
    final jobTrends = _presenter.jobTrends;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Job Trends'),
      ),
      body: ListView.builder(
        itemCount: jobTrends.length,
        itemBuilder: (context, index) {
          final jobTrend = jobTrends[index];
          return CheckboxListTile(
            title: Text(jobTrend.title),
            value: jobTrend.isCompleted,
              onChanged: (value) {
                setState(() {
                  _presenter.toggleCompleted(index);
                });
              },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddAssignmentDialog,
        child: const Icon(Icons.add),
      ),
    );
      
    
  }
}