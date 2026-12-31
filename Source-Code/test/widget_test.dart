import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/widgets.dart';

import 'package:rainwater_calculator/app.dart';

void main() {
  testWidgets('Splash displays MealMatrix and navigates to onboarding', (tester) async {
    await tester.pumpWidget(const RainWaterApp());
    expect(find.byKey(const Key('mealmatrix-logo')), findsOneWidget);
    expect(
      find.text('Plan together. Eat better. Waste less.'),
      findsOneWidget,
    );

    await tester.pump(const Duration(milliseconds: 1900));
    expect(find.text('Plan together'), findsOneWidget);
  });

  testWidgets('Onboarding continue and skip navigation work', (tester) async {
    await tester.pumpWidget(const RainWaterApp());
    await tester.pump(const Duration(milliseconds: 1900));

    expect(find.text('Continue'), findsOneWidget);
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('Eat smarter'), findsOneWidget);

    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    expect(find.text('RainWater'), findsOneWidget);
    expect(find.text('Calculate'), findsOneWidget);
    expect(find.text('History'), findsOneWidget);
    expect(find.text('Guide'), findsOneWidget);
  });
}
