import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/book_detail.dart';
import '../service/book_service.dart';
import '../service/cart_service.dart';
import '../service/auth_service.dart';

class BookDetailPage extends StatefulWidget {
  final int bookId;
  const BookDetailPage({super.key, required this.bookId});

  @override
  State<BookDetailPage> createState() => _BookDetailPageState();
}

class _BookDetailPageState extends State<BookDetailPage> {
  final BookService _bookService = BookService();
  final CartService _cartService = CartService();
  final AuthService _authService = AuthService();

  late Future<BookDetail> _bookDetail;
  int quantity = 1;
  bool isAdding = false;

  @override
  void initState() {
    super.initState();
    _bookDetail = _bookService.fetchBookDetail(widget.bookId);
  }

  String formatCurrency(num price) {
    final format = NumberFormat("#,##0", "vi_VN");
    return format.format(price);
  }

  Future<void> _addToCart(int bookId, int quantity) async {
    setState(() => isAdding = true);

    final token = await _authService.getAccessToken();
    if (token == null || token.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Vui lòng đăng nhập')));
      setState(() => isAdding = false);
      return;
    }

    try {
      await _cartService.addBook(token, bookId, quantity);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Đã thêm vào giỏ hàng')));
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Thêm vào giỏ hàng thất bại: $e')));
    } finally {
      setState(() => isAdding = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Chi tiết sách')),
      body: FutureBuilder<BookDetail>(
        future: _bookDetail,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Lỗi: ${snapshot.error}'));
          } else if (!snapshot.hasData) {
            return const Center(child: Text('Không có dữ liệu'));
          }

          final book = snapshot.data!;
          final hasDiscount =
              book.discountPrice > 0 && book.discountPrice < book.price;
          final discountPercent = hasDiscount
              ? ((1 - (book.discountPrice / book.price)) * 100).round()
              : 0;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Image.network(
                    book.coverImageUrl,
                    height: 250,
                    errorBuilder: (context, error, stackTrace) =>
                        const Icon(Icons.image_not_supported, size: 50),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  book.title,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text('NXB: ${book.publisherName}'),
                Text('ISBN: ${book.isbn}'),
                Text('Số trang: ${book.pageCount}'),
                Text('Năm xuất bản: ${book.publicationYear}'),
                Text('Định dạng: ${book.bookFormat}'),
                Text('Kích thước: ${book.dimensions}'),
                const SizedBox(height: 8),
                if (hasDiscount) ...[
                  Text(
                    'Giá khuyến mãi: ${formatCurrency(book.discountPrice)} đ',
                    style: const TextStyle(
                      color: Colors.red,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'Giá gốc: ${formatCurrency(book.price)} đ',
                    style: const TextStyle(
                      color: Colors.grey,
                      decoration: TextDecoration.lineThrough,
                    ),
                  ),
                  Text(
                    '-$discountPercent%',
                    style: const TextStyle(color: Colors.green),
                  ),
                ] else ...[
                  Text(
                    'Giá: ${formatCurrency(book.price)} đ',
                    style: const TextStyle(
                      color: Colors.red,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
                const SizedBox(height: 8),
                Text(
                  'Đã bán: ${book.soldCount}',
                  style: const TextStyle(color: Colors.grey),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Tác giả:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                ...book.authors.map((a) => Text(a.name)).toList(),
                const SizedBox(height: 16),
                const Text(
                  'Mô tả:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(book.description),
                const SizedBox(height: 24),

                // Nút tăng/giảm số lượng + Thêm vào giỏ
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.remove),
                      onPressed: quantity > 1
                          ? () => setState(() => quantity--)
                          : null,
                    ),
                    Text(
                      quantity.toString(),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.add),
                      onPressed: () => setState(() => quantity++),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: isAdding
                            ? null
                            : () => _addToCart(book.bookId, quantity),
                        child: isAdding
                            ? const CircularProgressIndicator(
                                color: Colors.white,
                              )
                            : const Text('Thêm vào giỏ hàng'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
