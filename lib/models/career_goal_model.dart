import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';


class CareerGoal {
  int id;
  String goals;
  List<CareerGoal> subGoals;
  bool isCompleted;

  CareerGoal({this.id = -1, required this.goals, required this.subGoals, this.isCompleted = false});

  static final _db = FirebaseDatabase.instance.ref();
  static final _auth = FirebaseAuth.instance;

  static List<CareerGoal> _parseSubGoals(dynamic rawSubGoals) {
    if (rawSubGoals is! Map) return [];

    return rawSubGoals.entries.map((entry) {
      final subGoalMap = Map<dynamic, dynamic>.from(entry.value as Map);
      
      return CareerGoal(
        id: subGoalMap[('id')],
        goals: entry.key.toString(),
        subGoals: [],
        isCompleted: subGoalMap['isCompleted'],
      );
    }).toList();
  }

static Future<List<CareerGoal>> fetchGoals() async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return [];

    final snapshot = await _db.child('Career Goals/$userId').get();
    final List<CareerGoal> goals = [];

    if (snapshot.exists && snapshot.value is Map) {
      final data = Map<dynamic, dynamic>.from(snapshot.value as Map);
      data.forEach((key, value) {
        if (value is Map) {
          final goalMap = Map<dynamic, dynamic>.from(value);
          goals.add(
            CareerGoal(
              id: (goalMap['id']),
              goals: goalMap['goals']?.toString() ?? '',
              subGoals: _parseSubGoals(goalMap['subGoals']),
              isCompleted: goalMap['isCompleted'] == true,
            ),
          );
        }
      });
    }
    return goals;
  }

  static Future<void> addGoal(String mainGoal, List<CareerGoal> subGoals, int length) async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return;

    final newRef = _db.child('Career Goals/$userId').push();

    await newRef.set({
        'id': length,
        'goals': mainGoal,
        'isCompleted': false,
    });
    if(subGoals.isNotEmpty){
      addSubGoal(subGoals[0].goals, length, 0);
    }
  }
  
static Future<void> addSubGoal(String subGoal, int targetGoalId, int subGoalListLength, {
    bool isCompleted = false,
  }) async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return;

    final snapshot = await _db.child('Career Goals/$userId').get();
    if (!snapshot.exists || snapshot.value is! Map) return;

    final data = Map<dynamic, dynamic>.from(snapshot.value as Map);
    for (final entry in data.entries) {
      if (entry.value is! Map) continue;
      
      final goalMap = Map<dynamic, dynamic>.from(entry.value as Map);
      
      if (goalMap['id'] == targetGoalId) {
        final pushKey = entry.key.toString();
        
        await _db.child('Career Goals/$userId/$pushKey/subGoals').update({
          subGoal: {
            'goals': subGoal,
            'id': subGoalListLength,
            'isCompleted': isCompleted,
            }
        });
        return;
      }
    }
  }

  static Future<void> updateCompletionStatus(int index, int subGoalIndex, List<CareerGoal> goalList) async{
    final userId = _auth.currentUser?.uid;
    if (userId == null || index < 0 || index >= goalList.length) return;
        final snapshot = await _db.child('Career Goals/$userId').get();
    
    if (!snapshot.exists || snapshot.value is! Map) return;

    final data = Map<dynamic, dynamic>.from(snapshot.value as Map);
    for (final entry in data.entries) {
      if (entry.value is! Map) continue;
      
      final mainMap = Map<dynamic, dynamic>.from(entry.value as Map);
      
      if (mainMap['id'] == index) {
        final mainKey = entry.key.toString();
        
        if(subGoalIndex == -1){
          await _db.child('Career Goals/$userId/$mainKey').update({              
              'isCompleted': !goalList[index].isCompleted,
            });
            return;
        }
        
        final snapshot = await _db.child('Career Goals/$userId/$mainKey/subGoals').get();
        final subData = Map<dynamic, dynamic>.from(snapshot.value as Map);


        for (final entry2 in subData.entries) {
          if (entry2.value is! Map) continue;

            final subMap = Map<dynamic, dynamic>.from(entry2.value as Map);
 
          if (subMap['id'] == subGoalIndex) {
            final subKey = entry2.key.toString();
            
            await _db.child('Career Goals/$userId/$mainKey/subGoals/$subKey').update({              
              'isCompleted': !goalList[index].subGoals[subGoalIndex].isCompleted,
            });
            return;
          }
        }
      }
    }
  }

  static Future<void> removeGoal(int mainGoalIndex, int subGoalIndex, List<CareerGoal> goalList) async{
    final userId = _auth.currentUser?.uid;
    if (userId == null || mainGoalIndex < 0 || mainGoalIndex >= goalList.length) return;
        final snapshot = await _db.child('Career Goals/$userId').get();
    
    if (!snapshot.exists || snapshot.value is! Map) return;

    final data = Map<dynamic, dynamic>.from(snapshot.value as Map);
    for (final entry in data.entries) {
      if (entry.value is! Map) continue;
      
      final mainMap = Map<dynamic, dynamic>.from(entry.value as Map);
      
      if (mainMap['id'] == mainGoalIndex) {
        final mainKey = entry.key.toString();
        
        if(subGoalIndex == -1){
          await _db.child('Career Goals/$userId/$mainKey').remove();
            return;
        }
        
        final snapshot = await _db.child('Career Goals/$userId/$mainKey/subGoals').get();
        final subData = Map<dynamic, dynamic>.from(snapshot.value as Map);


        for (final entry2 in subData.entries) {
          if (entry2.value is! Map) continue;

            final subMap = Map<dynamic, dynamic>.from(entry2.value as Map);
 
          if (subMap['id'] == subGoalIndex) {
            final subKey = entry2.key.toString();
            
            await _db.child('Career Goals/$userId/$mainKey/subGoals/$subKey').remove();
            return;
          }
        }
      }
    }
  }
}
