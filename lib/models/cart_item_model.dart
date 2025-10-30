class CartItem {
  final int cartId;
  final int bookId;
  final String bookTitle;
  final String bookCover;
  final double price;
  final double? discountPrice; // thêm thuộc tính discountPrice
  final int quantity;

  CartItem({
    required this.cartId,
    required this.bookId,
    required this.bookTitle,
    required this.bookCover,
    required this.price,
    this.discountPrice,
    required this.quantity,
  });

  factory CartItem.fromJson(Map<String, dynamic> json) => CartItem(
    cartId: json['cartId'],
    bookId: json['bookId'],
    bookTitle: json['bookTitle'],
    bookCover: json['bookCover'] ?? '',
    price: (json['price'] as num).toDouble(),
    discountPrice: json['discountPrice'] != null
        ? (json['discountPrice'] as num).toDouble()
        : null,
    quantity: json['quantity'],
  );

  Map<String, dynamic> toJson() => {
    'cartId': cartId,
    'bookId': bookId,
    'bookTitle': bookTitle,
    'bookCover': bookCover,
    'price': price,
    'discountPrice': discountPrice,
    'quantity': quantity,
  };
}
