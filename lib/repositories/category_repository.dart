import '../database/db_helper.dart';
import '../models/category_model.dart';

class CategoryRepository {
  final DBHelper _db = DBHelper.instance;

  Future<List<CategoryModel>> getAll() => _db.getAllCategories();

  Future<int> add(CategoryModel category) => _db.insertCategory(category);

  Future<int> update(CategoryModel category) => _db.updateCategory(category);

  Future<int> delete(int id) => _db.deleteCategory(id);

  Future<void> replaceAll(List<CategoryModel> categories) => _db.replaceAllCategories(categories);
}
