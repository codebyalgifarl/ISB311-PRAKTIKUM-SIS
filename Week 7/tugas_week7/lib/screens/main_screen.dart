/*
NRP     : 162024009
NAMA    : Fathur Ali Algifari
Program : Membuat aplikasi kopi kenangan
*/

import 'package:flutter/material.dart';

import '../models/cart_item.dart';
import '../models/drink.dart';
import '../models/product.dart';
import '../services/dio_client.dart';
import '../services/api_service.dart';
import '../repositories/product_repository.dart';

import 'cart_page.dart';
import 'home_page.dart';
import 'add_api_product_page.dart';
import 'edit_api_product_page.dart';
import 'delete_api_product.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;

  final List<CartItem> _cartItems = [];

  // Repository API
  late final ProductRepository _productRepository;

  // Produk dari API DummyJSON
  List<Product> _apiProducts = [];

  final Set<int> _locallyCreatedProductIds = {};
  final Set<int> _locallyEditedProductIds = {};

  // Produk bawaan aplikasi
  final List<Drink> _drinkList = [
    const Drink(
      id: 'd1',
      name: 'Kopi Kenangan Mantan',
      price: 22000,
      imageUrl: 'assets/kopi_kenangan_mantan.png',
    ),
    const Drink(
      id: 'd2',
      name: 'Cappuccino',
      price: 24000,
      imageUrl: 'assets/cappucino.png',
    ),
    const Drink(
      id: 'd3',
      name: 'Spanish Latte',
      price: 21000,
      imageUrl: 'assets/spanish_latte.png',
    ),
    const Drink(
      id: 'd4',
      name: 'Oatside Matcha Latte',
      price: 27000,
      imageUrl: 'assets/oatside_matcha_latte.png',
    ),
    const Drink(
      id: 'd5',
      name: 'Milk Oreo Crumble',
      price: 29000,
      imageUrl: 'assets/milk_oreo_crumble.png',
    ),
  ];

  @override
  void initState() {
    super.initState();

    final dio = DioClient.createDio();
    final apiService = ApiService(dio);

    _productRepository = ProductRepository(apiService);

    _loadApiProducts();
  }

  // Mengambil beberapa produk dari DummyJSON
  Future<void> _loadApiProducts() async {
    try {
      // Mengambil 4 produk dari DummyJSON berdasarkan ID
      final products = await Future.wait([
        _productRepository.getProductDetail(29),
        _productRepository.getProductDetail(34),
        _productRepository.getProductDetail(39),
        _productRepository.getProductDetail(42),
      ]);

      // Pastikan widget masih aktif sebelum memperbarui state
      if (!mounted) return;

      setState(() {
        _apiProducts = products;
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Gagal mengambil produk dari API: '
            '${e.toString().replaceFirst('Exception: ', '')}',
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // Mengubah Product API menjadi Drink agar dapat ditampilkan
  // menggunakan komponen katalog yang sudah ada.
  Drink _productToDrink(Product product) {
    return Drink(
      id: 'api_${product.id}',
      name: product.title,
      price: product.price.round(),
      imageUrl: product.thumbnail,
      apiProductId: product.id,
      description: product.description,
    );
  }

  // Daftar gabungan produk lokal dan API
  List<Drink> get _allProducts {
    return [..._drinkList, ..._apiProducts.map(_productToDrink)];
  }

  int get _cartCount {
    return _cartItems.fold(0, (total, item) => total + item.quantity);
  }

  // ================= TAMBAH PRODUK =================

  Future<void> _navigateToAddPage() async {
    final result = await Navigator.push<Product>(
      context,
      MaterialPageRoute(
        builder: (_) => AddApiProductPage(repository: _productRepository),
      ),
    );

    if (!mounted || result == null) return;

    setState(() {
      _apiProducts.add(result);
      _locallyCreatedProductIds.add(result.id);
    });
  }

  // ================= EDIT PRODUK =================

  Future<void> _navigateToEditPage(Drink drinkToEdit) async {
    if (!drinkToEdit.isApiProduct) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Produk bawaan tidak menggunakan API.')),
      );
      return;
    }

    final index = _apiProducts.indexWhere(
      (product) => product.id == drinkToEdit.apiProductId,
    );

    if (index == -1) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Data produk tidak ditemukan.')),
      );
      return;
    }

    final currentProduct = _apiProducts[index];

    // Cek apakah produk berasal dari POST
    final isLocallyCreated = _locallyCreatedProductIds.contains(
      currentProduct.id,
    );

    final result = await Navigator.push<Product>(
      context,
      MaterialPageRoute(
        builder: (_) => EditApiProductPage(
          product: currentProduct,
          repository: _productRepository,
          updateViaApi: !isLocallyCreated,
        ),
      ),
    );

    if (!mounted || result == null) return;

    setState(() {
      // Memperbarui data lokal menggunakan copyWith
      _apiProducts[index] = _apiProducts[index].copyWith(
        title: result.title,
        price: result.price,
        description: result.description,
        thumbnail: result.thumbnail,
      );
      // Menandai produk sebagai diedit
      _locallyEditedProductIds.add(result.id);
    });

    // Sinkronisasi data produk ke keranjang
    _syncCartProduct(_productToDrink(_apiProducts[index]));
  }

  // ================= HAPUS PRODUK =================

  Future<void> _deleteProduct(String id) async {
    final drinkIndex = _allProducts.indexWhere((drink) => drink.id == id);

    if (drinkIndex == -1) return;

    final drink = _allProducts[drinkIndex];

    if (drink.isApiProduct) {
      final index = _apiProducts.indexWhere(
        (item) => item.id == drink.apiProductId,
      );

      if (index == -1) return;

      final product = _apiProducts[index];

      // Produk hasil POST: hapus dari list lokal
      if (_locallyCreatedProductIds.contains(product.id)) {
        final confirmed = await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: const Text('Hapus Produk'),
            content: Text(
              'Apakah kamu yakin ingin menghapus ${product.title}?',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: const Text('Batal'),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                ),
                onPressed: () => Navigator.pop(dialogContext, true),
                child: const Text('Hapus'),
              ),
            ],
          ),
        );

        if (!mounted || confirmed != true) return;

        setState(() {
          _apiProducts.removeWhere((item) => item.id == product.id);

          _locallyCreatedProductIds.remove(product.id);

          _cartItems.removeWhere((item) => item.drink.id == id);
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Produk berhasil dihapus!'),
            backgroundColor: Colors.green,
          ),
        );

        return;
      }

      // Produk bawaan DummyJSON: hapus melalui DELETE API
      final success = await deleteApiProduct(
        context: context,
        product: product,
        repository: _productRepository,
      );

      if (!mounted || !success) return;

      setState(() {
        _apiProducts.removeWhere((item) => item.id == product.id);

        _cartItems.removeWhere((item) => item.drink.id == id);
      });

      return;
    }

    // Produk lokal bawaan aplikasi
    setState(() {
      _drinkList.removeWhere((item) => item.id == id);

      _cartItems.removeWhere((item) => item.drink.id == id);
    });
  }

  // ================= KERANJANG =================

  void _addToCart(Drink drink, int quantity) {
    setState(() {
      final existingIndex = _cartItems.indexWhere(
        (item) => item.drink.id == drink.id,
      );

      if (existingIndex != -1) {
        _cartItems[existingIndex].quantity += quantity;
      } else {
        _cartItems.add(CartItem(drink: drink, quantity: quantity));
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$quantity× ${drink.name} masuk keranjang'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _changeQuantity(String drinkId, int delta) {
    setState(() {
      final index = _cartItems.indexWhere((item) => item.drink.id == drinkId);

      if (index == -1) return;

      final newQuantity = _cartItems[index].quantity + delta;

      if (newQuantity <= 0) {
        _cartItems.removeAt(index);
      } else {
        _cartItems[index].quantity = newQuantity;
      }
    });
  }

  void _removeFromCart(String drinkId) {
    setState(() {
      _cartItems.removeWhere((item) => item.drink.id == drinkId);
    });
  }

  void _clearCart() {
    setState(() {
      _cartItems.clear();
    });
  }

  // Memperbarui informasi produk API di keranjang
  void _syncCartProduct(Drink updatedDrink) {
    for (final item in _cartItems) {
      if (item.drink.id == updatedDrink.id) {
        item.drink = updatedDrink;
      }
    }
  }

  // ================= TAMPILAN =================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          HomePage(
            drinkList: _allProducts,
            onAddToCart: _addToCart,
            onAdd: _navigateToAddPage,
            onEdit: _navigateToEditPage,
            onDelete: _deleteProduct,
            repository: _productRepository,
          ),

          CartPage(
            cartItems: _cartItems,
            onChangeQuantity: _changeQuantity,
            onRemove: _removeFromCart,
            onClear: _clearCart,
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.local_cafe_outlined),
            selectedIcon: Icon(Icons.local_cafe),
            label: 'Menu',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: _cartCount > 0,
              label: Text('$_cartCount'),
              child: const Icon(Icons.shopping_bag_outlined),
            ),
            selectedIcon: Badge(
              isLabelVisible: _cartCount > 0,
              label: Text('$_cartCount'),
              child: const Icon(Icons.shopping_bag),
            ),
            label: 'Keranjang',
          ),
        ],
      ),
    );
  }
}
