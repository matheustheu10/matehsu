import 'package:flutter/foundation.dart';
import '../models/transaction_model.dart';

class FinanceViewModel extends ChangeNotifier {
  final List<TransactionModel> _transactions = [
    TransactionModel(id: '1', title: 'Salário', amount: 3500.00, isIncome: true, date: DateTime.now(), category: 'Trabalho'),
    TransactionModel(id: '2', title: 'Aluguel', amount: 1200.00, isIncome: false, date: DateTime.now(), category: 'Moradia'),
    TransactionModel(id: '3', title: 'Mercado', amount: 350.00, isIncome: false, date: DateTime.now(), category: 'Alimentação'),
    TransactionModel(id: '4', title: 'Freelance', amount: 800.00, isIncome: true, date: DateTime.now(), category: 'Trabalho'),
  ];

  List<TransactionModel> get transactions => List.unmodifiable(_transactions);
  double get totalIncome => _transactions.where((t) => t.isIncome).fold(0, (s, t) => s + t.amount);
  double get totalExpense => _transactions.where((t) => !t.isIncome).fold(0, (s, t) => s + t.amount);
  double get balance => totalIncome - totalExpense;

  void addTransaction(TransactionModel transaction) {
    _transactions.insert(0, transaction);
    notifyListeners();
  }
}
