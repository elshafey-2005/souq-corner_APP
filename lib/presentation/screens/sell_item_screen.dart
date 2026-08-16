import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/models/category.dart';
import '../../data/models/product.dart';
import '../../logic/cubits/auth_cubit.dart';
import '../../logic/cubits/products_cubit.dart';

class SellItemScreen extends StatefulWidget {
  final Product? productToEdit;
  const SellItemScreen({super.key, this.productToEdit});

  @override
  State<SellItemScreen> createState() => _SellItemScreenState();
}

class _SellItemScreenState extends State<SellItemScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _priceController;
  late TextEditingController _descriptionController;
  late TextEditingController _imageController;
  Category _selectedCategory = Category.other;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.productToEdit?.title);
    _priceController = TextEditingController(text: widget.productToEdit?.price.toString() ?? '');
    // If editing, the price might be "0.0" if not set, let's clean it up for empty state
    if (widget.productToEdit == null && _priceController.text == '0.0') {
      _priceController.text = '';
    }
    _descriptionController = TextEditingController(text: widget.productToEdit?.description);
    _imageController = TextEditingController(text: widget.productToEdit?.image);
    if (widget.productToEdit != null) {
      _selectedCategory = widget.productToEdit!.category;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _priceController.dispose();
    _descriptionController.dispose();
    _imageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const themeColor = Color(0xFF006D5B);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.productToEdit == null ? 'Sell an Item' : 'Edit Listing'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Title',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => v == null || v.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _priceController,
                decoration: const InputDecoration(
                  labelText: 'Price (\$)',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                validator: (v) => v == null || v.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<Category>(
                value: _selectedCategory,
                decoration: const InputDecoration(
                  labelText: 'Category',
                  border: OutlineInputBorder(),
                ),
                items: Category.values.map((cat) {
                  return DropdownMenuItem(value: cat, child: Text(cat.label));
                }).toList(),
                onChanged: (val) => setState(() => _selectedCategory = val!),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _imageController,
                decoration: const InputDecoration(
                  labelText: 'Image URL',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => v == null || v.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  border: OutlineInputBorder(),
                ),
                maxLines: 4,
                validator: (v) => v == null || v.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: themeColor,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: _submit,
                child: Text(
                  widget.productToEdit == null ? 'List Item' : 'Update Listing',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      final authState = context.read<AuthCubit>().state;
      if (authState is Authenticated) {
        final sellerName = authState.profile?['name'] ?? 'Local Seller';
        
        final product = Product(
          id: widget.productToEdit?.id ?? '',
          title: _titleController.text,
          price: double.tryParse(_priceController.text) ?? 0.0,
          description: _descriptionController.text,
          image: _imageController.text,
          category: _selectedCategory,
          sellerId: authState.user.uid,
          sellerName: sellerName,
          createdAt: widget.productToEdit?.createdAt ?? DateTime.now(),
        );

        if (widget.productToEdit == null) {
          context.read<ProductsCubit>().addProduct(product, authState.user.uid);
        } else {
          context.read<ProductsCubit>().updateProduct(product, authState.user.uid);
        }
        Navigator.pop(context);
      }
    }
  }
}
