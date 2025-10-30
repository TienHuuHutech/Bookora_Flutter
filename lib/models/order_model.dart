class OrderDto {
  final int orderId;
  final String recipientName;
  final String recipientPhone;
  final String shippingAddress;
  final String paymentMethod;
  final String orderStatus;
  final double finalAmount;
  final List<OrderDetailDto> orderDetails;

  OrderDto({
    required this.orderId,
    required this.recipientName,
    required this.recipientPhone,
    required this.shippingAddress,
    required this.paymentMethod,
    required this.orderStatus,
    required this.finalAmount,
    required this.orderDetails,
  });

  factory OrderDto.fromJson(Map<String, dynamic> json) => OrderDto(
    orderId: json['orderId'],
    recipientName: json['recipientName'],
    recipientPhone: json['recipientPhone'],
    shippingAddress: json['shippingAddress'],
    paymentMethod: json['paymentMethod'],
    orderStatus: json['orderStatus'],
    finalAmount: (json['finalAmount'] as num).toDouble(),
    orderDetails: (json['orderDetails'] as List)
        .map((e) => OrderDetailDto.fromJson(e))
        .toList(),
  );
}

class OrderDetailDto {
  final int bookId;
  final String bookTitle;
  final String bookCover;
  final int quantity;
  final double price;
  final double? discountPrice;

  OrderDetailDto({
    required this.bookId,
    required this.bookTitle,
    required this.bookCover,
    required this.quantity,
    required this.price,
    this.discountPrice,
  });

  factory OrderDetailDto.fromJson(Map<String, dynamic> json) => OrderDetailDto(
    bookId: json['bookId'],
    bookTitle: json['bookTitle'],
    bookCover: json['bookCover'],
    quantity: json['quantity'],
    price: (json['price'] as num).toDouble(),
    discountPrice: json['discountPrice'] != null
        ? (json['discountPrice'] as num).toDouble()
        : null,
  );
}
