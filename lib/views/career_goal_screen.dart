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

    bool _isLoading = true;

  
  @override
  void initState(){
    super.initState();
      _loadData();
      }

  Future<void> _loadData() async {
    await _careers.loadCareerGoals();
    setState(() => _isLoading = false);
  }

  void _showAddGoalsDialog() {
    String newMainGoal = '';
    List<CareerGoal> newSubGoals = [];
    CareerGoal subGoal = CareerGoal(id: 0, goals: "Null", subGoals: []);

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
                  subGoal.goals = value;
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
                if (subGoal.goals != 'Null'){
                newSubGoals.add(subGoal);
                }
                await _careers.addCareerGoals(newMainGoal, newSubGoals);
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

  void _addSubGoalsDialog(int mainGoalIndex) {
    String newSubGoal = '';

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Add New Sub Goals'),

          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                decoration: const InputDecoration(hintText: 'Enter your new sub goal'),
                onChanged: (value) {
                  newSubGoal = value;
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
                await _careers.addNewSubGoals(newSubGoal, mainGoalIndex);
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

    void _deleteDialog(int mainGoalIndex, int subGoalIndex) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Are you sure you want to Delete'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context), //Cancel button
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                await _careers.deleteGoals(mainGoalIndex, subGoalIndex);
                  setState(() {});
                  Navigator.pop(context); //Close dialog
              },
              child: const Text('Delete'),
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
        ),
      ),
      body: _isLoading
        ? const Center(child: CircularProgressIndicator())  
        :ListView.builder(
          itemCount: _careers.goals.length,
            itemBuilder: (context, index) {
              final mainGoal = goals[index];
                return
                    ExpansionTile(
                      title: CheckboxListTile(
                        activeColor: Colors.grey.shade900,
                        title: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                            child:
                              Text(
                                mainGoal.goals,
                                  style: TextStyle(
                                  decoration: mainGoal.isCompleted 
                                      ? TextDecoration.lineThrough 
                                      : TextDecoration.none,
                                  ),
                                ),
                              ),
                              TextButton(
                              onPressed: () async{
                                _addSubGoalsDialog(goals[index].id);
                                setState(() {});
                                }, 
                              child: const Icon(Icons.add)
                              ),
                              TextButton(
                              onPressed: () async{
                                _deleteDialog(goals[index].id, -1);
                                setState(() {});
                                }, 
                              child: const Icon(Icons.delete)
                              ),
                              ]
                            ),
                            value: mainGoal.isCompleted,
                              onChanged: (_) async {
                                await _careers.toggleGoalCompleted(index, -1);
                                setState(() {});
                              },
                      ),
                    children: [
                      SizedBox(
                        height: mainGoal.subGoals.length * 63,
                        child: 
                      ListView.builder(
                        itemCount: mainGoal.subGoals.length,
                        itemBuilder: (context, index2){
                          final subGoal = mainGoal.subGoals[index2];
                          return CheckboxListTile(
                            activeColor: Colors.grey.shade900,
                            tileColor: Colors.grey,
                            title: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                              Expanded(
                                child:Text(
                                  subGoal.goals,
                                    style: TextStyle(
                                    decoration: subGoal.isCompleted 
                                        ? TextDecoration.lineThrough 
                                        : TextDecoration.none,
                                  ),
                                ),
                              ),
                              TextButton(
                                onPressed: () async{
                                  _deleteDialog(mainGoal.id, subGoal.id);
                                  setState(() {});
                                  }, 
                                child: const Icon(Icons.delete)
                                ),
                              ]
                            ),
                            value: subGoal.isCompleted,
                              onChanged: (_) async {
                                await _careers.toggleGoalCompleted(index, index2);
                                setState(() {});
                              },
                          );
                        }
                      )
                    )
                  ]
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