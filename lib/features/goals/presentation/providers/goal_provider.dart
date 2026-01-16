import 'package:finance/features/goals/data/models/goal_model.dart';
import 'package:finance/features/goals/data/repositories/goal_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'goal_provider.g.dart';

@riverpod
class GoalList extends _$GoalList {
  @override
  FutureOr<List<GoalModel>> build() {
    return _fetchGoals();
  }

  Future<List<GoalModel>> _fetchGoals() {
    return ref.read(goalRepositoryProvider).getAllGoals();
  }

  Future<void> addGoal(GoalModel goal) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await ref.read(goalRepositoryProvider).addGoal(goal);
      return _fetchGoals();
    });
  }

  Future<void> updateGoalAmount(GoalModel goal, double amountToAdd) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final newCurrent = goal.currentAmount + amountToAdd;
      final updatedGoal = GoalModel(
        id: goal.id,
        title: goal.title,
        targetAmount: goal.targetAmount,
        currentAmount:
            newCurrent >= goal.targetAmount ? goal.targetAmount : newCurrent,
        deadline: goal.deadline,
        isCompleted: newCurrent >= goal.targetAmount,
      );
      await ref.read(goalRepositoryProvider).updateGoal(updatedGoal);
      return _fetchGoals();
    });
  }
}
