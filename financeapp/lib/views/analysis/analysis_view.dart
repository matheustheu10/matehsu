import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../viewmodels/finance_viewmodel.dart';

class AnalysisView extends StatelessWidget {
  const AnalysisView({super.key});
  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');
    return Scaffold(
      appBar: AppBar(title: const Text('Análise Financeira'), backgroundColor: const Color(0xFF1B5E20), foregroundColor: Colors.white),
      body: Consumer<FinanceViewModel>(
        builder: (context, vm, _) {
          final total = vm.totalIncome + vm.totalExpense;
          final incomeRatio = total > 0 ? vm.totalIncome / total : 0.0;
          final expenseRatio = total > 0 ? vm.totalExpense / total : 0.0;
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Resumo do Período', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                _ProgressCard(label: 'Receitas', formatted: fmt.format(vm.totalIncome), ratio: incomeRatio, color: Colors.green, icon: Icons.trending_up),
                const SizedBox(height: 12),
                _ProgressCard(label: 'Despesas', formatted: fmt.format(vm.totalExpense), ratio: expenseRatio, color: Colors.red, icon: Icons.trending_down),
                const SizedBox(height: 12),
                Card(child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    const Text('Saldo líquido', style: TextStyle(fontWeight: FontWeight.bold)),
                    Text(fmt.format(vm.balance), style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: vm.balance >= 0 ? Colors.green : Colors.red)),
                  ]),
                )),
                const SizedBox(height: 24),
                const Text('Todas as Movimentações', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                ...vm.transactions.map((t) => Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: Icon(t.isIncome ? Icons.arrow_upward : Icons.arrow_downward, color: t.isIncome ? Colors.green : Colors.red),
                    title: Text(t.title),
                    subtitle: Text('${t.category} • ${DateFormat('dd/MM/yyyy').format(t.date)}'),
                    trailing: Text('${t.isIncome ? '+' : '-'} ${fmt.format(t.amount)}', style: TextStyle(color: t.isIncome ? Colors.green : Colors.red, fontWeight: FontWeight.bold)),
                  ),
                )),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _ProgressCard extends StatelessWidget {
  final String label, formatted;
  final double ratio;
  final Color color;
  final IconData icon;
  const _ProgressCard({required this.label, required this.formatted, required this.ratio, required this.color, required this.icon});
  @override
  Widget build(BuildContext context) {
    return Card(child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Row(children: [Icon(icon, color: color), const SizedBox(width: 8), Text(label, style: const TextStyle(fontWeight: FontWeight.bold))]),
          Text(formatted, style: TextStyle(color: color, fontWeight: FontWeight.bold)),
        ]),
        const SizedBox(height: 8),
        LinearProgressIndicator(value: ratio, backgroundColor: Colors.grey[200], valueColor: AlwaysStoppedAnimation<Color>(color), minHeight: 8, borderRadius: BorderRadius.circular(4)),
        const SizedBox(height: 4),
        Text('${(ratio * 100).toStringAsFixed(1)}% do total', style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ]),
    ));
  }
}
