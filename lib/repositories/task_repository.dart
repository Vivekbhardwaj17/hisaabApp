import '../database/db_helper.dart';
import '../models/task_model.dart';

class TaskRepository {
  final DBHelper _db = DBHelper.instance;

  Future<List<TaskModel>> getAll() => _db.getAllTasks();

  Future<int> add(TaskModel task) => _db.insertTask(task);

  Future<int> update(TaskModel task) => _db.updateTask(task);

  Future<int> delete(int id) => _db.deleteTask(id);
}
