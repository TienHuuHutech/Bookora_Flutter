import 'dart:convert';
import 'package:bookora/views/order_detail_page.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../service/auth_service.dart';
import '../models/order_model.dart';
import 'login_page.dart';
import '../utils/para_util.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final AuthService _auth = AuthService();
  String? _email;
  bool _loading = true;

  // Orders
  List<OrderDto> _orders = [];
  bool _loadingOrders = true;

  @override
  void initState() {
    super.initState();
    _loadUser();
    _loadOrders();
  }

  Future<void> _loadUser() async {
    setState(() => _loading = true);
    final user = await _auth.getCurrentUser();
    setState(() {
      _email = user?.email;
      _loading = false;
    });
  }

  Future<void> _logout() async {
    await _auth.logout();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  Future<void> _loadOrders() async {
    setState(() => _loadingOrders = true);

    final token = await _auth.getAccessToken(); 
    if (token == null || token.isEmpty) {
      setState(() => _loadingOrders = false);
      return;
    }

    try {
      final response = await http.get(
        Uri.parse('${ParaUtil.baseUrl}/Order'),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        final List data = json.decode(response.body);
        setState(() {
          _orders = data.map((e) => OrderDto.fromJson(e)).toList();
        });
      } else {
        setState(() => _orders = []);
      }
    } catch (e) {
      print('Lỗi load orders: $e');
      setState(() => _orders = []);
    }

    setState(() => _loadingOrders = false);
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text('Hồ sơ cá nhân'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.black87,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
        child: Column(
          children: [
            // Avatar + Email
            Center(
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 50,
                    backgroundColor: Colors.blue.shade100,
                    child: Text(
                      _email?.isNotEmpty == true
                          ? _email![0].toUpperCase()
                          : 'U',
                      style: const TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    _email ?? 'Người dùng',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Thành viên',
                    style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 40),

            // Thông tin chi tiết
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    _buildInfoRow(
                      Icons.email_outlined,
                      'Email',
                      _email ?? 'Chưa có',
                    ),
                    const Divider(height: 32),
                    _buildInfoRow(
                      Icons.person_outline,
                      'Tên người dùng',
                      'Người dùng',
                    ),
                    const Divider(height: 32),
                    _buildInfoRow(
                      Icons.phone_outlined,
                      'Số điện thoại',
                      'Chưa liên kết',
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 40),

            // Danh sách đơn hàng
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Đơn hàng của bạn',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[800],
                ),
              ),
            ),
            const SizedBox(height: 16),
            _loadingOrders
                ? const Center(child: CircularProgressIndicator())
                : _orders.isEmpty
                ? const Text('Bạn chưa có đơn hàng nào.')
                : ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _orders.length,
                    itemBuilder: (context, index) {
                      final order = _orders[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(vertical: 6),
                        child: ListTile(
                          title: Text(order.recipientName),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Tổng tiền: ${order.finalAmount.toStringAsFixed(0)} đ',
                              ),
                              Text('Trạng thái: ${order.orderStatus}'),
                            ],
                          ),
                          trailing: const Icon(
                            Icons.arrow_forward_ios,
                            size: 16,
                          ),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => OrderDetailScreen(order: order),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),

            const SizedBox(height: 40),

            // Nút đăng xuất
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _logout,
                icon: const Icon(Icons.logout, size: 20),
                label: const Text(
                  'Đăng xuất',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red.shade600,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 3,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, color: Colors.blue.shade600, size: 24),
        const SizedBox(width: 16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              value,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
