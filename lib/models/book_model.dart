class Book {
  final int bookId;
  final String title;
  final String? isbn;
  final String? description;
  final int? pageCount;
  final int? publicationYear;
  final double price;
  final double? discountPrice;
  final int stockQuantity;
  final String? coverImageUrl;
  final String? bookFormat; // Bìa cứng, bìa mềm, ebook
  final String? dimensions; // Kích thước sách
  final int soldCount;
  final int? publisherId;

  // final Publisher? publisher;
  // final List<BookAuthor>? bookAuthors;
  // final List<BookCategory>? bookCategories;
  // final List<BookImage>? bookImages;

  Book({
    required this.bookId,
    required this.title,
    this.isbn,
    this.description,
    this.pageCount,
    this.publicationYear,
    required this.price,
    this.discountPrice,
    required this.stockQuantity,
    this.coverImageUrl,
    this.bookFormat,
    this.dimensions,
    required this.soldCount,
    this.publisherId,
  });

  /// Parse từ JSON (nhận từ API)
  factory Book.fromJson(Map<String, dynamic> json) {
    return Book(
      bookId: json['bookId'] ?? 0,
      title: json['title'] ?? '',
      isbn: json['isbn'],
      description: json['description'],
      pageCount: json['pageCount'],
      publicationYear: json['publicationYear'],
      price: (json['price'] ?? 0).toDouble(),
      discountPrice: json['discountPrice'] != null
          ? (json['discountPrice']).toDouble()
          : null,
      stockQuantity: json['stockQuantity'] ?? 0,
      coverImageUrl: json['coverImageUrl'],
      bookFormat: json['bookFormat'],
      dimensions: json['dimensions'],
      soldCount: json['soldCount'] ?? 0,
      publisherId: json['publisherId'],
    );
  }

  /// Chuyển sang JSON (gửi lên API)
  Map<String, dynamic> toJson() {
    return {
      'bookId': bookId,
      'title': title,
      'isbn': isbn,
      'description': description,
      'pageCount': pageCount,
      'publicationYear': publicationYear,
      'price': price,
      'discountPrice': discountPrice,
      'stockQuantity': stockQuantity,
      'coverImageUrl': coverImageUrl,
      'bookFormat': bookFormat,
      'dimensions': dimensions,
      'soldCount': soldCount,
      'publisherId': publisherId,
    };
  }
}
