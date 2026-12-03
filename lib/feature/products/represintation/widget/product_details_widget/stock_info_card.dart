import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:stockly/core/app_color.dart';
import 'package:stockly/data/model/product_model.dart';
import 'package:stockly/feature/products/represintation/widget/add_product_widget/form_section.dart';

class StockInfoCard extends StatelessWidget {
  final ProductModel product;

  const StockInfoCard({super.key, required this.product});

  // Progress bar: full when quantity reaches twice the minimum.
  double get _progress {
    if (product.minQuantity == 0) return product.quantity > 0 ? 1 : 0;
    return (product.quantity / (product.minQuantity * 2)).clamp(0.0, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    return FormSection(
      title: 'Stock & Inventory',
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: _StockTile(
              color: AppColors.secondary,
              label: 'Available Quantity',
              value: '${product.quantity}',
              unit: 'units',
              progress: _progress,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _StockTile(
              color: AppColors.warning,
              label: 'Min. Stock Alert',
              value: '${product.minQuantity}',
              unit: 'units threshold',
            ),
          ),
        ],
      ),
    );
  }
}

class _StockTile extends StatelessWidget {
  final Color color;
  final String label;
  final String value;
  final String unit;
  final double? progress;

  const _StockTile({
    required this.color,
    required this.label,
    required this.value,
    required this.unit,
    this.progress,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                value,
                style: GoogleFonts.inter(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  unit,
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          if (progress != null) ...[
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 6,
                color: color,
                backgroundColor: color.withValues(alpha: 0.2),
              ),
            ),
          ],
        ],
      ),
    );
  }
}