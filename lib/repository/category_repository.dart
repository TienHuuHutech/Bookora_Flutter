// lib/repository/category_repository.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/category_model.dart';
import '../models/book_model.dart';
import '../utils/para_util.dart';

class CategoryRepository {
  final String baseUrl = ParaUtil.baseUrl;

  // Lấy tất cả danh mục
  Future<List<Category>> getAllCategories() async {
    final url = Uri.parse('$baseUrl/Category');
    final response = await http.get(url);
    if (response.statusCode == 200) {
      final List data = json.decode(response.body);
      return data.map((e) => Category.fromJson(e)).toList();
    } else {
      throw Exception('Failed to load categories');
    }
  }

  // LẤY SÁCH THEO DANH MỤC – GIỮ NGUYÊN
  Future<List<Book>> getBooksByCategory(int categoryId) async {
    final url = Uri.parse('$baseUrl/Category/$categoryId/books');
    final response = await http.get(url);
    if (response.statusCode == 200) {
      final List data = json.decode(response.body);
      return data.map((json) => Book.fromJson(json)).toList();
    } else if (response.statusCode == 404) {
      return [];
    } else {
      throw Exception('Failed to load books: ${response.statusCode}');
    }
  }

  // (TÙY CHỌN) Lấy tất cả sách – nếu không có BookRepository riêng
  Future<List<Book>> getAllBooks() async {
    final url = Uri.parse('$baseUrl/Book');
    final response = await http.get(url);
    if (response.statusCode == 200) {
      final List data = json.decode(response.body);
      return data.map((json) => Book.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load all books');
    }
  }
}
