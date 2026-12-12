import 'package:flutter/material.dart';
import '../presenters/career_goal_presenter.dart';
import '../models/career_goal_model.dart';

class CareerGoalScreen extends StatefulWidget {
  const CareerGoalScreen({super.key});

  @override
  State<CareerGoalScreen> createState() => _CareerGoalScreenState();
}

class _CareerGoalScreenState extends State<CareerGoalScreen> {
  final CareerGoalPresenter _careers = CareerGoalPresenter();
  

  void _showAddGoalsDialog() {
    String newMainGoal = '';
    List<CareerGoal> newSubGoals = [];
    CareerGoal subGoal = CareerGoal(goals: "Null", subGoals: []);

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Add New Goals'),

          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                decoration: const InputDecoration(hintText: 'Enter your main goal'),
                onChanged: (value) {
                  newMainGoal = value;
                },
              ),
              TextField(
                decoration: const InputDecoration(hintText: 'Enter your secondary goals'),
                onChanged: (value) {
                  subGoal.goals =value;
                  newSubGoals.add(subGoal);
                },
              ),
              const SizedBox(height: 12),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context), //Cancel button
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                _careers.addCareerGoals(newMainGoal, newSubGoals);
                  setState(() {});
                  Navigator.pop(context); //Close dialog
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
    final goals = _careers.goals;
    
    return Scaffold(
      appBar: AppBar(
        title: Text('Career Goals Page'),
        shape: const RoundedRectangleBorder(
          side: BorderSide(color: Colors.black, width: .8),
          borderRadius: BorderRadius.vertical(
            bottom: Radius.circular(20.0),
          ),
        ),
      ),
      body: 
        ListView.builder(
          itemCount: _careers.goals.length,
            itemBuilder: (context, index) {
              final mainGoal = goals[index];
                return CheckboxListTile(
                  activeColor: Colors.grey.shade900,
                  title: Text(mainGoal.goals),
                  value: mainGoal.isCompleted,
                    onChanged: (_) async {
                      _careers.toggleGoalCompleted(index);
                      setState(() {});
                    },
                );
            },
          ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddGoalsDialog,
        child: const Icon(Icons.add),
      ),
    );
  }
}