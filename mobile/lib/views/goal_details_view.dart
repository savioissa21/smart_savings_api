import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/deposit_model.dart';
import '../viewmodels/goal_viewmodel.dart';
import 'add_deposit_modal.dart';
import 'add_goal_modal.dart';

/// Tela de detalhes de uma meta, com o histórico de movimentações.
///
/// Recebe apenas o [goalId] e lê a meta do [GoalViewModel], para que a tela
/// se atualize sozinha quando um depósito ou uma edição alterar os dados.
class GoalDetailsView extends StatelessWidget {
  const GoalDetailsView({required this.goalId, super.key});

  final int goalId;

  @override
  Widget build(BuildContext context) {
    final goal = context.watch<GoalViewModel>().goalById(goalId);
    if (goal == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Meta não encontrada.')),
      );
    }

    final theme = Theme.of(context);
    final currency = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');
    final dateFormat = DateFormat('dd/MM/yyyy', 'pt_BR');
    final deposits = [...goal.deposits]
      ..sort((a, b) => b.date.compareTo(a.date));

    return Scaffold(
      appBar: AppBar(
        title: Text(goal.title),
        actions: [
          IconButton(
            tooltip: 'Editar meta',
            onPressed: () => showEditGoalModal(context, goal),
            icon: const Icon(Icons.edit_outlined),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showAddDepositModal(context, goal),
        icon: const Icon(Icons.add),
        label: const Text('Movimentar'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 96),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    currency.format(goal.currentAmount),
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text('de ${currency.format(goal.targetAmount)}'),
                  const SizedBox(height: 14),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: goal.progress,
                      minHeight: 9,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '${(goal.progress * 100).round()}% concluído · '
                    'até ${dateFormat.format(goal.dueDate)}',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Histórico de movimentações',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          if (deposits.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 32),
              child: Center(child: Text('Nenhuma movimentação registrada.')),
            )
          else
            ...deposits.map(
              (deposit) => _DepositTile(
                deposit: deposit,
                currency: currency,
                dateFormat: dateFormat,
              ),
            ),
        ],
      ),
    );
  }
}

class _DepositTile extends StatelessWidget {
  const _DepositTile({
    required this.deposit,
    required this.currency,
    required this.dateFormat,
  });

  final DepositModel deposit;
  final NumberFormat currency;
  final DateFormat dateFormat;

  @override
  Widget build(BuildContext context) {
    final isWithdrawal = deposit.amount < 0;
    final color = isWithdrawal
        ? Theme.of(context).colorScheme.error
        : const Color(0xFF176B57);

    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(
        backgroundColor: color.withValues(alpha: 0.12),
        child: Icon(
          isWithdrawal ? Icons.arrow_downward : Icons.arrow_upward,
          color: color,
        ),
      ),
      title: Text(isWithdrawal ? 'Retirada' : 'Depósito'),
      subtitle: Text(dateFormat.format(deposit.date)),
      trailing: Text(
        '${isWithdrawal ? '-' : '+'} ${currency.format(deposit.amount.abs())}',
        style: TextStyle(color: color, fontWeight: FontWeight.w700),
      ),
    );
  }
}
