import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:stockly/core/app_color.dart';
import 'package:stockly/core/widgets/app_bar.dart';
import 'package:stockly/core/widgets/app_button.dart';
import 'package:stockly/core/widgets/app_text_field.dart';
import 'package:stockly/data/model/product_model.dart';
import 'package:stockly/feature/products/represintation/provider/product_provider.dart';
import 'package:stockly/feature/products/represintation/widget/add_product_widget/app_drop_down_field.dart';
import 'package:stockly/feature/products/represintation/widget/add_product_widget/form_section.dart';
import 'package:stockly/feature/products/represintation/widget/add_product_widget/quantity_stepper.dart';

// One screen for both adding and editing a product.
// If [product] is null -> Add mode, otherwise -> Edit mode.
class ProductFormScreen extends StatefulWidget {
  final ProductModel? product;

  const ProductFormScreen({super.key, this.product});

  @override
  State<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _imageUrlController = TextEditingController();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();
  final _quantityController = TextEditingController(text: '0');
  final _minQuantityController = TextEditingController(text: '0');

  String? _selectedCategory;
  bool _isSaving = false;

  bool get _isEditing => widget.product != null;

  @override
  void initState() {
    super.initState();
    final product = widget.product;
    if (product != null) {
      _nameController.text = product.name;
      _descriptionController.text = product.description ?? '';
      _imageUrlController.text = product.imageUrl ?? '';
      _selectedCategory = product.categoryName;
      _priceController.text = product.price.toStringAsFixed(2);
      _minQuantityController.text = product.minQuantity.toString();
    }
  }

  @override
  void dispose() {
    _imageUrlController.dispose();
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _quantityController.dispose();
    _minQuantityController.dispose();
    super.dispose();
  }

  String? _validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Product name is required';
    }
    return null;
  }

  String? _validateCategory(String? value) {
    if (value == null) return 'Please select a category';
    return null;
  }

  String? _validatePrice(String? value) {
    if (value == null || value.trim().isEmpty) return 'Price is required';
    final price = double.tryParse(value.trim());
    if (price == null || price < 0) return 'Enter a valid price';
    return null;
  }

  String? _validateMinQuantity(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Min stock threshold is required';
    }
    return null;
  }

  Future<void> _onSave() async {
    if (!_formKey.currentState!.validate()) return;

    final provider = context.read<ProductProvider>();

    // The form shows category names, the database needs the id.
    final category =
        provider.categories.firstWhere((c) => c.name == _selectedCategory);

    final description = _descriptionController.text.trim();
    final imageUrl = _imageUrlController.text.trim();

    // id and createdAt are placeholders: toJson() does not send them.
    final product = ProductModel(
      id: widget.product?.id ?? '',
      name: _nameController.text.trim(),
      description: description.isEmpty ? null : description,
      price: double.parse(_priceController.text.trim()),
      quantity: widget.product?.quantity ?? 0,
      minQuantity: int.tryParse(_minQuantityController.text) ?? 0,
      categoryId: category.id,
      imageUrl: imageUrl.isEmpty ? null : imageUrl,
      createdAt: widget.product?.createdAt ?? DateTime.now(),
    );

    setState(() => _isSaving = true);

    final success = _isEditing
        ? await provider.updateProduct(widget.product!.id, product)
        : await provider.addProduct(
            product,
            initialQuantity: int.tryParse(_quantityController.text) ?? 0,
          );

    if (!mounted) return;
    setState(() => _isSaving = false);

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
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppAppBar(title: _isEditing ? 'Edit Product' : 'Add Product'),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                _buildMediaSection(),
                const SizedBox(height: 16),
                _buildDetailsSection(),
                const SizedBox(height: 16),
                _buildStockSection(),
                const SizedBox(height: 24),
                AppButton(
                  text: 'Save Product',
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

  Widget _buildMediaSection() {
    return FormSection(
      title: 'Product Media',
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildImagePreview(),
          const SizedBox(width: 12),
          Expanded(
            child: AppTextField(
              label: 'Image URL',
              hint: 'https://...',
              controller: _imageUrlController,
              prefixIcon: Icons.link,
              trailingLabel: 'Optional',
              keyboardType: TextInputType.url,
              textInputAction: TextInputAction.next,
            ),
          ),
        ],
      ),
    );
  }

  // Rebuilds the preview whenever the URL text changes.
  Widget _buildImagePreview() {
    return Padding(
      padding: const EdgeInsets.only(top: 21),
      child: ValueListenableBuilder<TextEditingValue>(
        valueListenable: _imageUrlController,
        builder: (_, value, _) {
          final url = value.text.trim();
          const placeholder = Icon(
            Icons.image_outlined,
            color: AppColors.textSecondary,
          );
          return Container(
            width: 56,
            height: 56,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(12),
            ),
            child: url.isEmpty
                ? placeholder
                : Image.network(
                    url,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => placeholder,
                  ),
          );
        },
      ),
    );
  }

  Widget _buildDetailsSection() {
    final categoryNames =
        context.watch<ProductProvider>().categories.map((c) => c.name).toList();

    return FormSection(
      child: Column(
        children: [
          AppTextField(
            label: 'Product Name *',
            hint: 'Aura Pro ANC Headphones',
            controller: _nameController,
            textInputAction: TextInputAction.next,
            validator: _validateName,
          ),
          const SizedBox(height: 18),
          AppDropdownField(
            label: 'Category *',
            hint: 'Select category',
            value: _selectedCategory,
            items: categoryNames,
            validator: _validateCategory,
            onChanged: (value) => setState(() => _selectedCategory = value),
          ),
          const SizedBox(height: 18),
          AppTextField(
            label: 'Description',
            hint: 'Describe the product...',
            controller: _descriptionController,
            maxLines: 4,
            keyboardType: TextInputType.multiline,
          ),
        ],
      ),
    );
  }

  Widget _buildStockSection() {
    return FormSection(
      child: Column(
        children: [
          AppTextField(
            label: 'Selling Price (\$) *',
            hint: '0.00',
            controller: _priceController,
            prefixIcon: Icons.attach_money,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            textInputAction: TextInputAction.next,
            validator: _validatePrice,
          ),
          // Quantity changes only through stock movements, so in Edit mode
          // the field is hidden.
          if (!_isEditing) ...[
            const SizedBox(height: 18),
            QuantityStepper(
              label: 'Initial Quantity',
              controller: _quantityController,
            ),
          ],
          const SizedBox(height: 18),
          AppTextField(
            label: 'Min Stock Threshold *',
            hint: '0',
            controller: _minQuantityController,
            prefixIcon: Icons.warning_amber_rounded,
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.done,
            validator: _validateMinQuantity,
          ),
        ],
      ),
    );
  }
}