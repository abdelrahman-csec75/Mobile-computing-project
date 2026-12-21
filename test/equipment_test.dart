import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:padel_equipment_rental_and_management_system/models/app_user.dart';
import 'package:padel_equipment_rental_and_management_system/models/category.dart';
import 'package:padel_equipment_rental_and_management_system/models/equipment.dart';
import 'package:padel_equipment_rental_and_management_system/providers/catalog_provider.dart';
import 'package:padel_equipment_rental_and_management_system/providers/user_provider.dart';
import 'package:padel_equipment_rental_and_management_system/screens/manager/set_rent_and_quant.dart';

class _FakeCatalogProvider extends CatalogProvider {
  @override
  List<Category> get categories => const [
    Category(
      id: 'c1',
      name: 'Padel Rackets',
      icon: Icons.sports_tennis,
      order: 1,
    ),
  ];

  @override
  Future<void> startCatalogSync({bool force = false}) async {}
}

void main() {
  test('Equipment.fromFirestore enforces static 1-week duration and prices', () {
    final item = Equipment.fromFirestore(
      id: 'e16',
      data: {
        'name': 'Test Racket',
        'categoryId': 'c1',
        'price': 250,
        'fullPrice': 6000,
        'availableQty': 3,
        'barcode': '6221000000016',
        'description': 'Pro racket',
        'image': '',
      },
    );

    expect(item.id, 'e16');
    expect(item.price, 250);
    expect(item.fullPrice, 6000);
    expect(item.rentalDurationDays, Equipment.staticRentalDurationDays);
    expect(item.rentalDurationLabel, '1 week');

    final serialized = item.toFirestore(createdBy: 'owner-1');
    expect(serialized['rentalDurationDays'], 7);
    expect(serialized['rentalDuration'], '1 week');
    expect(serialized['fullPrice'], 6000);
    expect(serialized['createdBy'], 'owner-1');
  });

  testWidgets('ManageEquipmentScreen blocks non-owner users', (tester) async {
    final userProvider = UserProvider()
      ..setUser(
        AppUser(
          uid: 'u1',
          name: 'Player One',
          email: 'player@test.com',
          birthdate: DateTime(2000, 1, 1),
          role: 'player',
        ),
      );

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<UserProvider>.value(value: userProvider),
          ChangeNotifierProvider<CatalogProvider>(
            create: (_) => _FakeCatalogProvider(),
          ),
        ],
        child: const MaterialApp(home: ManageEquipmentScreen()),
      ),
    );

    expect(find.text('Access restricted'), findsOneWidget);
    expect(find.text('Only facility owners can manage equipment.'), findsOneWidget);
  });

  testWidgets('ManageEquipmentScreen renders owner fields and static 1-week duration', (
    tester,
  ) async {
    final userProvider = UserProvider()
      ..setUser(
        AppUser(
          uid: 'u2',
          name: 'Owner One',
          email: 'owner@test.com',
          birthdate: DateTime(1990, 5, 5),
          role: 'owner',
        ),
      );

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<UserProvider>.value(value: userProvider),
          ChangeNotifierProvider<CatalogProvider>(
            create: (_) => _FakeCatalogProvider(),
          ),
        ],
        child: const MaterialApp(home: ManageEquipmentScreen()),
      ),
    );

    expect(find.text('Add Equipment'), findsOneWidget);
    expect(find.text('Gallery'), findsOneWidget);
    expect(find.text('Camera'), findsOneWidget);
    expect(find.text('Rental cost (EGP · static 1 week)'), findsOneWidget);
    expect(find.text('1 week (static)'), findsOneWidget);
    expect(find.text('Full price (EGP)'), findsOneWidget);
  });
}
