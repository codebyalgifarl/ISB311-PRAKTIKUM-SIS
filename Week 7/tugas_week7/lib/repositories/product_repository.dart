import 'package:dio/dio.dart';

import '../models/product.dart';
import '../services/api_service.dart';

class ProductRepository {
  final ApiService _apiService;

  ProductRepository(this._apiService);

  // Mengambil detail produk
  Future<Product> getProductDetail(int id) async {
    try {
      return await _apiService.getProductDetail(id);
    } on DioException catch (e) {
      throw Exception(_handleDioError(e));
    } catch (e) {
      throw Exception('Terjadi kesalahan: $e');
    }
  }

  // Menambahkan produk
  Future<Product> createProduct(Product product) async {
    try {
      return await _apiService.createProduct(product);
    } on DioException catch (e) {
      throw Exception(_handleDioError(e));
    } catch (e) {
      throw Exception('Terjadi kesalahan: $e');
    }
  }

  // Memperbarui produk
  Future<Product> updateProduct(int id, Product product) async {
    try {
      return await _apiService.updateProduct(id, product);
    } on DioException catch (e) {
      throw Exception(_handleDioError(e));
    } catch (e) {
      throw Exception('Terjadi kesalahan: $e');
    }
  }

  // Menghapus produk
  Future<void> deleteProduct(int id) async {
    try {
      await _apiService.deleteProduct(id);
    } on DioException catch (e) {
      throw Exception(_handleDioError(e));
    } catch (e) {
      throw Exception('Terjadi kesalahan: $e');
    }
  }

  // Menerjemahkan error dari Dio menjadi pesan Bahasa Indonesia
  String _handleDioError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return 'Koneksi ke server terlalu lama. Silakan coba lagi.';

      case DioExceptionType.connectionError:
        return 'Tidak dapat terhubung ke internet. Periksa koneksi Anda.';

      case DioExceptionType.cancel:
        return 'Permintaan API dibatalkan.';

      case DioExceptionType.badResponse:
        final statusCode = error.response?.statusCode;

        switch (statusCode) {
          case 400:
            return 'Permintaan tidak valid.';
          case 401:
            return 'Anda tidak memiliki akses.';
          case 404:
            return 'Data produk tidak ditemukan.';
          case 500:
            return 'Terjadi kesalahan pada server.';
          default:
            return 'Terjadi kesalahan server. Kode: $statusCode';
        }

      case DioExceptionType.badCertificate:
        return 'Sertifikat keamanan server tidak valid.';

      case DioExceptionType.unknown:
        return 'Terjadi kesalahan yang tidak diketahui.';
    }
  }
}