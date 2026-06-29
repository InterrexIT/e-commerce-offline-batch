import 'dart:convert';
import 'package:e_commerce/models/product_model.dart';
import 'package:e_commerce/providers/cart_provider.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

class CartController extends GetxController {
  final CartProvider cartProvider = CartProvider();
  
  List<ProductModel> cartItems = [];
  bool isLoading = false;

  Future<bool> addToCart(ProductModel product) async {
    try {
      isLoading = true;
      update();

      // Formulate payload exactly as specified by the user
      final Map<String, dynamic> body = {
        "id": 1, // Default mock cart ID
        "userId": 1, // Default mock user ID
        "products": [
          {
            "id": product.id ?? 0,
            "title": product.title ?? "string",
            "price": product.price?.toDouble() ?? 0.1,
            "description": product.description ?? "string",
            "category": product.category ?? "string",
            "image": product.image ?? "http://example.com"
          }
        ]
      };

      final http.Response response = await cartProvider.addToCart(body);

      if (response.statusCode == 201) {
        cartItems.add(product);
        update();
        return true;
      } else {
        print("Add to cart API status code: ${response.statusCode}");
        return false;
      }
    } catch (e) {
      print("Add to cart API exception: $e");
      return false;
    } finally {
      isLoading = false;
      update();
    }
  }

  void removeFromCart(int index) {
    if (index >= 0 && index < cartItems.length) {
      cartItems.removeAt(index);
      update();
    }
  }

  double get totalPrice {
    double total = 0.0;
    for (var item in cartItems) {
      total += (item.price ?? 0.0).toDouble();
    }
    return total;
  }
}
