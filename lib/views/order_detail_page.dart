import 'package:flutter/material.dart';
import '../models/order_model.dart';

class OrderDetailScreen extends StatelessWidget {
  final OrderDto order;

  const OrderDetailScreen({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    double total = order.orderDetails.fold(
      0.0,
      (sum, item) => sum + (item.discountPrice ?? item.price) * item.quantity,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Chi tiết đơn hàng')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Người nhận: ${order.recipientName}',
              style: const TextStyle(fontSize: 16),
            ),
            Text(
              'SĐT: ${order.recipientPhone}',
              style: const TextStyle(fontSize: 16),
            ),
            Text(
              'Địa chỉ: ${order.shippingAddress}',
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 16),
            Text(
              'Trạng thái: ${order.orderStatus}',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            const Text(
              'Sản phẩm:',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: ListView.builder(
                itemCount: order.orderDetails.length,
                itemBuilder: (context, index) {
                  final item = order.orderDetails[index];
                  return Card(
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    child: ListTile(
                      leading: item.bookCover.isNotEmpty
                          ? Image.network(
                              item.bookCover,
                              width: 50,
                              height: 70,
                              fit: BoxFit.cover,
                            )
                          : const Icon(Icons.book, size: 50),
                      title: Text(item.bookTitle),
                      subtitle: Text(
                        'Số lượng: ${item.quantity}\nGiá: ${(item.discountPrice ?? item.price).toStringAsFixed(0)} đ',
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Tổng tiền: ${total.toStringAsFixed(0)} đ',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}
