import 'dart:convert';
import 'package:http/http.dart' as http;

class CartProvider {
  Future<http.Response> addToCart(Map<String, dynamic> body) async {
    const String apiUrl = 'https://fakestoreapi.com/carts';
    return await http.post(
      Uri.parse(apiUrl),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(body),
    );
  }
}
