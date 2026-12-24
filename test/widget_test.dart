import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:homestay_app/main.dart';
import 'package:homestay_app/store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('guest home shows coming-soon and the enquiry form',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final store = HomestayStore();
    await store.init();
    await tester.pumpWidget(HomestayApp(store: store));
    await tester.pumpAndSettle();

    expect(find.textContaining('COMING SOON'), findsWidgets);
    expect(find.text('A small home in the hills'), findsOneWidget);
    await tester.dragUntilVisible(
      find.text('Register interest'),
      find.byType(ListView),
      const Offset(0, -300),
    );
    expect(find.text('Register interest'), findsOneWidget);
    // Guest navigation must not expose the admin area.
    expect(find.text('Admin'), findsNothing);
    expect(find.text('Staff login'), findsNothing);
  });

  testWidgets('finance tab opens and calculates a quote',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final store = HomestayStore();
    await store.init();
    await tester.pumpWidget(HomestayApp(store: store));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Finance'));
    await tester.pumpAndSettle();
    expect(find.text('Guest stay quote'), findsOneWidget);

    await tester.tap(find.text('Calculate quote'));
    await tester.pump();
    // Default: 2 rooms x 2 nights x ₹3000 + meals 600 x 4 x 2 = ₹16,800.
    expect(find.textContaining('₹16800'), findsOneWidget);
  });
}
