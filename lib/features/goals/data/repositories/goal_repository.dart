import 'package:finance/features/goals/data/models/goal_model.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'goal_repository.g.dart';

@riverpod
GoalRepository goalRepository(GoalRepositoryRef ref) {
  return GoalRepository();
}

class GoalRepository {
  static const String boxName = 'goals_box';

  Future<Box<GoalModel>> _getBox() async {
    if (Hive.isBoxOpen(boxName)) {
      return Hive.box<GoalModel>(boxName);
    }
    return await Hive.openBox<GoalModel>(boxName);
  }

  Future<List<GoalModel>> getAllGoals() async {
    final box = await _getBox();
    return box.values.toList();
  }

  Future<void> addGoal(GoalModel goal) async {
    final box = await _getBox();
    await box.put(goal.id, goal);
  }

  Future<void> updateGoal(GoalModel goal) async {
    final box = await _getBox();
    await box.put(goal.id, goal);
  }

  Future<void> deleteGoal(String id) async {
    final box = await _getBox();
    await box.delete(id);
  }
}
