import 'package:json_annotation/json_annotation.dart';

part 'post.g.dart';

@JsonSerializable()
class Post {
  final int? userId;
  final int id;
  final String title;
  final String? body;

  Post({
    this.userId,
    required this.id,
    required this.title,
    this.body,
  });

  // Deserialisasi: JSON menjadi objek Post
  factory Post.fromJson(Map<String, dynamic> json) =>
      _$PostFromJson(json);

  // Serialisasi: objek Post menjadi Map
  Map<String, dynamic> toJson() => _$PostToJson(this);

  // Helper untuk memperbarui data Post
  Post copyWith({
    int? userId,
    int? id,
    String? title,
    String? body,
  }) {
    return Post(
      userId: userId ?? this.userId,
      id: id ?? this.id,
      title: title ?? this.title,
      body: body ?? this.body,
    );
  }
}
