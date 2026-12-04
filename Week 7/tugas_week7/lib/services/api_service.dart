import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '../models/product.dart';

part 'api_service.g.dart';

@RestApi()
abstract class ApiService {
  factory ApiService(
    Dio dio, {
    String? baseUrl,
  }) = _ApiService;

  // Mengambil detail produk berdasarkan ID
  @GET('/products/{id}')
  Future<Product> getProductDetail(
    @Path('id') int id,
  );

  // Menambahkan produk baru
  @POST('/products/add')
  Future<Product> createProduct(
    @Body() Product product,
  );

  // Memperbarui produk berdasarkan ID
  @PUT('/products/{id}')
  Future<Product> updateProduct(
    @Path('id') int id,
    @Body() Product product,
  );

  // Menghapus produk berdasarkan ID
  @DELETE('/products/{id}')
  Future<dynamic> deleteProduct(
    @Path('id') int id,
  );
}