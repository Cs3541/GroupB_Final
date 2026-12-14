import '../models/career_goal_model.dart';

class CareerGoalPresenter {
  final List<CareerGoal> _goals = [];

  List<CareerGoal> get goals => _goals;


  Future<void> addCareerGoals(String goal, List<CareerGoal> subGoals) async{
    _goals.add(CareerGoal(goals: goal, subGoals: subGoals));
  }

  Future<void> toggleGoalCompleted(int goalIndex, int subIndex) async{
    _goals[goalIndex].subGoals[subIndex].isCompleted = !_goals[goalIndex].subGoals[subIndex].isCompleted;
  }

  Future<void> addNewSubGoals(String newSubGoal, int index) async{
    goals[index].subGoals.add(CareerGoal(goals: newSubGoal, subGoals: []));
  }

  int get totalAssignments => _goals.length;

}