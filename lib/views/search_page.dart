import 'package:flutter/material.dart';
import '../models/book_model.dart';
import '../repository/book_repository.dart';
import '../components/book_grid.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final TextEditingController _controller = TextEditingController();
  List<Book> _books = [];
  List<Book> _filteredBooks = [];

  @override
  void initState() {
    super.initState();
    _loadBooks();
  }

  Future<void> _loadBooks() async {
    final books = await BookRepository().getAllBooks();
    setState(() {
      _books = books;
      _filteredBooks = books;
    });
  }

  void _searchBooks(String query) {
    if (query.isEmpty) {
      setState(() => _filteredBooks = _books);
    } else {
      setState(() {
        _filteredBooks = _books
            .where(
              (book) => book.title.toLowerCase().contains(query.toLowerCase()),
            )
            .toList();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      // ✅ bọc toàn bộ để tránh đè tai thỏ
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              // 🔍 Thanh tìm kiếm tùy chỉnh (không dùng AppBar)
              Row(
                children: [
                  // Nút quay lại
                  IconButton(
                    icon: const Icon(Icons.arrow_back),
                    onPressed: () => Navigator.pop(context),
                  ),
                  // Ô nhập tìm kiếm
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      autofocus: true,
                      onChanged: _searchBooks,
                      decoration: InputDecoration(
                        hintText: 'Tìm kiếm sách...',
                        prefixIcon: const Icon(Icons.search),
                        filled: true,
                        fillColor: Colors.grey[200],
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(vertical: 0),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // 🔹 Kết quả tìm kiếm
              Expanded(
                child: _filteredBooks.isEmpty
                    ? const Center(child: Text('Không tìm thấy kết quả'))
                    : BookGrid(books: _filteredBooks),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}
