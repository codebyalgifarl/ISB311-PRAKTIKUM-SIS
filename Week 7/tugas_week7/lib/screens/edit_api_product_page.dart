import 'package:flutter/material.dart';

import '../models/product.dart';
import '../repositories/product_repository.dart';

class EditApiProductPage extends StatefulWidget {
  final Product product;
  final ProductRepository repository;

  // true = edit melalui PUT API
  // false = edit melalui list lokal
  final bool updateViaApi;

  const EditApiProductPage({
    super.key,
    required this.product,
    required this.repository,
    this.updateViaApi = true,
  });

  @override
  State<EditApiProductPage> createState() => _EditApiProductPageState();
}

class _EditApiProductPageState extends State<EditApiProductPage> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _titleController;
  late final TextEditingController _priceController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _thumbnailController;

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();

    _titleController = TextEditingController(
      text: widget.product.title,
    );

    _priceController = TextEditingController(
      text: widget.product.price.toString(),
    );

    _descriptionController = TextEditingController(
      text: widget.product.description,
    );

    _thumbnailController = TextEditingController(
      text: widget.product.thumbnail,
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _priceController.dispose();
    _descriptionController.dispose();
    _thumbnailController.dispose();
    super.dispose();
  }

  Future<void> _updateProduct() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    final updatedProduct = widget.product.copyWith(
      title: _titleController.text.trim(),
      price: double.parse(_priceController.text.trim()),
      description: _descriptionController.text.trim(),
      thumbnail: _thumbnailController.text.trim(),
    );

    try {
      Product result;

      if (widget.updateViaApi) {
        // Produk bawaan DummyJSON: gunakan PUT
        result = await widget.repository.updateProduct(
          widget.product.id,
          updatedProduct,
        );
      } else {
        // Produk hasil POST: cukup perbarui list lokal
        result = updatedProduct;
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.updateViaApi
                ? 'Produk berhasil diperbarui melalui API!'
                : 'Produk berhasil diperbarui!',
          ),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context, result);
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.toString().replaceFirst('Exception: ', ''),
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    bool isPrice = false,
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: isPrice
          ? const TextInputType.numberWithOptions(decimal: true)
          : TextInputType.text,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return '$label wajib diisi';
        }

        if (isPrice) {
          final price = double.tryParse(value.trim());

          if (price == null || price <= 0) {
            return 'Harga harus berupa angka lebih dari 0';
          }
        }

        return null;
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Produk API'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              _buildTextField(
                controller: _titleController,
                label: 'Nama Produk',
              ),
              const SizedBox(height: 16),

              _buildTextField(
                controller: _priceController,
                label: 'Harga Produk',
                isPrice: true,
              ),
              const SizedBox(height: 16),

              _buildTextField(
                controller: _descriptionController,
                label: 'Deskripsi Produk',
                maxLines: 4,
              ),
              const SizedBox(height: 16),

              _buildTextField(
                controller: _thumbnailController,
                label: 'URL Gambar',
              ),
              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _isLoading ? null : _updateProduct,
                  icon: _isLoading
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                          ),
                        )
                      : const Icon(Icons.edit),
                  label: Text(
                    _isLoading ? 'Memperbarui...' : 'Update Produk',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}