import '../database/db_helper.dart';
import '../models/expense_model.dart';

class ExpenseRepository {
  final DBHelper _db = DBHelper.instance;

  Future<List<ExpenseModel>> getAll() => _db.getAllExpenses();

  Future<int> add(ExpenseModel expense) => _db.insertExpense(expense);

  Future<int> update(ExpenseModel expense) => _db.updateExpense(expense);

  Future<int> delete(int id) => _db.deleteExpense(id);

  Future<void> replaceAll(List<ExpenseModel> expenses) => _db.replaceAllExpenses(expenses);
}
