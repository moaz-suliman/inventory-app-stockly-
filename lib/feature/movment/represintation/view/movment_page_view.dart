import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:stockly/core/app_color.dart';
import 'package:stockly/feature/movment/represintation/provider/movment_provider.dart';
import 'package:stockly/feature/movment/represintation/view/add_movment_page_view.dart';
import 'package:stockly/feature/movment/represintation/widget/movment_page_widget/movement_tile.dart';

class MovementsScreen extends StatefulWidget {
  const MovementsScreen({super.key});

  @override
  State<MovementsScreen> createState() => _MovementsScreenState();
}

class _MovementsScreenState extends State<MovementsScreen> {
  static const List<String> _filters = ['All', 'Stock In', 'Stock Out'];

  @override
  void initState() {
    super.initState();
    // Load once, after the first frame is built.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<MovmentProvider>().load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MovmentProvider>();

    // Transparent Scaffold, only used to host the floating action button.
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'add_movement_fab',
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddMovementScreen()),
          );
        },
        backgroundColor: AppColors.textPrimary,
        foregroundColor: AppColors.white,
        elevation: 0,
        icon: const Icon(Icons.add),
        label: Text(
          'Add Movement',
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
            _buildFilterChips(provider),
            const SizedBox(height: 12),
            Expanded(child: _buildBody(provider)),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(MovmentProvider provider) {
    // Spinner only on the first load, so the list does not flicker later.
    if (provider.isLoading && !provider.hasData) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.error != null && !provider.hasData) {
      return _buildErrorState(provider);
    }

    final movements = provider.filteredMovments;
    if (movements.isEmpty) return _buildEmptyState();

    return RefreshIndicator(
      onRefresh: provider.load,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 90),
        itemCount: movements.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (_, index) => MovementTile(movement: movements[index]),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Stock Movements',
          style: GoogleFonts.inter(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          'Track inventory changes',
          style: GoogleFonts.inter(
            fontSize: 14,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildFilterChips(MovmentProvider provider) {
    return SizedBox(
      height: 38,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: _filters.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (_, index) {
          final filter = _filters[index];
          final isSelected = filter == provider.selectedFilter;

          return ChoiceChip(
            label: Text(filter),
            selected: isSelected,
            onSelected: (_) => provider.selectFilter(filter),
            showCheckmark: false,
            backgroundColor: AppColors.surface,
            selectedColor: AppColors.primary,
            side: BorderSide(
              color: isSelected ? AppColors.primary : AppColors.border,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            labelStyle: GoogleFonts.inter(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: isSelected ? AppColors.white : AppColors.textSecondary,
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Text(
        'No movements found',
        style: GoogleFonts.inter(fontSize: 14, color: AppColors.textSecondary),
      ),
    );
  }

  Widget _buildErrorState(MovmentProvider provider) {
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
          TextButton(onPressed: provider.load, child: const Text('Retry')),
        ],
      ),
    );
  }
}