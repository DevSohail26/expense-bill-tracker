import 'package:flutter/material.dart';
void main() {
  runApp(const ExpenseBillTrackerApp());
}
/// Expense & Bill Tracker — an unpublished portfolio app for monthly
/// household expenses and utility bills in PKR, with a budget progress
/// bar and category spending bars. Sample data, in-memory state, no backend.
class ExpenseBillTrackerApp extends StatefulWidget {
  const ExpenseBillTrackerApp({super.key});
  @override
  State<ExpenseBillTrackerApp> createState() => _ExpenseBillTrackerAppState();
}
class _ExpenseBillTrackerAppState extends State<ExpenseBillTrackerApp> {
  ThemeMode _themeMode = ThemeMode.system;
  void _toggleTheme() {
    setState(() {
      _themeMode = _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    });
  }
  @override
  Widget build(BuildContext context) {
    return MaterialApp( title: 'Expense & Bill Tracker',
      debugShowCheckedModeBanner: false, themeMode: _themeMode,
      theme: ThemeData( useMaterial3: true,
        colorScheme: ColorScheme.fromSeed( seedColor: Colors.deepOrange,
          brightness: Brightness.light,
        ),
      ), darkTheme: ThemeData(
        useMaterial3: true, colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepOrange, brightness: Brightness.dark,
        ),
      ), home: ExpenseHomePage(onToggleTheme: _toggleTheme),
    );
  }
}
class Expense {
  Expense({
    required this.id, required this.title,
    required this.category, required this.amount,
    required this.date, required this.isPaid,
    required this.note,
  });
  final int id;
  String title;
  String category;
  double amount; // PKR
  DateTime date;
  bool isPaid;
  String note;
  bool get isBill =>
      category == 'Electricity' || category == 'Gas' ||
      category == 'Internet' || category == 'Mobile';
}
const List<String> kCategories = <String>[
  'Electricity', 'Gas',
  'Internet', 'Mobile',
  'Groceries', 'Transport',
  'Education', 'Health',
  'Other',
];
const List<String> kFilters = <String>['All', 'Paid', 'Unpaid', 'Bills'];
const double kMonthlyBudget = 80000;
String formatPkr(double amount) {
  final rounded = amount.round();
  final digits = rounded.abs().toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) {
      buffer.write(',');
    }
    buffer.write(digits[i]);
  }
  return 'PKR ${rounded < 0 ? '-' : ''}$buffer';
}
String formatDate(DateTime date) {
  const months = <String>[
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  return '${date.day} ${months[date.month - 1]} ${date.year}';
}
class ExpenseHomePage extends StatefulWidget {
  const ExpenseHomePage({super.key, required this.onToggleTheme});
  final VoidCallback onToggleTheme;
  @override
  State<ExpenseHomePage> createState() => _ExpenseHomePageState();
}
class _ExpenseHomePageState extends State<ExpenseHomePage> {
  final List<Expense> _expenses = <Expense>[
    Expense( id: 1,
      title: 'FESCO electricity bill', category: 'Electricity',
      amount: 8450, date: DateTime.now().subtract(const Duration(days: 3)),
      isPaid: false, note: 'Due before the 28th to avoid late surcharge.',
    ), Expense(
      id: 2, title: 'SNGPL gas bill',
      category: 'Gas', amount: 1320,
      date: DateTime.now().subtract(const Duration(days: 5)), isPaid: true,
      note: 'Paid through mobile banking.',
    ), Expense(
      id: 3, title: 'PTCL internet bill',
      category: 'Internet', amount: 2899,
      date: DateTime.now().subtract(const Duration(days: 2)), isPaid: false,
      note: 'Fibre package, needed for online classes and MS research.',
    ), Expense(
      id: 4, title: 'Mobile monthly package',
      category: 'Mobile', amount: 1200,
      date: DateTime.now().subtract(const Duration(days: 6)), isPaid: true,
      note: 'Calls, SMS and data bundle.',
    ), Expense(
      id: 5, title: 'Monthly groceries - Utility Store',
      category: 'Groceries', amount: 18500,
      date: DateTime.now().subtract(const Duration(days: 8)), isPaid: true,
      note: 'Flour, rice, oil, sugar and pulses for the month.',
    ), Expense(
      id: 6, title: 'Petrol for bike',
      category: 'Transport', amount: 4000,
      date: DateTime.now().subtract(const Duration(days: 4)), isPaid: true,
      note: 'School and university travel in Sargodha.',
    ), Expense(
      id: 7, title: 'University semester books',
      category: 'Education', amount: 6500,
      date: DateTime.now().subtract(const Duration(days: 10)), isPaid: true,
      note: 'MS IT course books and photocopies.',
    ), Expense(
      id: 8, title: 'Pharmacy - routine medicine',
      category: 'Health', amount: 2350,
      date: DateTime.now().subtract(const Duration(days: 7)), isPaid: true,
      note: 'Monthly medicine from local pharmacy.',
    ), Expense(
      id: 9, title: 'Vegetables and fruit - weekly',
      category: 'Groceries', amount: 3200,
      date: DateTime.now().subtract(const Duration(days: 1)), isPaid: true,
      note: 'Weekly sabzi from the local market.',
    ),
  ];
  String _searchQuery = '';
  String _filter = 'All';
  int _nextId = 10;
  List<Expense> get _thisMonthExpenses {
    final now = DateTime.now();
    return _expenses
        .where((entry) => entry.date.year == now.year && entry.date.month == now.month)
        .toList();
  }
  List<Expense> get _filteredExpenses {
    final query = _searchQuery.trim().toLowerCase();
    final result = _expenses.where((expense) {
      final matchesFilter = switch (_filter) {
        'Paid' => expense.isPaid, 'Unpaid' => !expense.isPaid,
        'Bills' => expense.isBill, _ => true,
      };
      final matchesSearch = query.isEmpty || expense.title.toLowerCase().contains(query) ||
          expense.category.toLowerCase().contains(query);
      return matchesFilter && matchesSearch;
    }).toList();
    result.sort((a, b) => b.date.compareTo(a.date));
    return result;
  }
  double get _monthlyTotal =>
      _thisMonthExpenses.fold(0, (sum, entry) => sum + entry.amount);
  double get _paidTotal => _thisMonthExpenses
      .where((entry) => entry.isPaid)
      .fold(0, (sum, entry) => sum + entry.amount);
  double get _unpaidTotal => _monthlyTotal - _paidTotal;
  Map<String, double> get _categoryTotals {
    final totals = <String, double>{};
    for (final expense in _thisMonthExpenses) {
      totals[expense.category] = (totals[expense.category] ?? 0) + expense.amount;
    }
    return totals;
  }
  IconData _categoryIcon(String category) {
    switch (category) {
      case 'Electricity': return Icons.bolt;
      case 'Gas': return Icons.local_fire_department;
      case 'Internet': return Icons.wifi;
      case 'Mobile': return Icons.smartphone;
      case 'Groceries': return Icons.shopping_basket;
      case 'Transport': return Icons.directions_bike;
      case 'Education': return Icons.school;
      case 'Health': return Icons.local_pharmacy;
      default: return Icons.receipt_long;
    }
  }
  void _togglePaid(Expense expense) {
    setState(() => expense.isPaid = !expense.isPaid);
    ScaffoldMessenger.of(context).showSnackBar( SnackBar(
        content: Text( '${expense.title} marked ${expense.isPaid ? 'paid' : 'unpaid'}',
        ),
      ),
    );
  }
  Future<void> _confirmDelete(Expense expense) async {
    final confirmed = await showDialog<bool>( context: context,
      builder: (dialogContext) => AlertDialog( title: const Text('Delete expense?'),
        content: Text( 'Remove "${expense.title}" (${formatPkr(expense.amount)})? '
          'This cannot be undone.',
        ), actions: [
          TextButton( onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ), FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true), child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      setState(() => _expenses.removeWhere((entry) => entry.id == expense.id));
    }
  }
  void _showDetails(Expense expense) {
    showModalBottomSheet<void>( context: context,
      showDragHandle: true, builder: (sheetContext) {
        return Padding( padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
          child: Column( mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row( children: [
                  Icon(_categoryIcon(expense.category), size: 32), const SizedBox(width: 12),
                  Expanded( child: Text(
                      expense.title, style: Theme.of(sheetContext).textTheme.titleLarge,
                    ),
                  ), Chip(
                    label: Text(expense.isPaid ? 'Paid' : 'Unpaid'),
                    backgroundColor: (expense.isPaid
                            ? Colors.green
                            : Theme.of(sheetContext).colorScheme.error)
                        .withValues(alpha: 0.15),
                  ),
                ],
              ), const SizedBox(height: 16),
              _detailRow(sheetContext, Icons.payments, 'Amount', formatPkr(expense.amount)),
              _detailRow(sheetContext, Icons.category, 'Category', expense.category),
              _detailRow(sheetContext, Icons.event, 'Date', formatDate(expense.date)),
              _detailRow( sheetContext, Icons.notes, 'Note', expense.note),
              const SizedBox(height: 20), Wrap(
                spacing: 8, runSpacing: 8,
                children: [
                  FilledButton.icon( onPressed: () {
                      Navigator.of(sheetContext).pop();
                      _togglePaid(expense);
                    }, icon: Icon(expense.isPaid
                        ? Icons.undo
                        : Icons.check_circle), label:
                        Text(expense.isPaid ? 'Mark unpaid' : 'Mark paid'),
                  ), OutlinedButton.icon(
                    onPressed: () {
                      Navigator.of(sheetContext).pop();
                      _openEditor(expense);
                    }, icon: const Icon(Icons.edit),
                    label: const Text('Edit'),
                  ), OutlinedButton.icon(
                    onPressed: () {
                      Navigator.of(sheetContext).pop();
                      _confirmDelete(expense);
                    }, icon: const Icon(Icons.delete_outline),
                    label: const Text('Delete'),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
  Widget _detailRow(
      BuildContext context, IconData icon, String label, String value) {
    return Padding( padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row( crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20), const SizedBox(width: 12),
          SizedBox( width: 90,
            child: Text( label,
              style: Theme.of(context).textTheme.labelLarge,
            ),
          ), Expanded(child: Text(value)),
        ],
      ),
    );
  }
  Future<void> _openEditor([Expense? existing]) async {
    final formKey = GlobalKey<FormState>();
    final titleController = TextEditingController(text: existing?.title ?? '');
    final amountController = TextEditingController(
      text: existing == null ? '' : existing.amount.round().toString(),
    );
    final noteController = TextEditingController(text: existing?.note ?? '');
    var category = existing?.category ?? kCategories.first;
    var isPaid = existing?.isPaid ?? true;
    var date = existing?.date ?? DateTime.now();
    final saved = await showDialog<bool>( context: context,
      builder: (dialogContext) {
        return StatefulBuilder( builder: (context, setDialogState) {
            return AlertDialog( title: Text(existing == null ? 'Add expense' : 'Edit expense'),
              content: SingleChildScrollView( child: Form(
                  key: formKey, child: Column(
                    mainAxisSize: MainAxisSize.min, children: [
                      TextFormField( controller: titleController,
                        decoration: const InputDecoration( labelText: 'Title',
                          hintText: 'e.g. FESCO electricity bill',
                        ), validator: (value) =>
                            value == null || value.trim().isEmpty
                                ? 'Title is required'
                                : null,
                      ), const SizedBox(height: 12),
                      DropdownButtonFormField<String>( value: category,
                        decoration: const InputDecoration(labelText: 'Category'),
                        items: kCategories
                            .map((entry) => DropdownMenuItem<String>( value: entry,
                                  child: Text(entry),
                                ))
                            .toList(), onChanged: (value) => setDialogState(
                            () => category = value ?? category),
                      ), const SizedBox(height: 12),
                      TextFormField( controller: amountController,
                        keyboardType: const TextInputType.numberWithOptions( decimal: true,
                        ), decoration: const InputDecoration(
                          labelText: 'Amount (PKR)', prefixText: 'PKR ',
                        ), validator: (value) {
                          final parsed = double.tryParse(value ?? '');
                          if (parsed == null || parsed <= 0) {
                            return 'Enter an amount greater than 0';
                          }
                          return null;
                        },
                      ), const SizedBox(height: 12),
                      ListTile( contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.event), title: const Text('Date'),
                        subtitle: Text(formatDate(date)),
                        trailing: const Icon(Icons.calendar_month), onTap: () async {
                          final picked = await showDatePicker( context: context,
                            initialDate: date, firstDate: DateTime.now()
                                .subtract(const Duration(days: 730)), lastDate: DateTime.now()
                                .add(const Duration(days: 365)),
                          );
                          if (picked != null) {
                            setDialogState(() => date = picked);
                          }
                        },
                      ), SwitchListTile(
                        contentPadding: EdgeInsets.zero, title: const Text('Paid'),
                        subtitle: Text( isPaid ? 'Already paid' : 'Still to pay',
                        ), value: isPaid,
                        onChanged: (value) => setDialogState(() => isPaid = value),
                      ), TextFormField(
                        controller: noteController, maxLines: 2,
                        decoration: const InputDecoration(labelText: 'Note'),
                      ),
                    ],
                  ),
                ),
              ), actions: [
                TextButton( onPressed: () => Navigator.of(dialogContext).pop(false),
                  child: const Text('Cancel'),
                ), FilledButton(
                  onPressed: () {
                    if (formKey.currentState?.validate() ?? false) {
                      Navigator.of(dialogContext).pop(true);
                    }
                  }, child: const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );
    if (saved != true) {
      return;
    }
    setState(() {
      if (existing == null) {
        _expenses.add( Expense(
            id: _nextId++, title: titleController.text.trim(),
            category: category, amount: double.parse(amountController.text.trim()),
            date: date, isPaid: isPaid,
            note: noteController.text.trim(),
          ),
        );
      } else {
        existing.title = titleController.text.trim();
        existing.category = category;
        existing.amount = double.parse(amountController.text.trim());
        existing.date = date;
        existing.isPaid = isPaid;
        existing.note = noteController.text.trim();
      }
    });
  }
  Widget _summaryCard() {
    final scheme = Theme.of(context).colorScheme;
    final progress = (_monthlyTotal / kMonthlyBudget).clamp(0.0, 1.0);
    final totals = _categoryTotals;
    final sortedCategories = totals.keys.toList()
      ..sort((a, b) => totals[b]!.compareTo(totals[a]!));
    final maxCategory = sortedCategories.isEmpty ? 1.0 : totals[sortedCategories.first]!;
    return Card( child: Padding(
        padding: const EdgeInsets.all(16), child: Column(
          crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row( mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text( 'This month',
                  style: Theme.of(context).textTheme.titleMedium,
                ), Text(
                  formatPkr(_monthlyTotal), style: Theme.of(context).textTheme.titleLarge,
                ),
              ],
            ), const SizedBox(height: 8),
            LinearProgressIndicator( value: progress,
              minHeight: 10, borderRadius: BorderRadius.circular(8),
              color: progress > 0.9 ? scheme.error : scheme.primary,
            ), const SizedBox(height: 6),
            Text( 'Budget ${formatPkr(kMonthlyBudget)} • '
              '${(progress * 100).round()}% used • '
              'Paid ${formatPkr(_paidTotal)} • '
              'Unpaid ${formatPkr(_unpaidTotal)}', style: Theme.of(context).textTheme.bodySmall,
            ), if (sortedCategories.isNotEmpty) ...[
              const SizedBox(height: 16), Text(
                'Spending by category', style: Theme.of(context).textTheme.titleSmall,
              ), const SizedBox(height: 8),
              for (final category in sortedCategories)
                Padding( padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row( children: [
                      Icon(_categoryIcon(category), size: 18), const SizedBox(width: 8),
                      SizedBox(width: 92, child: Text(category)), Expanded(
                        child: LinearProgressIndicator( value: totals[category]! / maxCategory,
                          minHeight: 8, borderRadius: BorderRadius.circular(6),
                        ),
                      ), const SizedBox(width: 8),
                      Text(formatPkr(totals[category]!)),
                    ],
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final visible = _filteredExpenses;
    return Scaffold( appBar: AppBar(
        title: const Text('Expense & Bill Tracker'), actions: [
          IconButton( tooltip: 'Toggle dark mode',
            onPressed: widget.onToggleTheme, icon: const Icon(Icons.brightness_6),
          ),
        ],
      ), floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openEditor(), icon: const Icon(Icons.add),
        label: const Text('Add expense'),
      ), body: Column(
        children: [
          Padding( padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Column( crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text( 'Monthly Expenses & Bills',
                  style: Theme.of(context).textTheme.headlineSmall,
                ), const SizedBox(height: 4),
                Text( 'Sample household expenses in PKR for a family in '
                  'Sargodha.', style: Theme.of(context).textTheme.bodyMedium,
                ), const SizedBox(height: 12),
                _summaryCard(), const SizedBox(height: 12),
                SearchBar( hintText: 'Search title or category',
                  leading: const Icon(Icons.search), onChanged: (value) =>
                      setState(() => _searchQuery = value),
                ), const SizedBox(height: 12),
                Row( children: [
                    for (final filter in kFilters)
                      Padding( padding: const EdgeInsets.only(right: 8),
                        child: FilterChip( label: Text(filter),
                          selected: _filter == filter, onSelected: (_) =>
                              setState(() => _filter = filter),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ), Expanded(
            child: visible.isEmpty
                ? Center( child: Padding(
                      padding: const EdgeInsets.all(32), child: Column(
                        mainAxisSize: MainAxisSize.min, children: [
                          Icon(Icons.search_off, size: 56, color: scheme.outline),
                          const SizedBox(height: 12), Text(
                            'No expenses found', style:
                                Theme.of(context).textTheme.titleMedium,
                          ), const SizedBox(height: 4),
                          const Text( 'Try a different search or filter.',
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.builder( padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                    itemCount: visible.length, itemBuilder: (context, index) {
                      final expense = visible[index];
                      return Card( child: ListTile(
                          leading: CircleAvatar( backgroundColor: scheme.primaryContainer,
                            child: Icon( _categoryIcon(expense.category),
                              color: scheme.onPrimaryContainer,
                            ),
                          ), title: Text(expense.title),
                          subtitle: Text( '${expense.category} • '
                            '${formatDate(expense.date)}',
                          ), trailing: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.end, children: [
                              Text( formatPkr(expense.amount),
                                style: Theme.of(context).textTheme.titleSmall,
                              ), Text(
                                expense.isPaid ? 'Paid' : 'Unpaid', style: TextStyle(
                                  color: expense.isPaid
                                      ? Colors.green
                                      : scheme.error, fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ), onTap: () => _showDetails(expense),
                          onLongPress: () => _confirmDelete(expense),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
