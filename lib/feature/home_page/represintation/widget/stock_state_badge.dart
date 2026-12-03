
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:stockly/core/app_color.dart';

class StockStateBadge extends StatelessWidget {
  final int quantity;
  final int minQuantity;

  const StockStateBadge({
    super.key,
    required this.quantity,
    required this.minQuantity,
  });

  // Business rule: out of stock = 0, low stock = quantity <= minQuantity.
  Color get _statusColor {
    if (quantity == 0) return AppColors.error;
    if (quantity <= minQuantity) return AppColors.warning;
    return AppColors.success;
  }

  String get _statusText {
    if (quantity == 0) return 'Out of Stock';
    if (quantity <= minQuantity) return 'Low Stock';
    return 'In Stock';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: _statusColor.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        _statusText,
        style: GoogleFonts.inter(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: _statusColor,
        ),
      ),
    );
  }
}
