import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/cart_item_model.dart';
import '../utils/para_util.dart';

class CartRepository {
  final String baseUrl = ParaUtil.baseUrl;

  Future<List<CartItem>> getCart(String token) async {
    final url = Uri.parse('$baseUrl/Cart');
    final response = await http.get(
      url,
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((json) => CartItem.fromJson(json)).toList();
    } else {
      throw Exception('Không thể tải giỏ hàng (${response.statusCode})');
    }
  }

  Future<CartItem> addToCart(String token, int bookId, int quantity) async {
    final url = Uri.parse('$baseUrl/Cart');
    final response = await http.post(
      url,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: json.encode({'bookId': bookId, 'quantity': quantity}),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      // parse đúng object
      final data = json.decode(response.body);
      return CartItem.fromJson(data);
    } else {
      throw Exception(
        'Thêm vào giỏ hàng thất bại (${response.statusCode})\n${response.body}',
      );
    }
  }


  Future<void> updateQuantity(String token, int cartId, int quantity) async {
    final url = Uri.parse('$baseUrl/Cart/$cartId?quantity=$quantity');
    final response = await http.put(
      url,
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode != 204) {
      throw Exception('Cập nhật thất bại (${response.statusCode})');
    }
  }

  Future<void> removeItem(String token, int cartId) async {
    final url = Uri.parse('$baseUrl/Cart/$cartId');
    final response = await http.delete(
      url,
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode != 204) {
      throw Exception('Xóa thất bại (${response.statusCode})');
    }
  }
}
