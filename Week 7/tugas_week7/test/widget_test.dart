import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:dio/dio.dart';
import 'package:tugas_week7/main.dart';
import 'package:tugas_week7/models/drink.dart';
import 'package:tugas_week7/repositories/product_repository.dart';
import 'package:tugas_week7/screens/home_page.dart';
import 'package:tugas_week7/screens/product_detail_page.dart';
import 'package:tugas_week7/services/api_service.dart';
import 'package:tugas_week7/screens/splash_screen.dart';

void main() {
  testWidgets('Aplikasi menampilkan layar splash', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pump();

    expect(find.byType(SplashScreen), findsOneWidget);
    expect(find.text('Kopi Kenangan'), findsOneWidget);
    expect(find.text('Ada cerita di setiap tegukan'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pump(const Duration(seconds: 3));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Selamat Datang'), findsOneWidget);
  });

  testWidgets('Produk API membuka halaman detail', (WidgetTester tester) async {
    const drink = Drink(
      id: 'api_7',
      name: 'API Coffee',
      price: 25000,
      imageUrl: 'https://example.com/coffee.png',
      apiProductId: 7,
      description: 'Kopi pilihan',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: HomePage(
          drinkList: const [drink],
          onAddToCart: (_, _) {},
          onAdd: () {},
          onEdit: (_) {},
          onDelete: (_) {},
          repository: ProductRepository(ApiService(Dio())),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));

    await tester.tap(find.text('API Coffee'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(ProductDetailPage), findsOneWidget);
    expect(find.text('ID Produk: 7'), findsOneWidget);
    expect(find.text('Kopi pilihan'), findsOneWidget);
  });
}
