import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:stockly/core/app_color.dart';


// Returns true if the user confirmed the deletion, otherwise false.
Future<bool> showDeleteProductDialog(
  BuildContext context,
  String productName,
) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      backgroundColor: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text(
        'Delete product?',
        style: GoogleFonts.inter(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimary,
        ),
      ),
      content: Text(
        '"$productName" and its data will be removed permanently.',
        style: GoogleFonts.inter(fontSize: 14, color: AppColors.textSecondary),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: Text(
            'Cancel',
            style: GoogleFonts.inter(
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
        ),
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, true),
          child: Text(
            'Delete',
            style: GoogleFonts.inter(
              fontWeight: FontWeight.w700,
              color: AppColors.error,
            ),
          ),
        ),
      ],
    ),
  );
  // Tapping outside the dialog returns null, which we treat as "cancel".
  return result ?? false;
}