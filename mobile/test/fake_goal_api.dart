import 'package:smart_savings/models/goal_model.dart';
import 'package:smart_savings/services/goal_api.dart';

/// Implementação em memória de [GoalApi], usada para testar o ViewModel e as
/// Views sem depender da API real.
class FakeGoalApi implements GoalApi {
  FakeGoalApi({List<GoalModel>? goals}) : goals = [...?goals];

  final List<GoalModel> goals;
  final List<String> calls = [];
  GoalApiException? nextError;
  int _nextId = 100;

  void _maybeFail() {
    final error = nextError;
    if (error != null) {
      nextError = null;
      throw error;
    }
  }

  @override
  Future<List<GoalModel>> fetchGoals() async {
    calls.add('fetch');
    _maybeFail();
    return List.of(goals);
  }

  @override
  Future<void> createGoal({
    required String title,
    required double targetAmount,
    required DateTime dueDate,
  }) async {
    calls.add('create');
    _maybeFail();
    goals.add(
      GoalModel(
        id: _nextId++,
        title: title,
        targetAmount: targetAmount,
        currentAmount: 0,
        dueDate: dueDate,
        status: 'EM_ANDAMENTO',
        deposits: const [],
      ),
    );
  }

  @override
  Future<void> updateGoal({
    required int goalId,
    required String title,
    required double targetAmount,
    required DateTime dueDate,
  }) async {
    calls.add('update');
    _maybeFail();
  }

  @override
  Future<void> addDeposit({
    required int goalId,
    required double amount,
    required DateTime date,
  }) async {
    calls.add('deposit');
    _maybeFail();
  }

  @override
  Future<void> deleteGoal(int goalId) async {
    calls.add('delete');
    _maybeFail();
    goals.removeWhere((goal) => goal.id == goalId);
  }
}

GoalModel buildGoal({
  required int id,
  required String title,
  double targetAmount = 1000,
  double currentAmount = 0,
  String status = 'EM_ANDAMENTO',
}) {
  return GoalModel(
    id: id,
    title: title,
    targetAmount: targetAmount,
    currentAmount: currentAmount,
    dueDate: DateTime(2027, 12, 31),
    status: status,
    deposits: const [],
  );
}
