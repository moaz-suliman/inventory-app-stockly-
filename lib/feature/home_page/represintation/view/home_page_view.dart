import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:stockly/core/app_color.dart';
import 'package:stockly/feature/auth/presintation/provider/auth_provider.dart';
import 'package:stockly/feature/home_page/represintation/provider/home_page_provider.dart';

import '../widget/metric_card.dart';
import '../widget/recent_product_tile.dart';

class HomeScreen extends StatefulWidget {
  final VoidCallback? onViewAll;

  const HomeScreen({super.key, this.onViewAll});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    // Load once, after the first frame is built.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<HomePageProvider>().load();
    });
  }

  String get _greetingPrefix {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 18) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<HomePageProvider>();

    return SafeArea(
      child: RefreshIndicator(
        onRefresh: provider.load,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildTopBar(),
              const SizedBox(height: 24),
              _buildGreeting(),
              const SizedBox(height: 24),
              if (provider.isLoading && !provider.hasData)
                const Padding(
                  padding: EdgeInsets.only(top: 80),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (provider.error != null && !provider.hasData)
                _buildErrorState(provider)
              else ...[
                _buildMetrics(provider),
                const SizedBox(height: 28),
                _buildRecentProducts(provider),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(
            Icons.inventory_2_outlined,
            size: 20,
            color: AppColors.white,
          ),
        ),
        const SizedBox(width: 10),
        Text(
          'Stockly',
          style: GoogleFonts.inter(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        const Spacer(),
        const Icon(
          Icons.notifications_none,
          size: 24,
          color: AppColors.textPrimary,
        ),
      ],
    );
  }

  Widget _buildGreeting() {
    // First word of the full name saved at sign up.
    final fullName = context.watch<AuthProvider>().user?.fullName ?? '';
    final firstName = fullName.trim().split(' ').first;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          firstName.isEmpty ? _greetingPrefix : '$_greetingPrefix, $firstName',
          style: GoogleFonts.inter(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          "Here's your inventory overview",
          style: GoogleFonts.inter(
            fontSize: 14,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildMetrics(HomePageProvider provider) {
    final hasLowStock = provider.lowStockCount > 0;
    final lowColor = hasLowStock ? AppColors.warning : AppColors.success;

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: MetricCard(
                icon: Icons.inventory_2_outlined,
                color: AppColors.secondary,
                label: 'Total Products',
                value: '${provider.totalProducts}',
                caption: 'Across ${provider.categoriesCount} categories',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: MetricCard(
                icon: Icons.warning_amber_rounded,
                color: lowColor,
                label: 'Low Stock',
                value: '${provider.lowStockCount}',
                caption: hasLowStock ? 'Requires reorder' : 'All stocked',
                captionColor: lowColor,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        MetricCard(
          icon: Icons.attach_money,
          color: AppColors.success,
          label: 'Inventory Value',
          value: '\$${NumberFormat('#,##0.00').format(provider.inventoryValue)}',
        ),
      ],
    );
  }

  Widget _buildRecentProducts(HomePageProvider provider) {
    final recent = provider.recentProducts;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Recent Products',
              style: GoogleFonts.inter(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            GestureDetector(
              onTap: widget.onViewAll,
              child: Text(
                'View All',
                style: GoogleFonts.inter(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.secondary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: recent.isEmpty
              ? Padding(
                  padding: const EdgeInsets.all(24),
                  child: Center(
                    child: Text(
                      'No products yet',
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                )
              : Column(
                  children: [
                    for (int i = 0; i < recent.length; i++) ...[
                      RecentProductTile(product: recent[i]),
                      if (i != recent.length - 1)
                        const Divider(height: 1, color: AppColors.border),
                    ],
                  ],
                ),
        ),
      ],
    );
  }

  Widget _buildErrorState(HomePageProvider provider) {
    return Padding(
      padding: const EdgeInsets.only(top: 60),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              provider.error ?? 'Something went wrong',
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(fontSize: 14, color: AppColors.error),
            ),
            const SizedBox(height: 12),
            TextButton(onPressed: provider.load, child: const Text('Retry')),
          ],
        ),
      ),
    );
  }
}