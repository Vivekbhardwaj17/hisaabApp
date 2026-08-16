import 'package:flutter/material.dart';

import '../models/task_model.dart';
import '../repositories/task_repository.dart';

class TaskProvider extends ChangeNotifier {
  final TaskRepository _repo = TaskRepository();

  List<TaskModel> _tasks = [];
  bool _loading = true;

  List<TaskModel> get tasks => _tasks;
  bool get loading => _loading;

  Future<void> load() async {
    _loading = true;
    notifyListeners();
    _tasks = await _repo.getAll();
    _loading = false;
    notifyListeners();
  }

  Future<void> addTask(TaskModel task) async {
    await _repo.add(task);
    await load();
  }

  Future<void> updateTask(TaskModel task) async {
    await _repo.update(task);
    await load();
  }

  Future<void> deleteTask(int id) async {
    await _repo.delete(id);
    await load();
  }

  Future<void> toggleDone(TaskModel task) async {
    await _repo.update(task.copyWith(isDone: !task.isDone));
    await load();
  }
}
