import 'package:flutter_test/flutter_test.dart';
import 'package:hisab/utils/budget_status.dart';

void main() {
  test('BudgetProgress reports exceeded status once spending passes the limit', () {
    const progress = BudgetProgress(spent: 1200, limit: 1000);
    expect(progress.status, BudgetStatus.exceeded);
    expect(progress.exceededMessage("today's"), contains('₹200'));
  });

  test('BudgetProgress reports safe status below 70% of the limit', () {
    const progress = BudgetProgress(spent: 500, limit: 1000);
    expect(progress.status, BudgetStatus.safe);
  });
}
