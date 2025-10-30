import '../models/cart_item_model.dart';
import '../repository/cart_repository.dart';

class CartService {
  final CartRepository _repository = CartRepository();

  Future<List<CartItem>> fetchCart(String token) async {
    return await _repository.getCart(token);
  }

  Future<CartItem> addBook(String token, int bookId, int quantity) async {
    return await _repository.addToCart(token, bookId, quantity);
  }

  Future<void> updateQuantity(String token, int cartId, int quantity) async {
    await _repository.updateQuantity(token, cartId, quantity);
  }

  Future<void> removeItem(String token, int cartId) async {
    await _repository.removeItem(token, cartId);
  }
}
