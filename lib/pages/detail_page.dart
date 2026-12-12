import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../model/product.dart';
import '../model/cart.dart';
import '../theme/colors.dart';
import '../theme/app_theme.dart';
import '../widgets/custom_button.dart';

class DetailPage extends StatelessWidget {
  final Product product;

  const DetailPage({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartModel>(context, listen: false);
    final currencyFormat = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    final descriptionText = product.description.isNotEmpty
        ? product.description
        : "Formulated with gentle, skin-loving botanicals to nourish, protect, and elevate your daily ${product.category.toLowerCase()} ritual. Suitable for everyday use.";

    void handleAddToCart() {
      cart.add(product);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("${product.name} added to cart"),
          duration: const Duration(seconds: 2),
        ),
      );
    }

    Widget buildImageBox() {
      return Container(
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.border),
        ),
        padding: const EdgeInsets.all(24),
        child: AspectRatio(
          aspectRatio: 1.0,
          child: product.imageAsset.isNotEmpty
              ? Image.asset(
                  product.imageAsset,
                  fit: BoxFit.contain,
                  alignment: Alignment.center,
                  errorBuilder: (_, __, ___) => Center(
                    child: Icon(
                      product.icon,
                      size: 80,
                      color: AppColors.primary,
                    ),
                  ),
                )
              : Center(
                  child: Icon(
                    product.icon,
                    size: 80,
                    color: AppColors.primary,
                  ),
                ),
        ),
      );
    }

    Widget buildInfoSection({required bool showInlineButton}) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.secondaryBackground,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  product.category.toUpperCase(),
                  style: AppTheme.bodyStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.secondary,
                  ).copyWith(letterSpacing: 1.0),
                ),
              ),
              if (product.rating > 0)
                Row(
                  children: [
                    const Icon(
                      Icons.star_rounded,
                      color: AppColors.primary,
                      size: 18,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      product.rating.toStringAsFixed(1),
                      style: AppTheme.bodyStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            product.name,
            style: AppTheme.headingStyle(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              color: AppColors.mainText,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            currencyFormat.format(product.price),
            style: AppTheme.bodyStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: AppColors.secondary,
            ),
          ),
          const SizedBox(height: 20),
          const Divider(),
          const SizedBox(height: 16),
          Text(
            "Description",
            style: AppTheme.headingStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            descriptionText,
            style: AppTheme.bodyStyle(
              fontSize: 14,
              color: AppColors.secondaryText,
              height: 1.6,
            ),
          ),
          if (showInlineButton) ...[
            const SizedBox(height: 28),
            LuxuryButton(
              label: "Add to Cart",
              icon: Icons.shopping_bag_outlined,
              onPressed: handleAddToCart,
            ),
          ],
        ],
      );
    }

    return Scaffold(
      backgroundColor: AppColors.primaryBackground,
      appBar: AppBar(
        backgroundColor: AppColors.primaryBackground,
        title: const Text("Product Detail"),
        actions: [
          IconButton(
            icon: const Icon(Icons.shopping_bag_outlined),
            onPressed: () => Navigator.pushNamed(context, '/cart'),
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isDesktop = constraints.maxWidth >= 800;

          if (isDesktop) {
            return Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 28,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1080),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Left Column: Square Product Image
                      Expanded(
                        flex: 5,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 500),
                          child: buildImageBox(),
                        ),
                      ),
                      const SizedBox(width: 40),
                      // Right Column: Product Info & Add to Cart
                      Expanded(
                        flex: 6,
                        child: Container(
                          padding: const EdgeInsets.all(28),
                          decoration: BoxDecoration(
                            color: AppColors.cardBackground,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: buildInfoSection(showInlineButton: true),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }

          // Mobile Layout
          return Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      buildImageBox(),
                      const SizedBox(height: 24),
                      buildInfoSection(showInlineButton: false),
                    ],
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
                decoration: const BoxDecoration(
                  color: AppColors.cardBackground,
                  border: Border(top: BorderSide(color: AppColors.border)),
                ),
                child: LuxuryButton(
                  label: "Add to Cart",
                  icon: Icons.shopping_bag_outlined,
                  onPressed: handleAddToCart,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
