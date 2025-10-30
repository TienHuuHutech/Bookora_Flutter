import '../models/book_model.dart';
import '../models/book_detail.dart';
import '../repository/book_repository.dart';

class BookService {
  final BookRepository _repository = BookRepository();

  /// Lấy tất cả sách
  Future<List<Book>> fetchBooks() async {
    return await _repository.getAllBooks();
  }

  /// Lấy chi tiết sách theo id
  Future<BookDetail> fetchBookDetail(int id) async {
    return await _repository.getBookDetail(id);
  }
}
