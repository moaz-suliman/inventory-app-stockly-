import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:stockly/core/app_color.dart';
import 'package:stockly/feature/movment/data/model/movment_model.dart';
import 'package:stockly/feature/movment/represintation/widget/movment_page_widget/movement_type_badge.dart';

class MovementTile extends StatelessWidget {
  final MovmentModel movement;

  const MovementTile({super.key, required this.movement});

  @override
  Widget build(BuildContext context) {
    final color = movement.isIn ? AppColors.success : AppColors.error;
    final sign = movement.isIn ? '+' : '-';
    final unit = movement.quantity == 1 ? 'unit' : 'units';

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              movement.isIn ? Icons.arrow_downward : Icons.arrow_upward,
              size: 22,
              color: color,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  movement.productName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.inter(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    MovementTypeBadge(isIn: movement.isIn),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        DateFormat('MMM d, h:mm a').format(movement.createdAt),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '$sign${movement.quantity} $unit',
            style: GoogleFonts.inter(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}