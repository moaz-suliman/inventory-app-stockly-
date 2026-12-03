import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:stockly/core/app_color.dart';
import 'package:stockly/core/widgets/app_bar.dart';
import 'package:stockly/core/widgets/app_button.dart';
import 'package:stockly/core/widgets/app_text_field.dart';
import 'package:stockly/data/model/product_model.dart';
import 'package:stockly/feature/movment/represintation/provider/movment_provider.dart';
import 'package:stockly/feature/movment/represintation/widget/add_movment_page_widget/movement_type_selector.dart';
import 'package:stockly/feature/products/represintation/provider/product_provider.dart';
import 'package:stockly/feature/products/represintation/widget/add_product_widget/app_drop_down_field.dart';
import 'package:stockly/feature/products/represintation/widget/add_product_widget/form_section.dart';
import 'package:stockly/feature/products/represintation/widget/add_product_widget/quantity_stepper.dart';

class AddMovementScreen extends StatefulWidget {
  const AddMovementScreen({super.key});

  @override
  State<AddMovementScreen> createState() => _AddMovementScreenState();
}

class _AddMovementScreenState extends State<AddMovementScreen> {
  final _formKey = GlobalKey<FormState>();
  final _quantityController = TextEditingController(text: '1');
  final _notesController = TextEditingController();

  String? _selectedProductName;
  bool _isIn = true;
  bool _isSaving = false;

  // The products come from ProductProvider (already loaded by the Products tab).
  List<ProductModel> get _products =>
      context.read<ProductProvider>().allProducts;

  ProductModel? get _selectedProduct {
    for (final p in _products) {
      if (p.name == _selectedProductName) return p;
    }
    return null;
  }

  int get _quantity => int.tryParse(_quantityController.text) ?? 0;

  // Business rule: Stock In adds, Stock Out subtracts.
  int _resultingStock(ProductModel product) {
    return _isIn ? product.quantity + _quantity : product.quantity - _quantity;
  }

  @override
  void dispose() {
    _quantityController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  String? _validateProduct(String? value) {
    if (value == null) return 'Please select a product';
    return null;
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: AppColors.error),
    );
  }

  Future<void> _onSave() async {
    if (!_formKey.currentState!.validate()) return;

    final product = _selectedProduct!;

    if (_quantity <= 0) {
      _showError('Quantity must be greater than zero');
      return;
    }

    // Quick check for a faster message. The database enforces it again.
    if (!_isIn && _resultingStock(product) < 0) {
      _showError('Not enough stock. Available: ${product.quantity} units');
      return;
    }

    final movments = context.read<MovmentProvider>();
    final products = context.read<ProductProvider>();
    final notes = _notesController.text.trim();

    setState(() => _isSaving = true);

    final success = await movments.addMovment(
      productId: product.id,
      isIn: _isIn,
      quantity: _quantity,
      notes: notes.isEmpty ? null : notes,
    );

    if (!mounted) return;
    setState(() => _isSaving = false);

    if (success) {
      // The product quantity changed, so refresh the products list too.
      products.loadAll();
      Navigator.pop(context);
    } else {
      _showError(movments.error ?? 'Something went wrong');
    }
  }

  @override
  Widget build(BuildContext context) {
    // Watching makes the product list rebuild if it finishes loading late.
    context.watch<ProductProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const AppAppBar(title: 'Add Movement'),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildProductSection(),
                const SizedBox(height: 16),
                _buildTypeSection(),
                const SizedBox(height: 16),
                _buildQuantitySection(),
                const SizedBox(height: 16),
                _buildNotesSection(),
                const SizedBox(height: 24),
                AppButton(
                  text: 'Save Movement',
                  trailingIcon: Icons.check,
                  isLoading: _isSaving,
                  onPressed: _onSave,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProductSection() {
    final product = _selectedProduct;

    return FormSection(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppDropdownField(
            label: 'Product *',
            hint: 'Select product',
            value: _selectedProductName,
            items: _products.map((p) => p.name).toList(),
            validator: _validateProduct,
            onChanged: (value) => setState(() => _selectedProductName = value),
          ),
          if (product != null) ...[
            const SizedBox(height: 10),
            Text(
              'Current stock: ${product.quantity} units',
              style: GoogleFonts.inter(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: AppColors.secondary,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTypeSection() {
    return FormSection(
      title: 'Movement Type',
      child: MovementTypeSelector(
        isIn: _isIn,
        onChanged: (value) => setState(() => _isIn = value),
      ),
    );
  }

  Widget _buildQuantitySection() {
    return FormSection(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          QuantityStepper(label: 'Quantity *', controller: _quantityController),
          const SizedBox(height: 12),
          _buildResultingStock(),
        ],
      ),
    );
  }

  // Rebuilds whenever the quantity text changes.
  Widget _buildResultingStock() {
    return ListenableBuilder(
      listenable: _quantityController,
      builder: (context, _) {
        final product = _selectedProduct;
        if (product == null) return const SizedBox.shrink();

        final result = _resultingStock(product);
        final isInvalid = result < 0;
        final color = isInvalid ? AppColors.error : AppColors.success;

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  isInvalid
                      ? 'Not enough stock'
                      : 'Resulting stock after movement',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '$result units',
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildNotesSection() {
    return FormSection(
      child: AppTextField(
        label: 'Notes (Optional)',
        hint: 'e.g. Supplier delivery, customer sale, damaged stock',
        controller: _notesController,
        maxLines: 3,
        keyboardType: TextInputType.multiline,
      ),
    );
  }
}