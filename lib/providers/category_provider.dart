import 'package:flutter/material.dart';

import '../models/category_model.dart';
import '../repositories/category_repository.dart';

class CategoryProvider extends ChangeNotifier {
  final CategoryRepository _repo = CategoryRepository();

  List<CategoryModel> _categories = [];
  bool _loading = true;

  List<CategoryModel> get categories => _categories;
  bool get loading => _loading;

  Future<void> load() async {
    _loading = true;
    notifyListeners();
    _categories = await _repo.getAll();
    _loading = false;
    notifyListeners();
  }

  CategoryModel? byName(String name) {
    for (final c in _categories) {
      if (c.name == name) return c;
    }
    return null;
  }

  Future<void> addCategory(CategoryModel category) async {
    await _repo.add(category);
    await load();
  }

  Future<void> updateCategory(CategoryModel category) async {
    await _repo.update(category);
    await load();
  }

  Future<void> deleteCategory(int id) async {
    await _repo.delete(id);
    await load();
  }

  Future<void> replaceAll(List<CategoryModel> categories) async {
    await _repo.replaceAll(categories);
    await load();
  }
}
