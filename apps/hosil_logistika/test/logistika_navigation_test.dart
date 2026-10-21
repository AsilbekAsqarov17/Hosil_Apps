import 'package:flutter_test/flutter_test.dart';
import 'package:hosil_shared_models/hosil_shared_models.dart';
import 'package:hosil_logistika/data/repositories/logistics_repository.dart';
import 'package:hosil_logistika/main.dart';

void main() {
  group('InMemoryLogisticsRepository', () {
    test('initializes default shipments and supports creating shipments and updating status', () async {
      final repo = InMemoryLogisticsRepository();

      final initial = await repo.getMyShipments();
      expect(initial.length, equals(2));
      expect(initial.first.requestNumber, equals('SHP-2026-081'));

      final loads = await repo.getAvailableLoads();
      expect(loads.length, equals(2));

      final created = await repo.createShipment(const ShipmentRequestModel(
        id: 'shp-new',
        requestNumber: 'SHP-2026-083',
        cargoDescription: 'Bugʻdoy urugʻi (200 qop)',
        cargoWeightKg: 10000.0,
        originRegion: 'Toshkent viloyati',
        originDistrict: 'Bekobod tumani',
        destinationRegion: 'Samarqand viloyati',
        destinationDistrict: 'Pastdargʻom tumani',
        status: 'REQUESTED',
      ));
      expect(created.id, equals('shp-new'));

      final updated = await repo.getMyShipments();
      expect(updated.length, equals(3));
      expect(updated.first.requestNumber, equals('SHP-2026-083'));

      await repo.updateShipmentStatus('shp-001', 'ACCEPTED');
      final checked = await repo.getMyShipments();
      final target = checked.firstWhere((s) => s.id == 'shp-001');
      expect(target.status, equals('ACCEPTED'));

      final profile = await repo.getCarrierProfile();
      expect(profile.companyName, equals('Vodiy Express Logistika MCHJ'));
      expect(profile.verificationStatus, equals('VERIFIED'));
    });
  });

  group('LogistikaNavigationShell Widget Test', () {
    testWidgets('renders home screen and navigates across all 5 tabs', (tester) async {
      final repo = InMemoryLogisticsRepository();

      await tester.pumpWidget(HosilLogistikaApp(repository: repo));
      await tester.pumpAndSettle();

      // Tab 0: Asosiy
      expect(find.text('Yuk Joʻnatuvchi Paneli'), findsOneWidget);
      expect(find.text('Xavfsiz agrologistika tizimi'), findsOneWidget);
      expect(find.text('SHP-2026-081'), findsOneWidget);

      // Navigate to Tab 1: Yuklar
      await tester.tap(find.text('Yuklar'));
      await tester.pumpAndSettle();
      expect(find.text('Mening Yuk Buyurtmalarim'), findsOneWidget);

      // Navigate to Tab 2: Marshrut
      await tester.tap(find.text('Marshrut'));
      await tester.pumpAndSettle();
      expect(find.text('Jonli Marshrut va Kuzatuv'), findsOneWidget);
      expect(find.textContaining('Yuk qabul qilish xavfsizlik qoidasi'), findsOneWidget);

      // Navigate to Tab 3: Lizing
      await tester.tap(find.text('Lizing'));
      await tester.pumpAndSettle();
      expect(find.text('Texnika va Avtotransport Lizingi'), findsOneWidget);
      expect(find.textContaining('DEC-013'), findsOneWidget);
      expect(find.text('Lizing kalkulyatori (Taxminiy hisob)'), findsOneWidget);

      // Navigate to Tab 4: Profil
      await tester.tap(find.text('Profil'));
      await tester.pumpAndSettle();
      expect(find.text('Tashuvchi Profili va Avtopark'), findsOneWidget);
      expect(find.text('Vodiy Express Logistika MCHJ'), findsOneWidget);
      expect(find.text('✓ Tasdiqlangan tashuvchi'), findsOneWidget);
    });
  });
}
