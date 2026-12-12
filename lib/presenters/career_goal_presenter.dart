import '../models/career_goal_model.dart';

class CareerGoalPresenter {
  final List<CareerGoal> _goals = [];

  List<CareerGoal> get goals => _goals;


  Future<void> addCareerGoals(String goal, List<CareerGoal> subGoals) async{
    _goals.add(CareerGoal(goals: goal, subGoals: subGoals));
  }

  Future<void> toggleGoalCompleted(int index) async{
    _goals[index].isCompleted = !_goals[index].isCompleted;
  }

  int get totalAssignments => _goals.length;

}