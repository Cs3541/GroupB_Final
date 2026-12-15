import '../models/career_goal_model.dart';

class CareerGoalPresenter {
  final List<CareerGoal> _goals = [];

  List<CareerGoal> get goals => _goals;

    Future<void> loadCareerGoals() async {
    final fetched = await CareerGoal.fetchGoals();
    _goals
      ..clear()
      ..addAll(fetched);
  }

  Future<void> addCareerGoals(String goal, List<CareerGoal> subGoals) async{
    await CareerGoal.addGoal(goal, subGoals, goalIdDecider(_goals));
    _goals.add(CareerGoal(id: goalIdDecider(_goals), goals: goal, subGoals: subGoals));
  }

  Future<void> toggleGoalCompleted(int goalIndex, int subIndex) async{
    //controls if you can check off the main goal
    if(subIndex == -1){
      bool allGood = true;
      for (int i = 0; i < _goals[goalIndex].subGoals.length; i++){
        if(_goals[goalIndex].subGoals[i].isCompleted == false){
          allGood = false;
        }
      }
      if(allGood == true){
        await CareerGoal.updateCompletionStatus(goalIndex, subIndex, _goals);
        _goals[goalIndex].isCompleted = !_goals[goalIndex].isCompleted;
      }
    }
    //turns off the main goal if any of the subgoals becomes uncompleted
    else if(_goals[goalIndex].isCompleted = true && subIndex != -1){
      //sub goal
      await CareerGoal.updateCompletionStatus(goalIndex, subIndex, _goals);
      _goals[goalIndex].subGoals[subIndex].isCompleted = !_goals[goalIndex].subGoals[subIndex].isCompleted;
      //main goal
      await CareerGoal.updateCompletionStatus(goalIndex, -1, _goals);
      _goals[goalIndex].isCompleted = !_goals[goalIndex].isCompleted;
    }else{
      await CareerGoal.updateCompletionStatus(goalIndex, subIndex, _goals);
      _goals[goalIndex].subGoals[subIndex].isCompleted = !_goals[goalIndex].subGoals[subIndex].isCompleted;
    }
  }

  Future<void> addNewSubGoals(String newSubGoal, int mainGoalIndex) async{
    for (int i=0; i < _goals.length; i++){
      if(_goals[i].id == mainGoalIndex){
        await CareerGoal.addSubGoal(newSubGoal, mainGoalIndex, goalIdDecider(_goals[i].subGoals));
        _goals[i].subGoals.add(CareerGoal(id: goalIdDecider(_goals[i].subGoals), goals: newSubGoal, subGoals: []));
      }
    }
  }

  Future<void> deleteGoals(int mainGoalIndex, int subGoalIndex) async{
    for (int i=0; i < _goals.length; i++){
      if (_goals[i].id == mainGoalIndex){
        if(subGoalIndex == -1){
          await CareerGoal.removeGoal(mainGoalIndex, subGoalIndex, _goals);
          _goals.removeAt(i);
          return;
        }else{
        await CareerGoal.removeGoal(mainGoalIndex, subGoalIndex, _goals);
          for (int i=0; i < _goals[i].subGoals.length; i++){
            
            if (_goals[i].id == mainGoalIndex){
              List<CareerGoal> curGoal = _goals[i].subGoals;
              
              for (int x=0; x < curGoal.length; x++){
                if(curGoal[x].id == subGoalIndex){
                  _goals[i].subGoals.removeAt(x);
                return;
                }
              }
            }
          }
        }
      }
    }
  }

  int goalIdDecider(List<CareerGoal> list){
    for(int i=0; i < list.length; i++){
      for(int x=0; x < list.length; x++){
        if(list[x].id == i){
          break;
        }
        else if (x+1 == list.length){
          return i;
        }
      }
    }
    return list.length;
  }
}