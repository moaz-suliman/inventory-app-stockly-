import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:stockly/core/app_color.dart';


class QuantityStepper extends StatelessWidget {
  final String label;
  final TextEditingController controller;

  const QuantityStepper({
    super.key,
    required this.label,
    required this.controller,
  });

  int get _current => int.tryParse(controller.text) ?? 0;

  void _increase() => controller.text = (_current + 1).toString();

  // Never goes below zero.
  void _decrease() {
    if (_current > 0) controller.text = (_current - 1).toString();
  }

  String? _validate(String? value) {
    if (value == null || value.trim().isEmpty) return 'Quantity is required';
    return null;
  }

  Widget _stepButton(IconData icon, VoidCallback onTap) {
    return Material(
      color: AppColors.border.withValues(alpha: 0.5),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: SizedBox(
          width: 48,
          height: 48,
          child: Icon(icon, size: 20, color: AppColors.textPrimary),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _stepButton(Icons.remove, _decrease),
            Expanded(
              child: TextFormField(
                controller: controller,
                validator: _validate,
                textAlign: TextAlign.center,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                style: GoogleFonts.inter(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
            _stepButton(Icons.add, _increase),
          ],
        ),
      ],
    );
  }
}