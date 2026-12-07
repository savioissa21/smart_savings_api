import 'package:flutter_test/flutter_test.dart';
import 'package:smart_savings/services/goal_api.dart';
import 'package:smart_savings/viewmodels/goal_viewmodel.dart';

import 'fake_goal_api.dart';

void main() {
  group('GoalViewModel', () {
    late FakeGoalApi api;
    late GoalViewModel viewModel;

    setUp(() {
      api = FakeGoalApi(
        goals: [
          buildGoal(id: 1, title: 'Viagem', currentAmount: 300),
          buildGoal(
            id: 2,
            title: 'Notebook',
            targetAmount: 500,
            currentAmount: 500,
            status: 'CONCLUIDA',
          ),
        ],
      );
      viewModel = GoalViewModel(api: api);
    });

    test('loadGoals separa metas ativas e concluídas e soma o total', () async {
      await viewModel.loadGoals();

      expect(viewModel.isLoading, isFalse);
      expect(viewModel.errorMessage, isNull);
      expect(viewModel.activeGoals.map((g) => g.title), ['Viagem']);
      expect(viewModel.completedGoals.map((g) => g.title), ['Notebook']);
      expect(viewModel.totalSaved, 800);
    });

    test('notifica os ouvintes ao carregar', () async {
      var notifications = 0;
      viewModel.addListener(() => notifications++);

      await viewModel.loadGoals();

      // Uma notificação ao iniciar o carregamento e outra ao terminar.
      expect(notifications, 2);
    });

    test('createGoal chama a API e recarrega a lista', () async {
      await viewModel.loadGoals();

      final success = await viewModel.createGoal(
        title: 'Reserva',
        targetAmount: 2000,
        dueDate: DateTime(2027, 6, 1),
      );

      expect(success, isTrue);
      expect(api.calls, ['fetch', 'create', 'fetch']);
      expect(viewModel.goals.map((g) => g.title), contains('Reserva'));
    });

    test('deleteGoal remove a meta da lista', () async {
      await viewModel.loadGoals();

      final success = await viewModel.deleteGoal(1);

      expect(success, isTrue);
      expect(viewModel.goalById(1), isNull);
    });

    test('expõe a mensagem de erro quando a API falha', () async {
      api.nextError = const GoalApiException('Falha de conexão.');

      await viewModel.loadGoals();

      expect(viewModel.errorMessage, 'Falha de conexão.');
      expect(viewModel.goals, isEmpty);
    });

    test('mutação com erro retorna false e mantém isSaving falso', () async {
      await viewModel.loadGoals();
      api.nextError = const GoalApiException('Dados inválidos.');

      final success = await viewModel.addDeposit(
        goalId: 1,
        amount: 50,
        date: DateTime(2026, 12, 1),
      );

      expect(success, isFalse);
      expect(viewModel.isSaving, isFalse);
      expect(viewModel.errorMessage, 'Dados inválidos.');
    });
  });
}
