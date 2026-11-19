import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import '../models/post.dart';

part 'api_service.g.dart';

// Interface Retrofit untuk komunikasi dengan REST API
@RestApi(baseUrl: 'https://jsonplaceholder.typicode.com')
abstract class ApiService {

  factory ApiService(Dio dio, {String? baseUrl}) = _ApiService;

  // GET: Mengambil seluruh daftar post
  @GET('/posts')
  Future<List<Post>> getPosts();

  // GET: Mengambil satu post berdasarkan ID
  @GET('/posts/{id}')
  Future<Post> getPost(@Path('id') int id);

  // GET: Mengambil post berdasarkan userId
  @GET('/posts')
  Future<List<Post>> getPostsByUserId(
    @Query('userId') int userId,
  );

  // POST: Menambahkan data post baru
  @POST('/posts')
  Future<Post> createPost(@Body() Post post);

  // PUT: Memperbarui seluruh data post berdasarkan ID
  @PUT('/posts/{id}')
  Future<Post> updatePost(
    @Path('id') int id,
    @Body() Post post,
  );

  // DELETE: Menghapus post berdasarkan ID
  @DELETE('/posts/{id}')
  Future<void> deletePost(@Path('id') int id);
}
