

class CareerGoal {
  String goals;
  bool isCompleted;
  List<CareerGoal> subGoals;

  CareerGoal({required this.goals, required this.subGoals, this.isCompleted = false});
}