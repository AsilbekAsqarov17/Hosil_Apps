import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hosil_shared_models/hosil_shared_models.dart';
import 'package:hosil_farm/data/repositories/farm_repository.dart';
import 'package:hosil_farm/main.dart';

void main() {
  group('InMemoryFarmRepository', () {
    test('initializes baseline data and supports adding fields, crops, activities', () async {
      final repo = InMemoryFarmRepository();

      final farms = await repo.getFarms();
      expect(farms.length, equals(1));
      expect(farms.first.name, equals('Baraka Fermer Xoʻjaligi'));

      final initialFields = await repo.getFields('farm-001');
      expect(initialFields.length, equals(2));

      await repo.addField(const FieldModel(
        id: 'fld-999',
        farmId: 'farm-001',
        name: '3-Maydon (Tajriba)',
        area: '2.5',
      ));
      final updatedFields = await repo.getFields('farm-001');
      expect(updatedFields.length, equals(3));

      final initialCrops = await repo.getCropCycles('farm-001');
      expect(initialCrops.length, equals(1));
      expect(initialCrops.first.cropType, equals('Pomidor'));

      await repo.addCropCycle(const CropCycleModel(
        id: 'crop-999',
        fieldId: 'fld-999',
        cropType: 'Bugʻdoy',
        variety: 'Grom',
      ));
      final updatedCrops = await repo.getCropCycles('farm-001');
      expect(updatedCrops.length, equals(2));

      final initialActs = await repo.getActivities('farm-001');
      expect(initialActs.length, equals(2));

      await repo.recordActivity(FarmActivityModel(
        id: 'act-999',
        cropCycleId: 'crop-999',
        fieldId: 'fld-999',
        activityType: 'Sugʻorish',
        activityTimestamp: DateTime.now(),
        quantity: '2',
        unit: 'soat',
      ));
      final updatedActs = await repo.getActivities('farm-001');
      expect(updatedActs.length, equals(3));
      expect(updatedActs.first.id, equals('act-999'));
    });
  });

  group('FarmNavigationShell Widget Test', () {
    testWidgets('renders dashboard and navigates across all 5 tabs', (tester) async {
      final repo = InMemoryFarmRepository();

      await tester.pumpWidget(HosilFarmApp(repository: repo));
      await tester.pumpAndSettle();

      // Tab 0: Boshqaruv
      expect(find.text('Baraka Fermer Xoʻjaligi'), findsOneWidget);
      expect(find.text('Agro Ob-havo Xizmati'), findsOneWidget);
      expect(find.text('Tezkor Amallar'), findsOneWidget);

      // Navigate to Tab 1: Dalalar
      await tester.tap(find.byIcon(Icons.map_outlined));
      await tester.pumpAndSettle();
      expect(find.text('Dalalar va Maydonlar'), findsOneWidget);
      expect(find.text('1-Maydon (Shimoliy)'), findsOneWidget);

      // Navigate to Tab 2: Ekinlar
      await tester.tap(find.byIcon(Icons.eco_outlined));
      await tester.pumpAndSettle();
      expect(find.text('Ekin Sikllari va Agrotexnika'), findsOneWidget);
      expect(find.textContaining('Pomidor'), findsOneWidget);

      // Navigate to Tab 3: Faoliyat
      await tester.tap(find.byIcon(Icons.event_note_outlined));
      await tester.pumpAndSettle();
      expect(find.text('Faoliyatlar Jurnali'), findsOneWidget);
      expect(find.textContaining('Sugʻorish'), findsWidgets);

      // Navigate to Tab 4: Profil
      await tester.tap(find.byIcon(Icons.person_outline));
      await tester.pumpAndSettle();
      expect(find.text('Fermer Xoʻjaligi Profili'), findsOneWidget);
      expect(find.text('Alisher Usmonov'), findsOneWidget);
    });
  });
}
