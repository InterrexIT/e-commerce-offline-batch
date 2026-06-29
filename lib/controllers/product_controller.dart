import 'dart:convert';

import 'package:e_commerce/models/product_model.dart';
import 'package:e_commerce/providers/product_provider.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

class ProductController extends GetxController {
  final ProductProvider productProvider = ProductProvider();
  bool isLoading = false;
  bool isError = false;
  List<ProductModel> products = [];
  
  String searchQuery = '';
  String selectedCategory = 'All';

  @override
  void onInit() {
    getAllProducts();
    super.onInit();
  }

  Future<void> getAllProducts() async {
    try {
      isLoading = true;
      isError = false;
      update();
      
      final http.Response response = await productProvider.getAllProducts();
      
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        products.clear(); // Clear existing products to prevent duplicates
        for (var item in data) {
          products.add(ProductModel.fromJson(item));
        }
      } else {
        isError = true;
      }
    } catch (e) {
      isError = true;
      print("Error fetching products: $e");
    } finally {
      isLoading = false;
      update();
    }
  }

  // Getters for filtering and categories
  List<String> get categories {
    final Set<String> uniqueCategories = {};
    for (var p in products) {
      if (p.category != null && p.category!.isNotEmpty) {
        // Normalize categories (e.g. capitalize)
        uniqueCategories.add(p.category!);
      }
    }
    final List<String> list = uniqueCategories.toList();
    list.sort();
    list.insert(0, 'All');
    return list;
  }

  List<ProductModel> get filteredProducts {
    return products.where((product) {
      final title = product.title ?? '';
      final category = product.category ?? '';
      
      final matchesSearch = title.toLowerCase().contains(searchQuery.toLowerCase());
      final matchesCategory = selectedCategory == 'All' || 
          category.toLowerCase() == selectedCategory.toLowerCase();
      
      return matchesSearch && matchesCategory;
    }).toList();
  }

  void setSearchQuery(String query) {
    searchQuery = query;
    update();
  }

  void setSelectedCategory(String category) {
    selectedCategory = category;
    update();
  }
}