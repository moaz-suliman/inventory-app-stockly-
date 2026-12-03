import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:stockly/core/app_color.dart';
import 'package:stockly/feature/products/represintation/provider/product_provider.dart';
import 'package:stockly/feature/products/represintation/view/add_product.dart';
import 'package:stockly/feature/products/represintation/view/product_detail_page.dart';
import 'package:stockly/feature/products/represintation/widget/products_page_widgets/category_chips.dart';
import 'package:stockly/feature/products/represintation/widget/products_page_widgets/product_tile.dart';

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  @override
  void initState() {
    super.initState();
    // Load the data once, after the first frame is built.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProductProvider>().loadAll();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ProductProvider>();
    final products = provider.filteredProducts;

    // CategoryChips works with names, so we convert ids to names here.
    final categoryNames = ['All', ...provider.categories.map((c) => c.name)];
    final selectedName = provider.selectedCategoryId == null
        ? 'All'
        : provider.categories
            .firstWhere((c) => c.id == provider.selectedCategoryId)
            .name;

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'add_product_fab',
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const ProductFormScreen()),
          );
        },
        backgroundColor: AppColors.textPrimary,
        foregroundColor: AppColors.white,
        elevation: 0,
        icon: const Icon(Icons.add),
        label: Text(
          'Add Product',
          style: GoogleFonts.inter(fontWeight: FontWeight.w700),
        ),
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: _buildHeader(),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: _buildSearchField(provider),
            ),
            const SizedBox(height: 12),
            CategoryChips(
              categories: categoryNames,
              selectedCategory: selectedName,
              onCategorySelected: (name) {
                if (name == 'All') {
                  provider.selectCategory(null);
                } else {
                  final category =
                      provider.categories.firstWhere((c) => c.name == name);
                  provider.selectCategory(category.id);
                }
              },
            ),
            const SizedBox(height: 12),
            Expanded(child: _buildBody(provider, products)),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(ProductProvider provider, List products) {
    // Spinner only on the first load, so the list does not flicker later.
    if (provider.isLoading && provider.allProducts.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.error != null && provider.allProducts.isEmpty) {
      return _buildErrorState(provider);
    }

    if (products.isEmpty) return _buildEmptyState();

    return RefreshIndicator(
      onRefresh: provider.loadAll,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 90),
        itemCount: products.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (_, index) {
          final product = products[index];
          return ProductTile(
            product: product,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ProductDetailsScreen(product: product),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Products',
          style: GoogleFonts.inter(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          'Manage your inventory',
          style: GoogleFonts.inter(
            fontSize: 14,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildSearchField(ProductProvider provider) {
    return TextField(
      onChanged: provider.setSearchQuery,
      style: GoogleFonts.inter(fontSize: 14, color: AppColors.textPrimary),
      decoration: InputDecoration(
        hintText: 'Search products...',
        hintStyle: GoogleFonts.inter(
          fontSize: 14,
          color: AppColors.textSecondary,
        ),
        prefixIcon: const Icon(
          Icons.search,
          size: 20,
          color: AppColors.textSecondary,
        ),
        filled: true,
        fillColor: AppColors.surface,
        contentPadding: const EdgeInsets.symmetric(vertical: 14),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.secondary),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Text(
        'No products found',
        style: GoogleFonts.inter(fontSize: 14, color: AppColors.textSecondary),
      ),
    );
  }

  Widget _buildErrorState(ProductProvider provider) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            provider.error ?? 'Something went wrong',
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(fontSize: 14, color: AppColors.error),
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: provider.loadAll,
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}