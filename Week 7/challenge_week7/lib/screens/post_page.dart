import 'package:flutter/material.dart';
import '../models/post.dart';
import '../repositories/post_repository.dart';

class PostPage extends StatefulWidget {
  const PostPage({super.key});

  @override
  State<PostPage> createState() => _PostPageState();
}

class _PostPageState extends State<PostPage> {
  final PostRepository _repository = PostRepository();

  List<Post> _posts = [];
  List<Post> _filteredPosts = [];

  bool _isLoading = true;
  String? _errorMessage;
  int? _selectedUserId;

  final TextEditingController _searchController =
      TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchPosts();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // Mengambil data Post dari API
  Future<void> _fetchPosts() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final result = await _repository.getPosts(
        userId: _selectedUserId,
      );

      if (!mounted) return;

      setState(() {
        _posts = result;
        _applySearch();
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  // Pencarian berdasarkan judul dan isi Post
  void _applySearch() {
    final query = _searchController.text.toLowerCase();

    _filteredPosts = _posts.where((post) {
      return post.title.toLowerCase().contains(query) ||
          (post.body ?? '').toLowerCase().contains(query);
    }).toList();
  }

  // Menampilkan form tambah atau edit Post
  Future<void> _showPostForm({Post? post}) async {
    final isEditing = post != null;

    final titleController = TextEditingController(
      text: post?.title ?? '',
    );

    final bodyController = TextEditingController(
      text: post?.body ?? '',
    );

    final formKey = GlobalKey<FormState>();

    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(
            isEditing ? 'Edit Post' : 'Tambah Post',
          ),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: titleController,
                    decoration: const InputDecoration(
                      labelText: 'Judul Post',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Judul tidak boleh kosong';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: bodyController,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      labelText: 'Isi Post',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Isi Post tidak boleh kosong';
                      }
                      return null;
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  Navigator.pop(dialogContext, true);
                }
              },
              child: Text(isEditing ? 'Simpan' : 'Tambah'),
            ),
          ],
        );
      },
    );

    if (result != true) {
      titleController.dispose();
      bodyController.dispose();
      return;
    }

    try {
      if (isEditing) {
        final updatedPost = await _repository.updatePost(
          id: post.id,
          title: titleController.text.trim(),
          body: bodyController.text.trim(),
          userId: post.userId,
        );

        if (!mounted) return;

        setState(() {
          final index = _posts.indexWhere(
            (item) => item.id == post.id,
          );

          if (index != -1) {
            _posts[index] = updatedPost;
          }

          _applySearch();
        });

        _showMessage('Post berhasil diperbarui');
      } else {
        final newPost = await _repository.createPost(
          title: titleController.text.trim(),
          body: bodyController.text.trim(),
          userId: _selectedUserId ?? 1,
        );

        if (!mounted) return;

        setState(() {
          _posts.insert(0, newPost);
          _applySearch();
        });

        _showMessage('Post berhasil ditambahkan');
      }
    } catch (e) {
      if (!mounted) return;
      _showMessage('Gagal: $e');
    } finally {
      titleController.dispose();
      bodyController.dispose();
    }
  }

  // Menghapus Post
  Future<void> _deletePost(Post post) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Hapus Post?'),
          content: Text(
            'Apakah kamu yakin ingin menghapus "${post.title}"?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );

    if (confirm != true) return;

    try {
      await _repository.deletePost(post.id);

      if (!mounted) return;

      setState(() {
        _posts.removeWhere((item) => item.id == post.id);
        _applySearch();
      });

      _showMessage('Post berhasil dihapus');
    } catch (e) {
      if (!mounted) return;
      _showMessage('Gagal menghapus: $e');
    }
  }

  // Menampilkan detail Post
  void _showPostDetail(Post post) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(post.title),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Post ID: ${post.id}'),
                Text('User ID: ${post.userId ?? "-"}'),
                const Divider(),
                Text(post.body ?? 'Tidak ada isi Post'),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Tutup'),
            ),
          ],
        );
      },
    );
  }

  // Menampilkan pesan
  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Post API'),
        actions: [
          IconButton(
            onPressed: _fetchPosts,
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
          ),
        ],
      ),

      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              onChanged: (_) {
                setState(_applySearch);
              },
              decoration: InputDecoration(
                hintText: 'Cari judul atau isi Post...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  onPressed: () {
                    _searchController.clear();
                    setState(_applySearch);
                  },
                  icon: const Icon(Icons.clear),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),

          // Filter User ID
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: DropdownButtonFormField<int?>(
              initialValue: _selectedUserId,
              decoration: const InputDecoration(
                labelText: 'Filter User ID',
                border: OutlineInputBorder(),
              ),
              items: [
                const DropdownMenuItem<int?>(
                  value: null,
                  child: Text('Semua User'),
                ),
                ...List.generate(10, (index) {
                  return DropdownMenuItem<int?>(
                    value: index + 1,
                    child: Text('User ${index + 1}'),
                  );
                }),
              ],
              onChanged: (value) {
                setState(() {
                  _selectedUserId = value;
                });
                _fetchPosts();
              },
            ),
          ),

          const SizedBox(height: 12),

          // Area daftar Post
          Expanded(
            child: _buildPostList(),
          ),
        ],
      ),

      // Tombol tambah Post
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showPostForm(),
        child: const Icon(Icons.add),
      ),
    );
  }

  // Widget untuk menampilkan daftar Post
  Widget _buildPostList() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              color: Colors.red,
              size: 48,
            ),
            const SizedBox(height: 12),
            Text(
              _errorMessage!,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _fetchPosts,
              child: const Text('Coba Lagi'),
            ),
          ],
        ),
      );
    }

    if (_filteredPosts.isEmpty) {
      return const Center(
        child: Text('Data Post tidak ditemukan'),
      );
    }

    return RefreshIndicator(
      onRefresh: _fetchPosts,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 90),
        itemCount: _filteredPosts.length,
        itemBuilder: (context, index) {
          final post = _filteredPosts[index];

          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              onTap: () => _showPostDetail(post),
              title: Text(
                post.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  'User ID: ${post.userId ?? "-"}\n${post.body ?? ""}',
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              isThreeLine: true,
              trailing: PopupMenuButton<String>(
                onSelected: (value) {
                  if (value == 'edit') {
                    _showPostForm(post: post);
                  } else if (value == 'delete') {
                    _deletePost(post);
                  }
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'edit',
                    child: Text('Edit'),
                  ),
                  const PopupMenuItem(
                    value: 'delete',
                    child: Text('Hapus'),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}