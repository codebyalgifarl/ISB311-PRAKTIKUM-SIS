import 'package:flutter/material.dart';

import '../models/product.dart';
import '../repositories/product_repository.dart';

Future<bool> deleteApiProduct({
  required BuildContext context,
  required Product product,
  required ProductRepository repository,
}) async {
  // Menampilkan dialog konfirmasi
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        title: const Text('Hapus Produk'),
        content: Text(
          'Apakah kamu yakin ingin menghapus ${product.title}?',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext, false);
            },
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.pop(dialogContext, true);
            },
            child: const Text('Hapus'),
          ),
        ],
      );
    },
  );

  // Jika pengguna membatalkan
  if (confirmed != true) return false;

  try {
    // Mengirim permintaan DELETE ke API
    await repository.deleteProduct(product.id);

    if (!context.mounted) return true;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Produk berhasil dihapus!'),
        backgroundColor: Colors.green,
      ),
    );

    return true;
  } catch (e) {
    if (!context.mounted) return false;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          e.toString().replaceFirst('Exception: ', ''),
        ),
        backgroundColor: Colors.red,
      ),
    );

    return false;
  }
}