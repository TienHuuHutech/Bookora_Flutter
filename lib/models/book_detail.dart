import 'author_model.dart';

class BookDetail {
  final int bookId;
  final String title;
  final String isbn;
  final String description;
  final int pageCount;
  final int publicationYear;
  final double price;
  final double discountPrice;
  final int stockQuantity;
  final String coverImageUrl;
  final String bookFormat;
  final String dimensions;
  final int soldCount;
  final int publisherId;
  final String publisherName;
  final List<Author> authors;

  BookDetail({
    required this.bookId,
    required this.title,
    required this.isbn,
    required this.description,
    required this.pageCount,
    required this.publicationYear,
    required this.price,
    required this.discountPrice,
    required this.stockQuantity,
    required this.coverImageUrl,
    required this.bookFormat,
    required this.dimensions,
    required this.soldCount,
    required this.publisherId,
    required this.publisherName,
    required this.authors,
  });

  factory BookDetail.fromJson(Map<String, dynamic> json) {
    var authorsList = json['authors'] as List? ?? [];
    List<Author> authors = authorsList.map((a) => Author.fromJson(a)).toList();

    return BookDetail(
      bookId: json['bookId'],
      title: json['title'],
      isbn: json['isbn'],
      description: json['description'],
      pageCount: json['pageCount'] ?? 0,
      publicationYear: json['publicationYear'] ?? 0,
      price: (json['price'] ?? 0).toDouble(),
      discountPrice: (json['discountPrice'] ?? 0).toDouble(),
      stockQuantity: json['stockQuantity'] ?? 0,
      coverImageUrl: json['coverImageUrl'] ?? '',
      bookFormat: json['bookFormat'] ?? '',
      dimensions: json['dimensions'] ?? '',
      soldCount: json['soldCount'] ?? 0,
      publisherId: json['publisherId'] ?? 0,
      publisherName: json['publisherName'] ?? '',
      authors: authors,
    );
  }
}
