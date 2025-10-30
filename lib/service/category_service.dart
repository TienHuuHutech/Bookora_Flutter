import '../models/category_model.dart';
import '../models/book_model.dart';
import '../repository/category_repository.dart';

class CategoryService {
  final CategoryRepository _repo = CategoryRepository();

  Future<List<Category>> fetchCategories() async {
    return await _repo.getAllCategories();
  }

  Future<List<Book>> fetchBooksByCategory(int categoryId) async {
    return await _repo.getBooksByCategory(categoryId);
  }
}
