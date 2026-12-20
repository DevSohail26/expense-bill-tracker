import 'package:flutter_test/flutter_test.dart';
import 'package:expense_bill_tracker/main.dart';

void main() {
  testWidgets('Expense & Bill Tracker app loads with its title', (tester) async {
    await tester.pumpWidget(const ExpenseBillTrackerApp());
    expect(find.text('Expense & Bill Tracker'), findsWidgets);
  });
}
