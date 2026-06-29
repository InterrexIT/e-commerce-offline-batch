import 'package:e_commerce/const/all_colors.dart';
import 'package:e_commerce/const/all_styles.dart';
import 'package:e_commerce/controllers/product_controller.dart';
import 'package:e_commerce/controllers/cart_controller.dart';
import 'package:e_commerce/models/product_model.dart';
import 'package:e_commerce/screens/add_to_cart.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ProductScreen extends StatefulWidget {
  const ProductScreen({super.key});

  @override
  State<ProductScreen> createState() => _ProductScreenState();
}

class _ProductScreenState extends State<ProductScreen> {
  final ProductController productController = Get.put(ProductController());
  final Set<int> _favoriteProductIds = {};
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _formatCategoryName(String cat) {
    if (cat.isEmpty) return '';
    if (cat == 'All') return 'All';
    return cat.split(' ').map((word) {
      if (word.isEmpty) return '';
      return word[0].toUpperCase() + word.substring(1);
    }).join(' ');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AllColors.backgroundColor,
      appBar: AppBar(
        backgroundColor: AllColors.backgroundColor,
        elevation: 0,
        centerTitle: false,
        title: Text(
          'Discover',
          style: AllStyles.headingTextStyle.copyWith(
            fontSize: 28,
            color: AllColors.blackColor,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(
              Icons.notifications_none_rounded,
              color: AllColors.blackColor,
              size: 26,
            ),
            onPressed: () {
              Get.snackbar(
                'Notifications',
                'No new notifications.',
                snackPosition: SnackPosition.BOTTOM,
                backgroundColor: AllColors.themeColor,
                colorText: AllColors.whiteColor,
                borderRadius: 12,
                margin: const EdgeInsets.all(16),
              );
            },
          ),
          IconButton(
            icon: Icon(
              Icons.shopping_bag_outlined,
              color: AllColors.blackColor,
              size: 26,
            ),
            onPressed: () {
              Get.to(() => const AddToCartScreen());
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: GetBuilder<ProductController>(
        builder: (controller) {
          return Column(
            children: [
              // Search Bar
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                decoration: BoxDecoration(
                  color: AllColors.lightGreyColor,
                  borderRadius: BorderRadius.circular(16.0),
                ),
                child: TextField(
                  controller: _searchController,
                  onChanged: (val) => controller.setSearchQuery(val),
                  style: AllStyles.descriptionTextStyle.copyWith(color: AllColors.blackColor),
                  decoration: InputDecoration(
                    hintText: 'Search products...',
                    hintStyle: AllStyles.subtitleTextStyle.copyWith(
                      color: AllColors.greyColor,
                      fontSize: 14,
                    ),
                    prefixIcon: Icon(Icons.search_rounded, color: AllColors.greyColor),
                    suffixIcon: controller.searchQuery.isNotEmpty
                        ? IconButton(
                            icon: Icon(Icons.clear_rounded, color: AllColors.greyColor),
                            onPressed: () {
                              _searchController.clear();
                              controller.setSearchQuery('');
                            },
                          )
                        : null,
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                  ),
                ),
              ),
              const SizedBox(height: 8.0),

              // Categories Selector
              if (!controller.isLoading && !controller.isError && controller.products.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16.0),
                  child: _buildCategories(controller),
                ),

              // Main content area
              Expanded(
                child: RefreshIndicator(
                  color: AllColors.themeColor,
                  onRefresh: () => controller.getAllProducts(),
                  child: _buildMainContent(controller),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildCategories(ProductController controller) {
    final categories = controller.categories;
    return SizedBox(
      height: 38,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        itemCount: categories.length,
        itemBuilder: (context, index) {
          final cat = categories[index];
          final isSelected = controller.selectedCategory == cat;
          final formattedCat = _formatCategoryName(cat);

          return Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: GestureDetector(
              onTap: () => controller.setSelectedCategory(cat),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
                decoration: BoxDecoration(
                  color: isSelected ? AllColors.themeColor : AllColors.lightGreyColor,
                  borderRadius: BorderRadius.circular(20.0),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: AllColors.themeColor.withOpacity(0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          )
                        ]
                      : null,
                ),
                child: Center(
                  child: Text(
                    formattedCat,
                    style: AllStyles.titleTextStyle.copyWith(
                      color: isSelected ? AllColors.whiteColor : AllColors.greyColor,
                      fontSize: 13,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildMainContent(ProductController controller) {
    if (controller.isLoading) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: _buildSkeletonGrid(),
      );
    }

    if (controller.isError) {
      return _buildErrorState(controller);
    }

    final displayedProducts = controller.filteredProducts;

    if (displayedProducts.isEmpty) {
      return _buildEmptyState(controller);
    }

    return GridView.builder(
      padding: const EdgeInsets.only(left: 16.0, right: 16.0, bottom: 24.0),
      itemCount: displayedProducts.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 16.0,
        crossAxisSpacing: 16.0,
        childAspectRatio: 0.7,
      ),
      itemBuilder: (context, index) {
        final product = displayedProducts[index];
        final isFavorite = _favoriteProductIds.contains(product.id);

        return GestureDetector(
          onTap: () => _showProductDetails(context, product),
          child: Container(
            decoration: BoxDecoration(
              color: AllColors.whiteColor,
              borderRadius: BorderRadius.circular(16.0),
              border: Border.all(color: AllColors.lightGreyColor, width: 1.0),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 10.0,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Product Image & Favorite Toggle
                Expanded(
                  child: Stack(
                    children: [
                      // Image Container
                      Container(
                        width: double.infinity,
                        margin: const EdgeInsets.all(8.0),
                        decoration: BoxDecoration(
                          color: AllColors.lightGreyColor.withOpacity(0.4),
                          borderRadius: BorderRadius.circular(12.0),
                        ),
                        padding: const EdgeInsets.all(12.0),
                        child: Center(
                          child: Image.network(
                            product.image ?? '',
                            fit: BoxFit.contain,
                            loadingBuilder: (context, child, progress) {
                              if (progress == null) return child;
                              return Center(
                                child: SizedBox(
                                  width: 24,
                                  height: 24,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.0,
                                    valueColor: AlwaysStoppedAnimation<Color>(AllColors.themeColor),
                                  ),
                                ),
                              );
                            },
                            errorBuilder: (context, error, stackTrace) => Icon(
                              Icons.broken_image_outlined,
                              color: AllColors.greyColor,
                              size: 36,
                            ),
                          ),
                        ),
                      ),

                      // Favorite Icon Button
                      Positioned(
                        top: 12,
                        right: 12,
                        child: GestureDetector(
                          onTap: () {
                            setState(() {
                              if (isFavorite) {
                                _favoriteProductIds.remove(product.id);
                              } else {
                                _favoriteProductIds.add(product.id!);
                              }
                            });
                          },
                          child: Container(
                            padding: const EdgeInsets.all(6.0),
                            decoration: BoxDecoration(
                              color: AllColors.whiteColor,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.1),
                                  blurRadius: 4.0,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Icon(
                              isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                              color: isFavorite ? Colors.red : AllColors.greyColor,
                              size: 18.0,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Details
                Padding(
                  padding: const EdgeInsets.fromLTRB(12.0, 4.0, 12.0, 12.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Category tag (Shortened)
                      Text(
                        (product.category ?? '').toUpperCase(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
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
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: AllColors.blackColor,
                        ),
                      ),
                      const SizedBox(height: 8.0),

                      // Rating & Price row
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          // Price
                          Text(
                            '\$${product.price?.toStringAsFixed(2) ?? '0.00'}',
                            style: AllStyles.headingTextStyle.copyWith(
                              fontSize: 14.5,
                              color: AllColors.themeColor,
                            ),
                          ),

                          // Rating Badge
                          Row(
                            children: [
                              const Icon(Icons.star_rounded, color: Colors.amber, size: 14.0),
                              const SizedBox(width: 2.0),
                              Text(
                                product.rating?.rate?.toString() ?? '0.0',
                                style: AllStyles.titleTextStyle.copyWith(
                                  fontSize: 11,
                                  color: AllColors.blackColor,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSkeletonGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: 6,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 16.0,
        crossAxisSpacing: 16.0,
        childAspectRatio: 0.7,
      ),
      itemBuilder: (context, index) {
        return Container(
          decoration: BoxDecoration(
            color: AllColors.whiteColor,
            borderRadius: BorderRadius.circular(16.0),
            border: Border.all(color: AllColors.lightGreyColor, width: 1.0),
          ),
          padding: const EdgeInsets.all(12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Expanded(
                child: PulseSkeleton(
                  width: double.infinity,
                  height: double.infinity,
                  borderRadius: 12.0,
                ),
              ),
              const SizedBox(height: 12.0),
              const PulseSkeleton(width: 80.0, height: 10.0, borderRadius: 4.0),
              const SizedBox(height: 6.0),
              const PulseSkeleton(width: double.infinity, height: 12.0, borderRadius: 4.0),
              const SizedBox(height: 4.0),
              const PulseSkeleton(width: 120.0, height: 12.0, borderRadius: 4.0),
              const SizedBox(height: 12.0),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: const [
                  PulseSkeleton(width: 50.0, height: 14.0, borderRadius: 4.0),
                  PulseSkeleton(width: 30.0, height: 14.0, borderRadius: 4.0),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildEmptyState(ProductController controller) {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: Container(
        height: MediaQuery.of(context).size.height * 0.5,
        alignment: Alignment.center,
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search_off_rounded,
              size: 72,
              color: AllColors.greyColor.withOpacity(0.6),
            ),
            const SizedBox(height: 16.0),
            Text(
              'No Products Found',
              style: AllStyles.titleTextStyle.copyWith(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8.0),
            Text(
              'We couldn\'t find any products matching "${controller.searchQuery}". Try a different keyword.',
              textAlign: TextAlign.center,
              style: AllStyles.subtitleTextStyle.copyWith(fontSize: 13),
            ),
            const SizedBox(height: 20.0),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AllColors.themeColor,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () {
                _searchController.clear();
                controller.setSearchQuery('');
              },
              child: Text(
                'Clear Search',
                style: AllStyles.titleTextStyle.copyWith(color: AllColors.whiteColor, fontSize: 14),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState(ProductController controller) {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: Container(
        height: MediaQuery.of(context).size.height * 0.5,
        alignment: Alignment.center,
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.wifi_off_rounded,
              size: 72,
              color: AllColors.errorColor.withOpacity(0.8),
            ),
            const SizedBox(height: 16.0),
            Text(
              'Oops! Something Went Wrong',
              style: AllStyles.titleTextStyle.copyWith(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8.0),
            Text(
              'Failed to load products. Please check your internet connection and try again.',
              textAlign: TextAlign.center,
              style: AllStyles.subtitleTextStyle.copyWith(fontSize: 13),
            ),
            const SizedBox(height: 24.0),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AllColors.themeColor,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () => controller.getAllProducts(),
              icon: Icon(Icons.refresh_rounded, color: AllColors.whiteColor),
              label: Text(
                'Try Again',
                style: AllStyles.titleTextStyle.copyWith(color: AllColors.whiteColor, fontSize: 14),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showProductDetails(BuildContext context, ProductModel product) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        bool isAddingToCart = false;
        return StatefulBuilder(
          builder: (context, setModalState) {
            final modalIsFavorite = _favoriteProductIds.contains(product.id);
            return Container(
              height: MediaQuery.of(context).size.height * 0.85,
              decoration: BoxDecoration(
                color: AllColors.whiteColor,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(28.0),
                  topRight: Radius.circular(28.0),
                ),
              ),
              child: Stack(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Grab handle
                      Center(
                        child: Container(
                          width: 40,
                          height: 5,
                          margin: const EdgeInsets.symmetric(vertical: 12.0),
                          decoration: BoxDecoration(
                            color: AllColors.greyColor.withOpacity(0.3),
                            borderRadius: BorderRadius.circular(2.5),
                          ),
                        ),
                      ),
                      // Scrollable content
                      Expanded(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.symmetric(horizontal: 24.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Large Image
                              Container(
                                height: 280,
                                decoration: BoxDecoration(
                                  color: AllColors.lightGreyColor,
                                  borderRadius: BorderRadius.circular(20.0),
                                ),
                                padding: const EdgeInsets.all(24.0),
                                width: double.infinity,
                                child: Image.network(
                                  product.image ?? '',
                                  fit: BoxFit.contain,
                                  errorBuilder: (context, error, stackTrace) => Icon(
                                    Icons.broken_image_outlined,
                                    color: AllColors.greyColor,
                                    size: 80,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 20.0),

                              // Category tag
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6.0),
                                decoration: BoxDecoration(
                                  color: AllColors.themeColor.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8.0),
                                ),
                                child: Text(
                                  (product.category ?? '').toUpperCase(),
                                  style: AllStyles.titleTextStyle.copyWith(
                                    color: AllColors.themeColor,
                                    fontSize: 10,
                                    letterSpacing: 1.0,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12.0),

                              // Title
                              Text(
                                product.title ?? 'No Title',
                                style: AllStyles.headingTextStyle.copyWith(fontSize: 20.0),
                              ),
                              const SizedBox(height: 10.0),

                              // Rating and Reviews count
                              Row(
                                children: [
                                  const Icon(Icons.star_rounded, color: Colors.amber, size: 20.0),
                                  const SizedBox(width: 4.0),
                                  Text(
                                    product.rating?.rate?.toString() ?? '0.0',
                                    style: AllStyles.titleTextStyle.copyWith(fontSize: 14.0),
                                  ),
                                  const SizedBox(width: 8.0),
                                  Text(
                                    '(${product.rating?.count ?? 0} reviews)',
                                    style: AllStyles.subtitleTextStyle.copyWith(fontSize: 12.0),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16.0),

                              // Divider
                              Divider(color: AllColors.lightGreyColor, thickness: 1.0),
                              const SizedBox(height: 16.0),

                              // Description Header
                              Text(
                                'Description',
                                style: AllStyles.titleTextStyle.copyWith(fontSize: 16.0),
                              ),
                              const SizedBox(height: 8.0),

                              // Description Text
                              Text(
                                product.description ?? 'No description available.',
                                style: AllStyles.descriptionTextStyle.copyWith(
                                  color: AllColors.darkGreyColor,
                                  height: 1.5,
                                ),
                              ),
                              const SizedBox(height: 120.0), // space for bottom sticky action bar
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),

                  // Floating Close button top-left
                  Positioned(
                    top: 12.0,
                    left: 16.0,
                    child: IconButton(
                      icon: Container(
                        padding: const EdgeInsets.all(8.0),
                        decoration: BoxDecoration(
                          color: AllColors.lightGreyColor,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.close_rounded, color: AllColors.blackColor, size: 20.0),
                      ),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),

                  // Floating Favorite button top-right
                  Positioned(
                    top: 12.0,
                    right: 16.0,
                    child: IconButton(
                      icon: Container(
                        padding: const EdgeInsets.all(8.0),
                        decoration: BoxDecoration(
                          color: AllColors.lightGreyColor,
                          shape: BoxShape.circle,
                        ),
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 200),
                          child: Icon(
                            modalIsFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                            color: modalIsFavorite ? Colors.red : AllColors.blackColor,
                            key: ValueKey<bool>(modalIsFavorite),
                            size: 20.0,
                          ),
                        ),
                      ),
                      onPressed: () {
                        setState(() {
                          if (modalIsFavorite) {
                            _favoriteProductIds.remove(product.id);
                          } else {
                            _favoriteProductIds.add(product.id!);
                          }
                        });
                        setModalState(() {});
                      },
                    ),
                  ),

                  // Bottom Price and Add-To-Cart Action Bar
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
                      decoration: BoxDecoration(
                        color: AllColors.whiteColor,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.06),
                            blurRadius: 15.0,
                            offset: const Offset(0, -5),
                          ),
                        ],
                      ),
                      child: SafeArea(
                        child: Row(
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'Price',
                                  style: AllStyles.subtitleTextStyle.copyWith(fontSize: 12.0),
                                ),
                                const SizedBox(height: 4.0),
                                Text(
                                  '\$${product.price?.toStringAsFixed(2) ?? '0.00'}',
                                  style: AllStyles.headingTextStyle.copyWith(
                                    fontSize: 22.0,
                                    color: AllColors.blackColor,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(width: 24.0),
                            Expanded(
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AllColors.themeColor,
                                  foregroundColor: AllColors.whiteColor,
                                  padding: const EdgeInsets.symmetric(vertical: 16.0),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16.0),
                                  ),
                                  elevation: 0,
                                ),
                                onPressed: isAddingToCart
                                    ? null
                                    : () async {
                                        setModalState(() {
                                          isAddingToCart = true;
                                        });

                                        final CartController cartController = Get.isRegistered<CartController>()
                                            ? Get.find<CartController>()
                                            : Get.put(CartController());

                                        final success = await cartController.addToCart(product);

                                        setModalState(() {
                                          isAddingToCart = false;
                                        });

                                        if (success) {
                                          Navigator.pop(context);
                                          Get.snackbar(
                                            'Added to Cart',
                                            '${product.title} has been added to your cart.',
                                            snackPosition: SnackPosition.BOTTOM,
                                            backgroundColor: Colors.green,
                                            colorText: Colors.white,
                                            margin: const EdgeInsets.all(16),
                                            borderRadius: 12,
                                            duration: const Duration(seconds: 2),
                                          );
                                        } else {
                                          Get.snackbar(
                                            'Error',
                                            'Failed to add item to cart. Please try again.',
                                            snackPosition: SnackPosition.BOTTOM,
                                            backgroundColor: AllColors.errorColor,
                                            colorText: Colors.white,
                                            margin: const EdgeInsets.all(16),
                                            borderRadius: 12,
                                            duration: const Duration(seconds: 2),
                                          );
                                        }
                                      },
                                child: isAddingToCart
                                    ? const SizedBox(
                                        width: 24,
                                        height: 24,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2.0,
                                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                        ),
                                      )
                                    : Text(
                                        'Add to Cart',
                                        style: AllStyles.titleTextStyle.copyWith(
                                          color: AllColors.whiteColor,
                                          fontSize: 16.0,
                                        ),
                                      ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class PulseSkeleton extends StatefulWidget {
  final double width;
  final double height;
  final double borderRadius;

  const PulseSkeleton({
    super.key,
    required this.width,
    required this.height,
    this.borderRadius = 8.0,
  });

  @override
  State<PulseSkeleton> createState() => _PulseSkeletonState();
}

class _PulseSkeletonState extends State<PulseSkeleton> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Color?> _colorAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);

    _colorAnimation = ColorTween(
      begin: Colors.grey[300],
      end: Colors.grey[100],
    ).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _colorAnimation,
      builder: (context, child) {
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            color: _colorAnimation.value,
            borderRadius: BorderRadius.circular(widget.borderRadius),
          ),
        );
      },
    );
  }
}