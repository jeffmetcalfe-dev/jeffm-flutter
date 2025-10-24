import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:collection/collection.dart';

class ExpensePage extends StatefulWidget {
  const ExpensePage({super.key});

  @override
  State<ExpensePage> createState() => _ExpensePageState();
}

class _ExpensePageState extends State<ExpensePage> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _budgetController = TextEditingController();

  late Box expenseBox;
  double budget = 0;
  String sortMode = 'recent';

  @override
  void initState() {
    super.initState();
    expenseBox = Hive.box('expenses');

    // Load saved budget
    budget = expenseBox.get('budget', defaultValue: 0.0);
  }

  void addExpense() {
    final title = _titleController.text.trim();
    final amount = double.tryParse(_amountController.text.trim()) ?? 0;
    if (title.isEmpty || amount <= 0) return;

    final expense = {
      'title': title,
      'amount': amount,
      'createdAt': DateTime.now().toIso8601String(),
    };

    expenseBox.add(expense);
    _titleController.clear();
    _amountController.clear();
    setState(() {});
  }

void updateBudget() {
  if (_budgetController.text.trim().isEmpty) return; // prevent zero reset
  final newBudget = double.tryParse(_budgetController.text.trim());
  if (newBudget == null) return;
  setState(() => budget = newBudget);
  expenseBox.put('budget', newBudget);
}

  double get totalExpenses {
    final rawList = expenseBox.values.whereType<Map>().toList();
    double total = 0;
    for (var e in rawList) {
      if (e.containsKey('amount')) total += (e['amount'] as num).toDouble();
    }
    return total;
  }

  List<Map<String, dynamic>> get sortedExpenses {
    final rawList = expenseBox.values
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();

    switch (sortMode) {
      case 'alpha':
        rawList.sort((a, b) => compareNatural(a['title'], b['title']));
        break;
      case 'low':
        rawList.sort((a, b) => a['amount'].compareTo(b['amount']));
        break;
      case 'high':
        rawList.sort((a, b) => b['amount'].compareTo(a['amount']));
        break;
      case 'recent':
      default:
        rawList.sort(
          (a, b) => DateTime.parse(
            b['createdAt'],
          ).compareTo(DateTime.parse(a['createdAt'])),
        );
    }

    return rawList;
  }

  void removeExpense(int index) {
    final keys = expenseBox.keys.where((k) => k != 'budget').toList();
    expenseBox.delete(keys[index]);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final overBudget = totalExpenses > budget;
    final difference = (totalExpenses - budget).abs();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Expense Tracker'),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.sort),
            onSelected: (value) => setState(() => sortMode = value),
            itemBuilder: (context) => const [
              PopupMenuItem(value: 'recent', child: Text('Sort by Recent')),
              PopupMenuItem(value: 'alpha', child: Text('Sort A–Z')),
              PopupMenuItem(
                value: 'low',
                child: Text('Sort by Amount (Low→High)'),
              ),
              PopupMenuItem(
                value: 'high',
                child: Text('Sort by Amount (High→Low)'),
              ),
            ],
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _budgetController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText:
                          'Set Budget (Current: \$${budget.toStringAsFixed(2)})',
                    ),
                    onSubmitted: (_) => updateBudget(),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: updateBudget,
                  child: const Text('Save'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              overBudget
                  ? 'Over Budget by \$${difference.toStringAsFixed(2)}'
                  : 'Remaining Budget: \$${(budget - totalExpenses).toStringAsFixed(2)}',
              style: TextStyle(
                color: overBudget ? Colors.red : Colors.green,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _titleController,
                    decoration: const InputDecoration(
                      labelText: 'Expense Name',
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  width: 100,
                  child: TextField(
                    controller: _amountController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Amount'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: addExpense,
              child: const Text('Add Expense'),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: ValueListenableBuilder(
                valueListenable: expenseBox.listenable(),
                builder: (context, box, _) {
                  final items = sortedExpenses;
                  return ListView.builder(
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      final expense = items[index];
                      return Card(
                        color: Color.lerp( //The idea here is to color-code expenses, with red being more costly and green being less costly
                          Colors.green.shade100,
                          Colors.red.shade200,
                          ((expense['amount'] / (budget > 0 ? budget : 100)) *
                                  2) //multiplying here to make the gradient more sensitive to changes
                              .clamp(0.0, 1.0), 
                        ),
                        child: ListTile(
                          title: Text(
                            expense['title'],
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            '\$${expense['amount'].toStringAsFixed(2)}',
                          ),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () => removeExpense(index),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
