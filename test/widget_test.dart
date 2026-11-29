import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:state_management_demo/main.dart';

/// Memasang [MyApp] di dalam [ProviderScope] baru yang terisolasi per test.
Future<void> pumpCartApp(WidgetTester tester) async {
  await tester.pumpWidget(const ProviderScope(child: MyApp()));
}

void main() {
  testWidgets('Tambah barang lalu checkout mengosongkan keranjang',
      (tester) async {
    await pumpCartApp(tester);

    await tester.tap(find.byIcon(Icons.add).first); // tambah Laptop
    await tester.pumpAndSettle(); // animasi SnackBar muncul
    await tester.pump(const Duration(seconds: 5)); // tunggu SnackBar hilang
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.shopping_cart));
    await tester.pumpAndSettle();

    expect(find.text('Laptop'), findsOneWidget);
    await tester.tap(find.text('Checkout'));
    await tester.pump();
    expect(find.text('Keranjang kosong'), findsOneWidget);
  });

  testWidgets('Hapus per item mengurangi total dan mengosongkan keranjang',
      (tester) async {
    await pumpCartApp(tester);

    // Pastikan harga di Katalog memakai format Rupiah
    expect(find.text('Rp 10.000.000'), findsOneWidget);
    expect(find.text('Rp 200.000'), findsOneWidget);
    expect(find.text('Rp 500.000'), findsOneWidget);

    // Tambah Laptop (10.000.000) dan Mouse (200.000)
    await tester.tap(find.byIcon(Icons.add).at(0));
    await tester.pump();
    await tester.tap(find.byIcon(Icons.add).at(1));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.shopping_cart));
    await tester.pumpAndSettle();

    expect(find.text('Laptop'), findsOneWidget);
    expect(find.text('Mouse'), findsOneWidget);
    expect(find.text('Rp 10.000.000'), findsOneWidget);
    expect(find.text('Rp 200.000'), findsOneWidget);
    expect(find.text('Total: Rp 10.200.000'), findsOneWidget);

    // Hapus Laptop
    await tester.tap(find.byIcon(Icons.delete).first);
    await tester.pump();

    expect(find.text('Laptop'), findsNothing);
    expect(find.text('Mouse'), findsOneWidget);
    expect(find.text('Total: Rp 200.000'), findsOneWidget);

    // Hapus Mouse -> keranjang kosong
    await tester.tap(find.byIcon(Icons.delete).first);
    await tester.pump();

    expect(find.text('Keranjang kosong'), findsOneWidget);
    expect(find.text('Total: Rp 0'), findsOneWidget);
  });

  testWidgets('Menghapus satu item duplikat hanya menghapus satu kemunculan',
      (tester) async {
    await pumpCartApp(tester);

    // Tambah Mouse dua kali
    await tester.tap(find.byIcon(Icons.add).at(1));
    await tester.pump();
    await tester.tap(find.byIcon(Icons.add).at(1));
    await tester.pump();

    await tester.tap(find.byIcon(Icons.shopping_cart));
    await tester.pumpAndSettle();

    expect(find.text('Mouse'), findsNWidgets(2));
    expect(find.text('Total: Rp 400.000'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.delete).first);
    await tester.pump();

    expect(find.text('Mouse'), findsOneWidget);
    expect(find.text('Total: Rp 200.000'), findsOneWidget);
  });

  testWidgets('Badge keranjang tampil saat ada barang dan hilang saat kosong',
      (tester) async {
    await pumpCartApp(tester);

    // Saat keranjang kosong, label badge tidak tampil
    final badgeEmpty = tester.widget<Badge>(find.byType(Badge));
    expect(badgeEmpty.isLabelVisible, isFalse);

    // Tambah 2 barang -> badge tampil dengan angka 2
    await tester.tap(find.byIcon(Icons.add).at(0));
    await tester.pump();
    await tester.tap(find.byIcon(Icons.add).at(1));
    await tester.pump();

    final badgeTwo = tester.widget<Badge>(find.byType(Badge));
    expect(badgeTwo.isLabelVisible, isTrue);
    expect(find.text('2'), findsOneWidget);

    // Buka keranjang, hapus 1 item, lalu kembali -> badge menjadi 1
    // Tunggu kedua SnackBar selesai agar tidak menutupi tombol Checkout
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.shopping_cart));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.delete).first);
    await tester.pump();
    await tester.pageBack();
    await tester.pumpAndSettle();

    final badgeOne = tester.widget<Badge>(find.byType(Badge));
    expect(badgeOne.isLabelVisible, isTrue);
    expect(find.text('1'), findsOneWidget);

    // Buka keranjang lalu Checkout -> kembali ke katalog, badge hilang lagi
    await tester.tap(find.byIcon(Icons.shopping_cart));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Checkout'));
    await tester.pump();
    await tester.pageBack();
    await tester.pumpAndSettle();

    final badgeCleared = tester.widget<Badge>(find.byType(Badge));
    expect(badgeCleared.isLabelVisible, isFalse);
  });
}
