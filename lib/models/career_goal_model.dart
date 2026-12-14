import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';


class CareerGoal {
  String goals;
  List<CareerGoal> subGoals;
  bool isCompleted;

  CareerGoal({required this.goals, required this.subGoals, this.isCompleted = false});

  static final _db = FirebaseDatabase.instance.ref();
  static final _auth = FirebaseAuth.instance;

  static Future<List<CareerGoal>> fetchGoals() async{
    final userId = _auth.currentUser?.uid;
    if (userId == null) return [];

    final snapshot = await _db.child('Career Goals/$userId').get();
    final List<CareerGoal> goals = [];

    if (snapshot.exists){
      final data = Map<String, dynamic>.from(snapshot.value as Map);
      data.forEach((key, value) {
        goals.add(CareerGoal(
          goals: value['goals'],
          subGoals: value[List<CareerGoal>] ?? [],
          isCompleted: value['isCompleted'] ,
          ));
      });
    }
    return goals;
  }

  static Future<void> addGoal(String mainGoal, List<CareerGoal> subGoals) async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return;

    final newRef = _db.child('Career Goals/$userId').push();
    await newRef.set({
        'goals': mainGoal,
        'subGoals': subGoals,
        'isCompleted': false,
    });
  }

    static Future<void> addSubGoal(String mainGoal, List<CareerGoal> subGoals) async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return;

    final newRef = _db.child('Career Goals/$userId').push();
    
    await newRef.set({
        'goals': mainGoal,
        'subGoals': subGoals,
        'isCompleted': false,
    });
  }

  static Future<void> updateCompletionStatus(int index, int subGoalIndex, List<CareerGoal> goalList) async{
    final userId = _auth.currentUser?.uid;
    if (userId == null || index < 0 || index >= goalList.length) return;

    final snapshot = await _db.child('Career Goals/$userId').get();
    if (snapshot.exists){
      final data = Map<String, dynamic>.from(snapshot.value as Map);
      final entry = data.entries.elementAt(index);
      
      final ref = _db.child('Career Goals/$userId/${entry.key}');
      
      final updatedStatus = !goalList[index].isCompleted;
      await ref.update({'isCompleted': updatedStatus});
    }
  }
}
