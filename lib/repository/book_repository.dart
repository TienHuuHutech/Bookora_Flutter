import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/book_model.dart';
import '../utils/para_util.dart';
import '../models/book_detail.dart';

class BookRepository {
  final String baseUrl = ParaUtil.baseUrl;

  Future<List<Book>> getAllBooks() async {
    final url = Uri.parse('$baseUrl/Book');

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((json) => Book.fromJson(json)).toList();
    } else {
      throw Exception('Không thể tải danh sách sách (${response.statusCode})');
    }
  }
  /// Lấy chi tiết sách theo id
  Future<BookDetail> getBookDetail(int id) async {
    final url = Uri.parse('$baseUrl/Book/$id');

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = json.decode(response.body);
      return BookDetail.fromJson(data);
    } else {
      throw Exception('Không thể tải chi tiết sách (${response.statusCode})');
    }
  }
}
