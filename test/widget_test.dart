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
    // Hero carousel: first slide is the morning view.
    expect(
        find.text('Morning — Sunrise over Kanchenjunga from Tiger Hill'),
        findsOneWidget);
    // Guest login is visible; the admin area is not in guest navigation
    // (only a discreet Staff login link in the footer — scroll to it,
    // the home ListView builds lazily).
    expect(find.text('Guest login'), findsOneWidget);
    await tester.dragUntilVisible(
      find.text('Staff login'),
      find.byType(ListView),
      const Offset(0, -300),
    );
    expect(find.text('Staff login'), findsOneWidget);
    expect(find.text('Admin'), findsNothing);
    await tester.dragUntilVisible(
      find.text('Register interest'),
      find.byType(ListView),
      const Offset(0, -300),
    );
    expect(find.text('Register interest'), findsOneWidget);
  });

  testWidgets('guest login greets the guest by name',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final store = HomestayStore();
    await store.init();
    await tester.pumpWidget(HomestayApp(store: store));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Guest login'));
    await tester.pumpAndSettle();
    expect(find.text('Guest login (demo)'), findsOneWidget);
    await tester.enterText(
        find.widgetWithText(TextField, 'Your name'), 'Asha');
    await tester.enterText(
        find.widgetWithText(TextField, 'Phone / WhatsApp or email'),
        '9876543210');
    await tester.tap(find.text('Log in as guest'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Hi, Asha'), findsOneWidget);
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
