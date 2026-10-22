import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hosil_design_system/hosil_design_system.dart';
import 'package:hosil_farm/data/repositories/farm_repository.dart';
import 'package:hosil_farm/screens/crop_health/crop_diagnosis_history_screen.dart';
import 'package:hosil_farm/screens/crop_health/crop_diagnosis_result_screen.dart';
import 'package:hosil_farm/screens/crop_health/crop_health_scanner_screen.dart';
import 'package:hosil_farm/screens/farm_dashboard_screen.dart';
import 'package:hosil_shared_models/hosil_shared_models.dart';

void main() {
  group('Hosil Farm AI Crop-Disease Scanner Widget Tests', () {
    late InMemoryFarmRepository repository;

    setUp(() {
      repository = InMemoryFarmRepository();
    });

    Widget createTestApp(Widget home) {
      return MaterialApp(
        theme: HosilTheme.lightTheme,
        home: home,
      );
    }

    testWidgets('CropHealthScannerScreen renders viewfinder, selectors, and disclaimer', (tester) async {
      await tester.pumpWidget(createTestApp(
        CropHealthScannerScreen(
          repository: repository,
          initialFarmId: 'farm-001',
        ),
      ));
      await tester.pumpAndSettle();

      expect(find.text('Agro AI Kasallik Skaneri'), findsOneWidget);
      expect(find.text('Bargni quyosh nurida yaqindan, aniq fokusda suratga oling. Kasallangan qismini markazga qoʻying.'), findsOneWidget);
      expect(find.text('Suratga Olish'), findsOneWidget);
      expect(find.text('Galereya'), findsOneWidget);
      expect(find.text('Ekin va Maydon Maʼlumotlari'), findsOneWidget);
      expect(find.text('AI Tahlildan Oʻtkazish'), findsOneWidget);
      expect(find.textContaining('FARM-011'), findsOneWidget);
    });

    testWidgets('Simulating camera capture and analyzing navigates to Result Screen', (tester) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(createTestApp(
        CropHealthScannerScreen(
          repository: repository,
          initialFarmId: 'farm-001',
        ),
      ));
      await tester.pumpAndSettle();

      // Tap capture button
      await tester.tap(find.text('Suratga Olish'));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 3)); // Wait for SnackBar to dismiss

      expect(find.text('JPEG (Normallashtirilgan, ~450 KB)'), findsOneWidget);
      expect(find.text('Qayta Suratga Olish'), findsOneWidget);

      // Tap analyze button
      final analyzeBtn = find.text('AI Tahlildan Oʻtkazish');
      await tester.ensureVisible(analyzeBtn);
      await tester.pumpAndSettle();
      await tester.tap(analyzeBtn);
      await tester.pumpAndSettle();

      // Should navigate to CropDiagnosisResultScreen
      expect(find.text('AI Tashxis Natijasi'), findsOneWidget);
      expect(find.text('Fitoftoroz (Late Blight)'), findsOneWidget);
      expect(find.text('92.5%'), findsOneWidget);
      expect(find.textContaining('FARM-011'), findsOneWidget);
      expect(find.text('Alomatlar va Tahlil'), findsOneWidget);
      expect(find.text('Tavsiya Etilgan Agrotexnik Choralar'), findsOneWidget);
      expect(find.text('Faoliyat Jurnaliga Saqlash'), findsOneWidget);
    });

    testWidgets('CropDiagnosisResultScreen converts diagnosis into farm activity', (tester) async {
      final sampleDiagnosis = CropDiseaseDiagnosisModel(
        id: 'diag-test-123',
        userId: 'user-001',
        farmId: 'farm-001',
        fieldId: 'fld-001',
        cropType: 'Pomidor',
        status: 'COMPLETED',
        conditionName: 'Pomidor fitoftorozi',
        conditionCode: 'TOMATO_LATE_BLIGHT',
        confidenceScore: 0.942,
        isHealthy: false,
        severity: 'HIGH',
        agronomicAdvice: 'Tomchilatib sugʻorishga oʻting',
        culturalControls: 'Zararlangan barglarni olib tashlang',
        recommendedChecks: 'Barg orqasini koʻring',
        modelName: 'Hosil-CropVision-Sandbox',
        modelVersion: '1.0.0-dev',
        isSimulated: true,
      );

      await tester.pumpWidget(createTestApp(
        CropDiagnosisResultScreen(
          diagnosis: sampleDiagnosis,
          repository: repository,
        ),
      ));
      await tester.pumpAndSettle();

      final convertBtn = find.text('Faoliyat Jurnaliga Saqlash');
      expect(convertBtn, findsOneWidget);

      // Scroll to button and tap
      await tester.ensureVisible(convertBtn);
      await tester.pumpAndSettle();
      await tester.tap(convertBtn);
      await tester.pumpAndSettle();

      expect(find.text('Faoliyatga saqlandi'), findsOneWidget);

      // Verify activity was recorded in repository
      final activities = await repository.getActivities('farm-001');
      expect(activities.isNotEmpty, isTrue);
      expect(activities.first.notes, contains('[AI Tahlili]: Pomidor fitoftorozi'));
    });

    testWidgets('CropDiagnosisHistoryScreen lists previous inspections', (tester) async {
      await tester.pumpWidget(createTestApp(
        CropDiagnosisHistoryScreen(
          repository: repository,
          farmId: 'farm-001',
        ),
      ));
      await tester.pumpAndSettle();

      expect(find.text('Tahlillar Tarixi'), findsOneWidget);
      expect(find.text('Fitoftoroz (Late Blight)'), findsOneWidget);
      expect(find.text('Pomidor'), findsOneWidget);
      expect(find.text('92.5%'), findsOneWidget);
    });

    testWidgets('FarmDashboardScreen AI Skaner quick button opens CropHealthScannerScreen', (tester) async {
      await tester.pumpWidget(createTestApp(
        FarmDashboardScreen(
          repository: repository,
        ),
      ));
      await tester.pumpAndSettle();

      expect(find.text('AI Skaner'), findsOneWidget);

      // Tap AI Skaner button
      await tester.tap(find.text('AI Skaner'));
      await tester.pumpAndSettle();

      expect(find.text('Agro AI Kasallik Skaneri'), findsOneWidget);
      expect(find.text('AI Tahlildan Oʻtkazish'), findsOneWidget);
    });
  });
}
