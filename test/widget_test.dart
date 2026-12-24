import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:homestay_app/main.dart';
import 'package:homestay_app/store.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<HomestayStore> freshStore() async {
  SharedPreferences.setMockInitialValues({});
  final store = HomestayStore();
  await store.init();
  return store;
}

Future<void> pumpApp(WidgetTester tester, HomestayStore store) async {
  await tester.pumpWidget(HomestayApp(store: store));
  await tester.pumpAndSettle();
}

/// Staff login through the footer link, with a demo account + PIN 1234.
Future<void> staffLogin(
    WidgetTester tester, String email, String pin) async {
  await tester.scrollUntilVisible(
    find.text('Staff login'),
    300,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.ensureVisible(find.text('Staff login'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Staff login'));
  await tester.pumpAndSettle();
  expect(find.text('Staff login'), findsWidgets);
  // The login screen has exactly two TextFields: email, then PIN.
  // The footer pins the form into a short scroll area, so scroll the
  // PIN field into view before typing into it.
  await tester.enterText(
      find.widgetWithText(TextField, 'Staff email (demo account)'), email);
  await tester.scrollUntilVisible(
    find.widgetWithText(TextField, 'PIN'),
    100,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.enterText(find.widgetWithText(TextField, 'PIN'), pin);
  await tester.scrollUntilVisible(
    find.text('Log in'),
    100,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.tap(find.text('Log in'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('guest home shows coming-soon and the enquiry form',
      (WidgetTester tester) async {
    final store = await freshStore();
    await pumpApp(tester, store);

    expect(find.textContaining('COMING SOON'), findsWidgets);
    expect(find.text('A small home in the hills'), findsOneWidget);
    // Hero carousel: first slide is the morning view.
    expect(
        find.text('Morning — Sunrise over Kanchenjunga from Tiger Hill'),
        findsOneWidget);
    // Guest login is visible in the shared header; the admin area is
    // not in guest navigation (only a discreet Staff login link in
    // the footer — scroll to it, the home ListView builds lazily).
    expect(find.text('Guest login'), findsOneWidget);
    await tester.scrollUntilVisible(
    find.text('Staff login'),
    300,
    scrollable: find.byType(Scrollable).first,
  );
    expect(find.text('Staff login'), findsOneWidget);
    expect(find.text('Admin'), findsNothing);
    await tester.scrollUntilVisible(
    find.text('Register interest'),
    300,
    scrollable: find.byType(Scrollable).first,
  );
    expect(find.text('Register interest'), findsOneWidget);
  });

  testWidgets('guest landing page has no Stays/Finance/Documents/Settings',
      (WidgetTester tester) async {
    final store = await freshStore();
    await pumpApp(tester, store);

    // No bottom navigation at all for guests, and exactly one header.
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.byType(AppBar), findsOneWidget);
    expect(find.text('Stays'), findsNothing);
    expect(find.text('Finance'), findsNothing);
    expect(find.text('Documents'), findsNothing);
    expect(find.text('Settings'), findsNothing);
    expect(find.text('Operations'), findsNothing);
    // But the shared header and footer are there.
    expect(find.text('Homion'), findsWidgets);
    await tester.scrollUntilVisible(
    find.text('Homion · v0.2.0'),
    300,
    scrollable: find.byType(Scrollable).first,
  );
    expect(find.text('Homion · v0.2.0'), findsOneWidget);
    // The UltronNisith credit is a RichText span (not a Text widget),
    // so check the footer's plain-text line instead.
    expect(find.text('Made with care in the North Bengal hills'),
        findsOneWidget);
  });

  testWidgets('guest landing shows dummy rooms, food, local points, chart',
      (WidgetTester tester) async {
    final store = await freshStore();
    await pumpApp(tester, store);

    // Dummy rooms: sample rooms, labelled not bookable.
    await tester.scrollUntilVisible(
    find.text('Kanchenjunga View Room'),
    300,
    scrollable: find.byType(Scrollable).first,
  );
    expect(find.text('Kanchenjunga View Room'), findsOneWidget);
    await tester.scrollUntilVisible(
    find.text('Tea Garden Room'),
    300,
    scrollable: find.byType(Scrollable).first,
  );
    expect(find.text('Tea Garden Room'), findsOneWidget);
    expect(find.text('Sample room — not bookable'), findsWidgets);
    // Photo gallery.
    await tester.scrollUntilVisible(
    find.text('The hills, in photos'),
    300,
    scrollable: find.byType(Scrollable).first,
  );
    expect(find.text('The hills, in photos'), findsOneWidget);
    // The gallery's first card is built once the section is in view;
    // later cards build only when the strip itself scrolls sideways.
    expect(find.text('Sunrise over Kanchenjunga, Tiger Hill'),
        findsOneWidget);
    // Fooding section.
    await tester.scrollUntilVisible(
    find.text('Home food, hill style'),
    300,
    scrollable: find.byType(Scrollable).first,
  );
    expect(find.text('Home food, hill style'), findsOneWidget);
    expect(find.textContaining('thukpa on a cold evening'), findsOneWidget);
    // Local points.
    await tester.scrollUntilVisible(
    find.text('Around here — local points'),
    300,
    scrollable: find.byType(Scrollable).first,
  );
    expect(find.text('Around here — local points'), findsOneWidget);
    await tester.scrollUntilVisible(
    find.text('Tiger Hill — sunrise'),
    300,
    scrollable: find.byType(Scrollable).first,
  );
    expect(find.text('Tiger Hill — sunrise'), findsOneWidget);
    // Seasonal chart (general guide, not booking data).
    await tester.scrollUntilVisible(
    find.text('When to come — a general guide'),
    300,
    scrollable: find.byType(Scrollable).first,
  );
    expect(find.text('When to come — a general guide'), findsOneWidget);
    expect(find.text('Best months to visit — a general guide'),
        findsOneWidget);
    expect(find.textContaining('Guide only — not occupancy'), findsOneWidget);
  });

  testWidgets('staff screens share exactly one Homion header',
      (WidgetTester tester) async {
    final store = await freshStore();
    await pumpApp(tester, store);

    await staffLogin(tester, 'owner@homestay.demo', '1234');
    // Every staff destination uses the one shared HomionAppBar from
    // the staff shell — never a second header stacked under it.
    // (Guest home already asserts exactly one AppBar above.)
    for (final dest in ['Stays', 'Finance', 'Documents', 'Settings']) {
      await tester.tap(find.text(dest));
      await tester.pumpAndSettle();
      expect(find.byType(AppBar), findsOneWidget);
      expect(find.text('Homion'), findsWidgets);
      expect(find.byType(NavigationBar), findsOneWidget);
    }
    // Operations destination: content-only page in the same shell.
    await tester.tap(find.text('Operations'));
    await tester.pumpAndSettle();
    expect(find.byType(AppBar), findsOneWidget);
    expect(find.text('Homion'), findsWidgets);
  });

  testWidgets('guest login greets the guest by name',
      (WidgetTester tester) async {
    final store = await freshStore();
    await pumpApp(tester, store);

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

  testWidgets('owner login shows all sections incl. Finance and Settings',
      (WidgetTester tester) async {
    final store = await freshStore();
    await pumpApp(tester, store);

    await staffLogin(tester, 'owner@homestay.demo', '1234');
    // Staff shell: role chip in the shared header, all destinations.
    expect(find.text('Owner / Admin'), findsWidgets);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Stays'), findsOneWidget);
    expect(find.text('Finance'), findsOneWidget);
    expect(find.text('Documents'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('Operations'), findsOneWidget);

    // Finance opens and calculates a quote.
    await tester.tap(find.text('Finance'));
    await tester.pumpAndSettle();
    expect(find.text('Guest stay quote'), findsOneWidget);
    await tester.tap(find.text('Calculate quote'));
    await tester.pump();
    // Default: 2 rooms x 2 nights x ₹3000 + meals 600 x 4 x 2 = ₹16,800.
    expect(find.textContaining('₹16800'), findsOneWidget);
    // The shared footer is on the staff screen too.
    await tester.scrollUntilVisible(
    find.text('Homion · v0.2.0'),
    300,
    scrollable: find.byType(Scrollable).first,
  );
    expect(find.text('Homion · v0.2.0'), findsOneWidget);
  });

  testWidgets('manager login shows Stays and Documents, no Finance/Settings',
      (WidgetTester tester) async {
    final store = await freshStore();
    await pumpApp(tester, store);

    await staffLogin(tester, 'manager@homestay.demo', '1234');
    expect(find.text('Manager'), findsWidgets);
    expect(find.text('Stays'), findsOneWidget);
    expect(find.text('Documents'), findsOneWidget);
    expect(find.text('Operations'), findsOneWidget);
    expect(find.text('Finance'), findsNothing);
    expect(find.text('Settings'), findsNothing);
  });

  testWidgets('helper login shows Operations only (plus guest Home)',
      (WidgetTester tester) async {
    final store = await freshStore();
    await pumpApp(tester, store);

    await staffLogin(tester, 'helper@homestay.demo', '1234');
    expect(find.text('Helper'), findsWidgets);
    expect(find.text('Operations'), findsOneWidget);
    expect(find.text('Stays'), findsNothing);
    expect(find.text('Finance'), findsNothing);
    expect(find.text('Documents'), findsNothing);
    expect(find.text('Settings'), findsNothing);
  });

  testWidgets('staff log-out returns to the guest-only landing page',
      (WidgetTester tester) async {
    final store = await freshStore();
    await pumpApp(tester, store);

    await staffLogin(tester, 'owner@homestay.demo', '1234');
    expect(find.byType(NavigationBar), findsOneWidget);
    await tester.tap(find.byTooltip('Log out (staff)'));
    await tester.pumpAndSettle();
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.text('Finance'), findsNothing);
    expect(find.text('Guest login'), findsOneWidget);
  });
}
