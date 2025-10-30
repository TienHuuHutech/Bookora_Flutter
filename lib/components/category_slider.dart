import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/book_model.dart';
import '../views/book_detail_page.dart';
import '../service/category_service.dart';

class CategorySlider extends StatefulWidget {
  final int categoryId;
  final String categoryName;

  const CategorySlider({
    Key? key,
    required this.categoryId,
    required this.categoryName,
  }) : super(key: key);

  @override
  State<CategorySlider> createState() => _CategorySliderState();
}

class _CategorySliderState extends State<CategorySlider> {
  late Future<List<Book>> futureBooks;
  final CategoryService _service = CategoryService();

  static final _currencyFormat = NumberFormat.currency(
    locale: 'vi_VN',
    symbol: '₫',
    decimalDigits: 0,
  );

  @override
  void initState() {
    super.initState();
    futureBooks = _service.fetchBooksByCategory(widget.categoryId);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Text(
            widget.categoryName,
            style: const TextStyle(
              fontSize: 20, // 👈 Tăng từ 18 lên 20
              fontWeight: FontWeight.bold,
              color: Colors.black87, // 👈 THÊM: Màu đen rõ ràng
              decoration: TextDecoration.none,
              inherit: false,
              letterSpacing: 0.5, // 👈 THÊM: Khoảng cách chữ
            ),
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 230,
          child: FutureBuilder<List<Book>>(
            future: futureBooks,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                  child: SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                );
              }

              if (snapshot.hasError) {
                return const Center(
                  child: Text(
                    'Lỗi',
                    style: TextStyle(color: Colors.grey, fontSize: 13),
                  ),
                );
              }

              if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return const Center(
                  child: Text(
                    'Không có sách',
                    style: TextStyle(color: Colors.grey, fontSize: 13),
                  ),
                );
              }

              final books = snapshot.data!;

              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: books
                      .map(
                        (book) => _BookItem(
                          book: book,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    BookDetailPage(bookId: book.bookId),
                              ),
                            );
                          },
                        ),
                      )
                      .toList(),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}

// ===================================================================
// BOOK ITEM
// ===================================================================
class _BookItem extends StatelessWidget {
  final Book book;
  final VoidCallback onTap;

  const _BookItem({Key? key, required this.book, required this.onTap})
    : super(key: key);

  static const _titleStyle = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w500,
    color: Colors.black87,
    decoration: TextDecoration.none,
    inherit: false,
  );

  static const _priceStyle = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.bold,
    color: Colors.black87,
    decoration: TextDecoration.none,
    inherit: false,
  );

  static const _discountStyle = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.bold,
    color: Colors.red,
    decoration: TextDecoration.none,
    inherit: false,
  );

  static const _originalPriceStyle = TextStyle(
    fontSize: 11,
    color: Colors.grey,
    decoration: TextDecoration.lineThrough,
    decorationColor: Colors.grey,
    inherit: false,
  );

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        width: 130,
        margin: const EdgeInsets.only(right: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child:
                  book.coverImageUrl != null && book.coverImageUrl!.isNotEmpty
                  ? Image.network(
                      book.coverImageUrl!,
                      height: 170,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => _placeholder(),
                    )
                  : _placeholder(),
            ),
            const SizedBox(height: 6),
            Expanded(
              child: Text(
                book.title,
                style: _titleStyle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                softWrap: true,
              ),
            ),
            const SizedBox(height: 4),
            if (book.discountPrice != null) ...[
              Text(_formatPrice(book.discountPrice!), style: _discountStyle),
              const SizedBox(height: 2),
              Text(_formatPrice(book.price), style: _originalPriceStyle),
            ] else
              Text(_formatPrice(book.price), style: _priceStyle),
          ],
        ),
      ),
    );
  }

  Widget _placeholder() => Container(
    height: 170,
    color: Colors.grey[200],
    child: const Icon(Icons.book, size: 36, color: Colors.grey),
  );

  String _formatPrice(double price) {
    return _CategorySliderState._currencyFormat.format(price);
  }
}
