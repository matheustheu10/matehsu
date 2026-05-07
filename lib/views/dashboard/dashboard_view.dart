import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../viewmodels/finance_viewmodel.dart';
import '../../models/transaction_model.dart';

class DashboardView extends StatelessWidget {
  const DashboardView({super.key});

  void _showAdd(BuildContext context) {
    final vm = Provider.of<FinanceViewModel>(context, listen: false);
    final titleCtrl = TextEditingController();
    final amountCtrl = TextEditingController();
    bool isIncome = true;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) => Padding(
          padding: EdgeInsets.only(left: 24, right: 24, top: 24, bottom: MediaQuery.of(ctx).viewInsets.bottom + 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Nova Transação', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Descrição', border: OutlineInputBorder())),
              const SizedBox(height: 12),
              TextField(controller: amountCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Valor (R\$)', border: OutlineInputBorder())),
              const SizedBox(height: 12),
              Row(children: [
                const Text('Tipo: '),
                ChoiceChip(label: const Text('Receita'), selected: isIncome, selectedColor: Colors.green[100], onSelected: (_) => set(() => isIncome = true)),
                const SizedBox(width: 8),
                ChoiceChip(label: const Text('Despesa'), selected: !isIncome, selectedColor: Colors.red[100], onSelected: (_) => set(() => isIncome = false)),
              ]),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1B5E20), foregroundColor: Colors.white),
                  onPressed: () {
                    final amount = double.tryParse(amountCtrl.text) ?? 0;
                    if (titleCtrl.text.isNotEmpty && amount > 0) {
                      vm.addTransaction(TransactionModel(id: DateTime.now().toString(), title: titleCtrl.text, amount: amount, isIncome: isIncome, date: DateTime.now(), category: isIncome ? 'Receita' : 'Despesa'));
                      Navigator.pop(ctx);
                    }
                  },
                  child: const Text('Adicionar'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        backgroundColor: const Color(0xFF1B5E20),
        foregroundColor: Colors.white,
        actions: [
          IconButton(icon: const Icon(Icons.bar_chart), onPressed: () => Navigator.pushNamed(context, '/analysis')),
          IconButton(icon: const Icon(Icons.logout), onPressed: () => Navigator.pushReplacementNamed(context, '/auth')),
        ],
      ),
      body: Consumer<FinanceViewModel>(
        builder: (context, vm, _) => Column(
          children: [
            Container(
              color: const Color(0xFF1B5E20),
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
              child: Column(children: [
                Text('Saldo Atual', style: TextStyle(color: Colors.green[100], fontSize: 14)),
                Text(fmt.format(vm.balance), style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                Row(children: [
                  Expanded(child: _Card(label: 'Receitas', value: fmt.format(vm.totalIncome), icon: Icons.arrow_upward, color: Colors.green[300]!)),
                  const SizedBox(width: 12),
                  Expanded(child: _Card(label: 'Despesas', value: fmt.format(vm.totalExpense), icon: Icons.arrow_downward, color: Colors.red[300]!)),
                ]),
              ]),
            ),
            const Padding(padding: EdgeInsets.fromLTRB(16,16,16,8), child: Align(alignment: Alignment.centerLeft, child: Text('Transações Recentes', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)))),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: vm.transactions.length,
                itemBuilder: (_, i) {
                  final t = vm.transactions[i];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      leading: CircleAvatar(backgroundColor: t.isIncome ? Colors.green[100] : Colors.red[100], child: Icon(t.isIncome ? Icons.arrow_upward : Icons.arrow_downward, color: t.isIncome ? Colors.green : Colors.red)),
                      title: Text(t.title),
                      subtitle: Text(DateFormat('dd/MM/yyyy').format(t.date)),
                      trailing: Text('${t.isIncome ? '+' : '-'} ${fmt.format(t.amount)}', style: TextStyle(color: t.isIncome ? Colors.green : Colors.red, fontWeight: FontWeight.bold)),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAdd(context),
        backgroundColor: const Color(0xFF1B5E20),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Adicionar'),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  final String label, value;
  final IconData icon;
  final Color color;
  const _Card({required this.label, required this.value, required this.icon, required this.color});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: Colors.white.withOpacity(0.15), borderRadius: BorderRadius.circular(12)),
      child: Row(children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(width: 8),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: TextStyle(color: Colors.green[100], fontSize: 12)),
          Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        ]),
      ]),
    );
  }
}
