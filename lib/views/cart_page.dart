import 'dart:convert';
import 'package:bookora/views/checkout_page.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/cart_item_model.dart';
import '../utils/para_util.dart';

class CartPage extends StatefulWidget {
  const CartPage({super.key});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  List<CartItem> cartItems = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadCart();
  }

  // Lấy token từ SharedPreferences
  Future<String> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('access_token') ?? '';
  }

  // Load giỏ hàng
  Future<void> _loadCart() async {
    if (mounted) setState(() => isLoading = true);

    final token = await _getToken();
    if (token.isEmpty) {
      if (mounted) setState(() => isLoading = false);
      return;
    }

    try {
      final response = await http.get(
        Uri.parse('${ParaUtil.baseUrl}/Cart'),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (!mounted) return;

      if (response.statusCode == 200) {
        final List data = json.decode(response.body);
        if (mounted) {
          setState(() {
            cartItems = data.map((e) => CartItem.fromJson(e)).toList();
          });
        }
      } else {
        if (mounted) setState(() => cartItems = []);
      }
    } catch (e) {
      print('Lỗi load giỏ hàng: $e');
      if (mounted) setState(() => cartItems = []);
    }

    if (mounted) setState(() => isLoading = false);
  }

  // Xóa sản phẩm khỏi giỏ
  Future<void> _removeItem(int cartId) async {
    final token = await _getToken();
    if (token.isEmpty) return;

    try {
      final response = await http.delete(
        Uri.parse('${ParaUtil.baseUrl}/Cart/$cartId'),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (!mounted) return;

      if (response.statusCode == 204) _loadCart();
    } catch (e) {
      print('Lỗi xóa giỏ hàng: $e');
    }
  }

  // Cập nhật số lượng
  Future<void> _updateQuantity(int cartId, int quantity) async {
    if (quantity < 1) return;
    final token = await _getToken();
    if (token.isEmpty) return;

    try {
      final response = await http.put(
        Uri.parse('${ParaUtil.baseUrl}/Cart/$cartId?quantity=$quantity'),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (!mounted) return;
      if (response.statusCode == 204) _loadCart();
    } catch (e) {
      print('Lỗi cập nhật giỏ hàng: $e');
    }
  }

  // Tính tổng tiền
  double get totalPrice {
    return cartItems.fold(
      0.0,
      (sum, item) => sum + (item.discountPrice ?? item.price) * item.quantity,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Giỏ hàng')),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : cartItems.isEmpty
          ? const Center(child: Text('Giỏ hàng trống'))
          : SafeArea(
              child: Column(
                children: [
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      itemCount: cartItems.length,
                      itemBuilder: (context, index) {
                        final item = cartItems[index];
                        return Card(
                          margin: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Image
                                item.bookCover.isNotEmpty
                                    ? Image.network(
                                        item.bookCover,
                                        width: 50,
                                        height: 70,
                                        fit: BoxFit.cover,
                                        errorBuilder:
                                            (context, error, stackTrace) {
                                              return const Icon(
                                                Icons.book,
                                                size: 50,
                                              );
                                            },
                                      )
                                    : const Icon(Icons.book, size: 50),
                                const SizedBox(width: 12),

                                // Content
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.bookTitle,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Row(
                                        children: [
                                          IconButton(
                                            icon: const Icon(
                                              Icons.remove_circle_outline,
                                            ),
                                            onPressed: () => _updateQuantity(
                                              item.cartId,
                                              item.quantity - 1,
                                            ),
                                            padding: EdgeInsets.zero,
                                            constraints: const BoxConstraints(),
                                          ),
                                          Padding(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                            ),
                                            child: Text(
                                              '${item.quantity}',
                                              style: const TextStyle(
                                                fontSize: 16,
                                              ),
                                            ),
                                          ),
                                          IconButton(
                                            icon: const Icon(
                                              Icons.add_circle_outline,
                                            ),
                                            onPressed: () => _updateQuantity(
                                              item.cartId,
                                              item.quantity + 1,
                                            ),
                                            padding: EdgeInsets.zero,
                                            constraints: const BoxConstraints(),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),

                                // Price and delete
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      '${(item.discountPrice ?? item.price).toStringAsFixed(0)} đ',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: Colors.red,
                                        fontSize: 16,
                                      ),
                                    ),
                                    IconButton(
                                      icon: const Icon(
                                        Icons.delete,
                                        color: Colors.red,
                                      ),
                                      onPressed: () => _removeItem(item.cartId),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  // Tổng tiền và nút thanh toán
                  Container(
                    padding: const EdgeInsets.all(16),
                    color: Colors.grey[200],
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Tổng tiền: ${totalPrice.toStringAsFixed(0)} đ',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                        // Trong CartPage, thay phần ElevatedButton
                        ElevatedButton(
                          onPressed: cartItems.isEmpty
                              ? null
                              : () async {
                                  // Chuyển sang CheckoutPage và truyền cartItems
                                  final result = await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          CheckoutPage(cartItems: cartItems),
                                    ),
                                  );

                                  // Nếu đặt hàng thành công, reload giỏ hàng
                                  if (result == true) {
                                    _loadCart();
                                  }
                                },
                          child: const Text('Thanh toán'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
