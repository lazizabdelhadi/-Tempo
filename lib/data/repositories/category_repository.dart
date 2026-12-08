import '../database/database_helper.dart';
import '../models/category_model.dart';

abstract class CategoryRepository {
  Future<List<CategoryModel>> getAllCategories();
  Future<CategoryModel> createCategory(CategoryModel category);
  Future<void> updateCategory(CategoryModel category);
  Future<void> deleteCategory(int id);
}

class SqliteCategoryRepository implements CategoryRepository {
  SqliteCategoryRepository(this._dbHelper);

  final DatabaseHelper _dbHelper;

  @override
  Future<List<CategoryModel>> getAllCategories() async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      'categories',
      orderBy: 'is_default DESC, id ASC',
    );
    return rows.map(CategoryModel.fromMap).toList();
  }

  @override
  Future<CategoryModel> createCategory(CategoryModel category) async {
    final db = await _dbHelper.database;
    final id = await db.insert('categories', category.toMap());
    return category.copyWith(id: id);
  }

  @override
  Future<void> updateCategory(CategoryModel category) async {
    if (category.id == null) {
      throw ArgumentError('Category id cannot be null when updating');
    }
    final db = await _dbHelper.database;
    await db.update(
      'categories',
      category.toMap(),
      where: 'id = ?',
      whereArgs: <Object?>[category.id],
    );
  }

  @override
  Future<void> deleteCategory(int id) async {
    final db = await _dbHelper.database;
    await db.delete('categories', where: 'id = ?', whereArgs: <Object?>[id]);
  }
}
