import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'package:smart_savings/viewmodels/goal_viewmodel.dart';
import 'package:smart_savings/views/goal_list_view.dart';

import 'fake_goal_api.dart';

Future<void> pumpApp(WidgetTester tester, FakeGoalApi api) async {
  final viewModel = GoalViewModel(api: api);
  await tester.pumpWidget(
    ChangeNotifierProvider.value(
      value: viewModel,
      child: const MaterialApp(home: GoalListView()),
    ),
  );
  await viewModel.loadGoals();
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() => initializeDateFormatting('pt_BR'));

  testWidgets('mostra as metas separadas por aba', (tester) async {
    await pumpApp(
      tester,
      FakeGoalApi(
        goals: [
          buildGoal(id: 1, title: 'Viagem'),
          buildGoal(
            id: 2,
            title: 'Notebook',
            targetAmount: 500,
            currentAmount: 500,
            status: 'CONCLUIDA',
          ),
        ],
      ),
    );

    expect(find.text('Em andamento'), findsOneWidget);
    expect(find.text('Concluídas'), findsOneWidget);
    expect(find.text('Viagem'), findsOneWidget);
    expect(find.text('Notebook'), findsNothing);

    await tester.tap(find.text('Concluídas'));
    await tester.pumpAndSettle();

    expect(find.text('Notebook'), findsOneWidget);
  });

  testWidgets('valida o formulário de nova meta', (tester) async {
    final api = FakeGoalApi();
    await pumpApp(tester, api);

    await tester.tap(find.byTooltip('Criar nova meta'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Criar meta'));
    await tester.pumpAndSettle();

    expect(find.text('Informe um título.'), findsOneWidget);
    expect(find.text('Informe um valor válido.'), findsOneWidget);
    expect(find.text('Selecione a data limite.'), findsOneWidget);
    expect(api.calls, isNot(contains('create')));
  });
}
