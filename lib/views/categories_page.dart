// lib/views/categories_page.dart
import 'package:bookora/repository/category_repository.dart';
import 'package:flutter/material.dart';
import '../components/category_card.dart';
import '../components/book_grid.dart';
import '../models/category_model.dart';
import '../models/book_model.dart';

class CategoriesPage extends StatefulWidget {
  const CategoriesPage({super.key});

  @override
  State<CategoriesPage> createState() => _CategoriesPageState();
}

class _CategoriesPageState extends State<CategoriesPage> {
  final CategoryRepository _repo = CategoryRepository();

  List<Category> _categories = [];
  List<Book> _books = [];
  String? _selectedCategoryName;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final categories = await _repo.getAllCategories();
      final books = await _repo.getAllBooks();
      setState(() {
        _categories = categories;
        _books = books;
        _selectedCategoryName = null;
        _isLoading = false;
      });
    } catch (e) {
      _showError(e.toString());
    }
  }

  Future<void> _loadBooksByCategory(int categoryId) async {
    setState(() => _isLoading = true);
    try {
      final books = await _repo.getBooksByCategory(categoryId);
      final categoryName = _categories
          .firstWhere(
            (c) => c.categoryId == categoryId,
            orElse: () => Category(categoryId: 0, categoryName: 'Không rõ'),
          )
          .categoryName;

      setState(() {
        _books = books;
        _selectedCategoryName = categoryName;
        _isLoading = false;
      });
    } catch (e) {
      _showError(e.toString());
    }
  }

  void _clearFilter() {
    _loadData();
  }

  void _showError(String msg) {
    setState(() => _isLoading = false);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Lỗi: $msg')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text('Danh mục sách'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 1,
        centerTitle: true,
        actions: [
          if (_selectedCategoryName != null)
            IconButton(
              icon: const Icon(Icons.clear),
              onPressed: _clearFilter,
              tooltip: 'Xóa bộ lọc',
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Row(
              children: [
                // Sidebar
                Container(
                  width: 120,
                  color: Colors.white,
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    itemCount: _categories.length,
                    itemBuilder: (context, index) {
                      final cat = _categories[index];
                      final isSelected = cat.categoryName == _selectedCategoryName;
                      return CategoryCard(
                        icon: _getIcon(cat.categoryName),
                        label: cat.categoryName,
                        isSelected: isSelected,
                        onTap: () => _loadBooksByCategory(cat.categoryId),
                      );
                    },
                  ),
                ),

                // Danh sách sách
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (_selectedCategoryName != null)
                          Padding(
                            padding: const EdgeInsets.only(left: 8, bottom: 12),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.filter_list,
                                  size: 18,
                                  color: Colors.blue,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  '$_selectedCategoryName (${_books.length} sách)',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        Expanded(
                          child: _books.isEmpty
                              ? Center(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.menu_book,
                                        size: 64,
                                        color: Colors.grey[400],
                                      ),
                                      const SizedBox(height: 16),
                                      Text(
                                        _selectedCategoryName != null
                                            ? 'Không có sách trong danh mục này'
                                            : 'Không có sách',
                                        style: TextStyle(
                                          fontSize: 16,
                                          color: Colors.grey[600],
                                        ),
                                      ),
                                    ],
                                  ),
                                )
                              : BookGrid(books: _books),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  IconData _getIcon(String name) {
    final map = {
      'Tiểu thuyết': Icons.book,
      'Khoa học': Icons.science,
      'Kinh doanh': Icons.business,
      'Tiểu thuyết VN': Icons.menu_book,
      'Sách thiếu nhi': Icons.child_care,
    };
    return map[name] ?? Icons.category;
  }
}
