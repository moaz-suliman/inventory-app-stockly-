import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:stockly/core/app_color.dart';
import 'package:stockly/core/widgets/app_bar.dart';
import 'package:stockly/core/widgets/app_button.dart';
import 'package:stockly/data/model/product_model.dart';
import 'package:stockly/feature/products/represintation/provider/product_provider.dart';
import 'package:stockly/feature/products/represintation/view/add_product.dart';
import 'package:stockly/feature/products/represintation/widget/add_product_widget/form_section.dart';
import 'package:stockly/feature/products/represintation/widget/product_details_widget/delet_product_dialog.dart';
import 'package:stockly/feature/products/represintation/widget/product_details_widget/product_header_card.dart';
import 'package:stockly/feature/products/represintation/widget/product_details_widget/stock_info_card.dart';

class ProductDetailsScreen extends StatelessWidget {
  final ProductModel product;

  const ProductDetailsScreen({super.key, required this.product});

  void _onEdit(BuildContext context, ProductModel current) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ProductFormScreen(product: current)),
    );
  }

  Future<void> _onDelete(BuildContext context, ProductModel current) async {
    final confirmed = await showDeleteProductDialog(context, current.name);
    if (!confirmed || !context.mounted) return;

    final provider = context.read<ProductProvider>();
    final success = await provider.deleteProduct(current.id);
    if (!context.mounted) return;

    if (success) {
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.error ?? 'Something went wrong'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Read the latest version from the provider, so the screen updates
    // after an edit. If the product no longer exists (deleted), we fall
    // back to the one passed in.
    final current = context.watch<ProductProvider>().allProducts.firstWhere(
          (p) => p.id == product.id,
          orElse: () => product,
        );
    final description = current.description;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const AppAppBar(title: 'Product Details'),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            children: [
              ProductHeaderCard(product: current),
              const SizedBox(height: 16),
              FormSection(
                title: 'Description',
                child: Text(
                  description == null || description.isEmpty
                      ? 'No description provided.'
                      : description,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    height: 1.5,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              StockInfoCard(product: current),
              const SizedBox(height: 24),
              AppButton(
                text: 'Edit Product Details',
                trailingIcon: Icons.edit_outlined,
                onPressed: () => _onEdit(context, current),
              ),
              const SizedBox(height: 12),
              _buildDeleteButton(context, current),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDeleteButton(BuildContext context, ProductModel current) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: TextButton.icon(
        onPressed: () => _onDelete(context, current),
        style: TextButton.styleFrom(
          backgroundColor: AppColors.error.withValues(alpha: 0.10),
          foregroundColor: AppColors.error,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        icon: const Icon(Icons.delete_outline, size: 20),
        label: Text(
          'Delete Product',
          style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}