import 'package:bookora/views/cart_page.dart';
import 'package:bookora/views/categories_page.dart';
import 'package:flutter/material.dart';
import '../components/search_bar.dart';
import '../components/book_grid.dart';
import '../components/banner_carousel.dart';
import '../components/category_slider.dart';
import '../components/bottom_bar.dart'; // THÊM DÒNG NÀY
import '../repository/book_repository.dart';
import '../models/book_model.dart';
import 'search_page.dart';
import 'package:bookora/views/profile_page.dart' as profile_view;


class HomePage extends StatefulWidget {
  final int tabIndex; // Nhận index từ MainPage (nếu cần)

  const HomePage({super.key, this.tabIndex = 0});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<Book> _books = [];
  int _currentIndex = 0; // Quản lý tab hiện tại

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.tabIndex;
    _loadBooks();
  }

  Future<void> _loadBooks() async {
    final books = await BookRepository().getAllBooks();
    setState(() => _books = books);
  }

  void _onTabTapped(int index) {
    setState(() => _currentIndex = index);
 
    // Điều hướng đến các trang khác (nếu cần)
    switch (index) {
      case 0:
        // Đang ở Trang chủ
        break;
      case 1:
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => profile_view.ProfileScreen()),
        );
        break;
      case 2:
        Navigator.push(
          context, 
          MaterialPageRoute(builder: (_) => CategoriesPage()),
        );
        break;
      case 3:
        //Navigator.pushNamed(context, '/cart');
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => CartPage()),
        );
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final banners = [
      'https://cdn1.fahasa.com/media/magentothem/banner7/TrangHalloween10_Resize840x320.png',
      'https://www.fahasa.com/media/wysiwyg/Thang-3-2020/1-Banner-chinh_920x420.jpg',
      'https://cdn1.fahasa.com/media/wysiwyg/Thang-6-2020/baosalemuaha_mainbanner_920x420.jpg',
    ];

    return Scaffold(
      // Dùng Scaffold để có bottomNavigationBar
      body: SafeArea(
        child: NestedScrollView(
          headerSliverBuilder: (context, innerBoxIsScrolled) => [
            // 1. Thanh tìm kiếm cố định
            SliverAppBar(
              backgroundColor: Colors.white,
              elevation: 2,
              pinned: true,
              floating: true,
              automaticallyImplyLeading: false,
              title: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: SearchBarComponent(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const SearchPage()),
                    );
                  },
                ),
              ),
            ),

            // 2. Banner
            SliverToBoxAdapter(
              child: Column(
                children: [
                  const SizedBox(height: 12),
                  BannerCarousel(imageUrls: banners),
                  const SizedBox(height: 12),
                ],
              ),
            ),

            // 3. CategorySlider riêng biệt
            const SliverToBoxAdapter(
              child: CategorySlider(
                categoryId: 7, // Tiểu Thuyết Việt Nam (6 sách)
                categoryName: "Tiểu Thuyết Việt Nam",
              ),
            ),
          ],

          // 4. BookGrid – giữ nguyên
          body: _books.isEmpty
              ? const Center(child: CircularProgressIndicator())
              : BookGrid(books: _books),
        ),
      ),

      // THÊM BOTTOM BAR
      bottomNavigationBar: BottomBar(
        currentIndex: _currentIndex,
        onTap: _onTabTapped,
      ),
    );
  }
}
