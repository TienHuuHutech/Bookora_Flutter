class Category {
  final int categoryId;
  final String categoryName;
  final String? description;
  final int? parentCategoryId;
  final List<BookCategory>? bookCategories;

  Category({
    required this.categoryId,
    required this.categoryName,
    this.description,
    this.parentCategoryId,
    this.bookCategories,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      categoryId: json['categoryId'],
      categoryName: json['categoryName'],
      description: json['description'],
      parentCategoryId: json['parentCategoryId'],
      bookCategories: (json['bookCategories'] as List<dynamic>?)
          ?.map((e) => BookCategory.fromJson(e))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'categoryId': categoryId,
      'categoryName': categoryName,
      'description': description,
      'parentCategoryId': parentCategoryId,
      'bookCategories': bookCategories?.map((e) => e.toJson()).toList(),
    };
  }
}

class BookCategory {
  final int bookCategoryId;
  final int bookId;
  final int categoryId;

  BookCategory({
    required this.bookCategoryId,
    required this.bookId,
    required this.categoryId,
  });

  factory BookCategory.fromJson(Map<String, dynamic> json) {
    return BookCategory(
      bookCategoryId: json['bookCategoryId'],
      bookId: json['bookId'],
      categoryId: json['categoryId'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'bookCategoryId': bookCategoryId,
      'bookId': bookId,
      'categoryId': categoryId,
    };
  }
}
