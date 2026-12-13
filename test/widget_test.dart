import 'package:campus_expense_tracker/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Home screen lists all four learning modules',
      (WidgetTester tester) async {
    await tester.pumpWidget(const ExpenseApp());

    expect(find.text('Campus Expense Tracker'), findsOneWidget);
    expect(find.text('M01'), findsOneWidget);
    expect(find.text('M02'), findsOneWidget);
    expect(find.text('M03'), findsOneWidget);
    expect(find.text('M04'), findsOneWidget);
  });
}
