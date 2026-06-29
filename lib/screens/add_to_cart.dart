import 'package:e_commerce/const/all_colors.dart';
import 'package:e_commerce/const/all_styles.dart';
import 'package:e_commerce/controllers/cart_controller.dart';
import 'package:e_commerce/models/product_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AddToCartScreen extends StatelessWidget {
  const AddToCartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Make sure CartController is initialized
    final CartController cartController = Get.isRegistered<CartController>()
        ? Get.find<CartController>()
        : Get.put(CartController());

    return Scaffold(
      backgroundColor: AllColors.backgroundColor,
      appBar: AppBar(
        backgroundColor: AllColors.backgroundColor,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: AllColors.blackColor, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'My Cart',
          style: AllStyles.titleTextStyle.copyWith(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: AllColors.blackColor,
          ),
        ),
      ),
      body: GetBuilder<CartController>(
        builder: (controller) {
          if (controller.cartItems.isEmpty) {
            return _buildEmptyCart(context);
          }

          return Column(
            children: [
              // Cart List
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                  itemCount: controller.cartItems.length,
                  itemBuilder: (context, index) {
                    final ProductModel product = controller.cartItems[index];
                    return _buildCartItem(context, controller, product, index);
                  },
                ),
              ),

              // Summary Section
              _buildSummarySection(context, controller),
            ],
          );
        },
      ),
    );
  }

  Widget _buildEmptyCart(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24.0),
            decoration: BoxDecoration(
              color: AllColors.lightGreyColor,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.shopping_bag_outlined,
              size: 80,
              color: AllColors.greyColor,
            ),
          ),
          const SizedBox(height: 24.0),
          Text(
            'Your Cart is Empty',
            style: AllStyles.headingTextStyle.copyWith(fontSize: 22.0),
          ),
          const SizedBox(height: 12.0),
          Text(
            'Looks like you haven\'t added any items to your cart yet. Go back and select some items.',
            textAlign: TextAlign.center,
            style: AllStyles.subtitleTextStyle.copyWith(fontSize: 14.0),
          ),
          const SizedBox(height: 32.0),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AllColors.themeColor,
              foregroundColor: AllColors.whiteColor,
              padding: const EdgeInsets.symmetric(horizontal: 32.0, vertical: 16.0),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16.0),
              ),
              elevation: 0,
            ),
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Start Shopping',
              style: AllStyles.titleTextStyle.copyWith(
                color: AllColors.whiteColor,
                fontSize: 15.0,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCartItem(BuildContext context, CartController controller, ProductModel product, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12.0),
      decoration: BoxDecoration(
        color: AllColors.whiteColor,
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(color: AllColors.lightGreyColor, width: 1.0),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 8.0,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(12.0),
      child: Row(
        children: [
          // Image Container
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: AllColors.lightGreyColor.withOpacity(0.4),
              borderRadius: BorderRadius.circular(12.0),
            ),
            padding: const EdgeInsets.all(8.0),
            child: Image.network(
              product.image ?? '',
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) => Icon(
                Icons.broken_image_outlined,
                color: AllColors.greyColor,
                size: 28,
              ),
            ),
          ),
          const SizedBox(width: 16.0),

          // Details Block
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Category
                Text(
                  (product.category ?? '').toUpperCase(),
                  style: AllStyles.subtitleTextStyle.copyWith(
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                    color: AllColors.greyColor,
                  ),
                ),
                const SizedBox(height: 4.0),

                // Title
                Text(
                  product.title ?? 'No Title',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AllStyles.titleTextStyle.copyWith(
                    fontSize: 13.0,
                    fontWeight: FontWeight.w600,
                    color: AllColors.blackColor,
                  ),
                ),
                const SizedBox(height: 8.0),

                // Price
                Text(
                  '\$${product.price?.toStringAsFixed(2) ?? '0.00'}',
                  style: AllStyles.headingTextStyle.copyWith(
                    fontSize: 15.0,
                    color: AllColors.themeColor,
                  ),
                ),
              ],
            ),
          ),

          // Delete Button
          IconButton(
            icon: Icon(Icons.delete_outline_rounded, color: AllColors.errorColor, size: 24),
            onPressed: () {
              controller.removeFromCart(index);
              Get.snackbar(
                'Item Removed',
                'Removed ${product.title} from cart.',
                snackPosition: SnackPosition.BOTTOM,
                backgroundColor: AllColors.darkGreyColor,
                colorText: AllColors.whiteColor,
                margin: const EdgeInsets.all(16),
                borderRadius: 12,
                duration: const Duration(seconds: 1),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSummarySection(BuildContext context, CartController controller) {
    final double subtotal = controller.totalPrice;
    final double shipping = subtotal > 50.0 ? 0.0 : 4.99; // Free shipping above $50
    final double total = subtotal + shipping;

    return Container(
      padding: const EdgeInsets.all(24.0),
      decoration: BoxDecoration(
        color: AllColors.whiteColor,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(24.0),
          topRight: Radius.circular(24.0),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 15.0,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Subtotal
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Subtotal', style: AllStyles.subtitleTextStyle.copyWith(fontSize: 14.0)),
                Text('\$${subtotal.toStringAsFixed(2)}', style: AllStyles.titleTextStyle.copyWith(fontSize: 14.0)),
              ],
            ),
            const SizedBox(height: 8.0),

            // Shipping
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Shipping', style: AllStyles.subtitleTextStyle.copyWith(fontSize: 14.0)),
                Text(
                  shipping == 0.0 ? 'Free' : '\$${shipping.toStringAsFixed(2)}',
                  style: AllStyles.titleTextStyle.copyWith(
                    fontSize: 14.0,
                    color: shipping == 0.0 ? Colors.green : AllColors.blackColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12.0),

            // Divider
            Divider(color: AllColors.lightGreyColor, thickness: 1.0),
            const SizedBox(height: 12.0),

            // Total
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total Amount',
                  style: AllStyles.titleTextStyle.copyWith(fontSize: 16.0, fontWeight: FontWeight.bold),
                ),
                Text(
                  '\$${total.toStringAsFixed(2)}',
                  style: AllStyles.headingTextStyle.copyWith(fontSize: 20.0, color: AllColors.themeColor),
                ),
              ],
            ),
            const SizedBox(height: 20.0),

            // Checkout Button
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AllColors.themeColor,
                foregroundColor: AllColors.whiteColor,
                minimumSize: const Size(double.infinity, 54),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16.0),
                ),
                elevation: 0,
              ),
              onPressed: () {
                Get.snackbar(
                  'Order Placed',
                  'Thank you! Your mock checkout was successful.',
                  snackPosition: SnackPosition.TOP,
                  backgroundColor: Colors.green,
                  colorText: Colors.white,
                  margin: const EdgeInsets.all(16),
                  borderRadius: 12,
                );
                // Clear cart items
                controller.cartItems.clear();
                controller.update();
              },
              child: Text(
                'Proceed to Checkout',
                style: AllStyles.titleTextStyle.copyWith(
                  color: AllColors.whiteColor,
                  fontSize: 16.0,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}