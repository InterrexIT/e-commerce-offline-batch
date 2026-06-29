import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:e_commerce/main.dart';
import 'package:e_commerce/controllers/product_controller.dart';
import 'package:e_commerce/models/product_model.dart';

class TestProductController extends ProductController {
  @override
  Future<void> getAllProducts() async {
    isLoading = false;
    isError = false;
    products = [
      ProductModel(
        id: 1,
        title: 'Mock Product A',
        price: 29.99,
        category: 'electronics',
        image: '',
        rating: Rating(rate: 4.2, count: 5),
      ),
    ];
    update();
  }
}

void main() {
  setUp(() {
    // Clear GetX dependency injection state before each test
    Get.reset();
  });

  testWidgets('ProductScreen builds and displays products', (WidgetTester tester) async {
    // Inject the mock controller to prevent real API calls
    Get.put<ProductController>(TestProductController());

    // Build our app and trigger a frame.
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    // Verify that the Discover header is present
    expect(find.text('Discover'), findsOneWidget);

    // Verify that the Mock Product is displayed
    expect(find.text('Mock Product A'), findsOneWidget);
    expect(find.text('\$29.99'), findsOneWidget);
  });
}
