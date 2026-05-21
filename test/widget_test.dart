import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gold_calculator/domain/entities/gold_price.dart';
import 'package:gold_calculator/domain/repositories/gold_repository.dart';
import 'package:gold_calculator/main.dart';

class MockGoldRepository implements GoldRepository {
  @override
  Future<GoldPrice> fetchGoldPrice() async {
    return GoldPrice(
      basePrice: 1500000.0,
      currency: "IDR",
      timestamp: DateTime.now(),
    );
  }
}

void main() {
  testWidgets('Gold Price Calculator App smoke test', (WidgetTester tester) async {
    final mockRepository = MockGoldRepository();

    // Build our app and trigger a frame.
    await tester.pumpWidget(
      MyApp(goldRepository: mockRepository),
    );

    // Re-render UI after async fetch completes
    await tester.pumpAndSettle();

    // Verify that the screen title is present
    expect(find.text('Gold Calculator'), findsOneWidget);

    // Verify that input elements are present
    expect(find.byType(TextField), findsOneWidget);
    
    // Verify initial calculation text is displayed
    expect(find.text('Rp 0'), findsOneWidget);
  });
}
