import 'package:flutter_test/flutter_test.dart';
import 'package:homestay_app/calculators.dart';

void main() {
  group('guest stay quote', () {
    test('rooms x nights x rate, no extras', () {
      expect(
        quoteTotal(rooms: 2, nights: 2, ratePerRoomNight: 3000),
        12000,
      );
    });

    test('meals, extras and tax are added', () {
      // Rooms 2x2x3000=12000, meals 600x4x2=4800, extra 500, taxi 1000
      // subtotal 18300, +10% tax = 20130.
      expect(
        quoteTotal(
          rooms: 2,
          nights: 2,
          ratePerRoomNight: 3000,
          mealsPerPersonPerDay: 600,
          guests: 4,
          extraBedTotal: 500,
          taxiTotal: 1000,
          taxPercent: 10,
        ),
        closeTo(20130, 0.01),
      );
    });

    test('advance is 50% by default and balance is the rest', () {
      expect(advanceAmount(12000, 50), 6000);
      expect(balanceAmount(12000, 50), 6000);
    });
  });

  group('break-even and rent ceiling', () {
    test('roadmap example: 45000 / (3000-800) is about 21 room-nights', () {
      final be = breakEvenRoomNights(
        fixedMonthly: 45000,
        pricePerRoomNight: 3000,
        variablePerRoomNight: 800,
      );
      expect(be, isNotNull);
      expect(be!, closeTo(20.45, 0.01));
    });

    test('no break-even when price is at or below variable cost', () {
      expect(
        breakEvenRoomNights(
          fixedMonthly: 45000,
          pricePerRoomNight: 800,
          variablePerRoomNight: 800,
        ),
        isNull,
      );
    });

    test('rent ceiling floors at zero', () {
      expect(
        rentCeiling(
          expectedRoomNights: 5,
          pricePerRoomNight: 1000,
          variablePerRoomNight: 800,
          otherFixedMonthly: 50000,
        ),
        0,
      );
    });
  });

  group('salary breakup', () {
    test('gross sums the components, net deducts PF/ESI/advance', () {
      final gross = salaryGross(
        basic: 12000,
        hra: 2000,
        food: 1500,
        travel: 500,
        mobile: 300,
        hill: 700,
      );
      expect(gross, 17000);
      expect(
        salaryNet(gross: gross, pf: 1000, esi: 200, advanceRecovery: 500),
        15300,
      );
    });
  });

  group('setup budget shares', () {
    test('shares add up to the total', () {
      final budget = setupBudgetByShare(300000);
      final sum = budget.values.reduce((a, b) => a + b);
      expect(sum, closeTo(300000, 0.01));
      expect(budget['Rooms & bathrooms (40%)'], 120000);
      expect(budget['Contingency (15%)'], 45000);
    });
  });

  group('amount in words', () {
    test('zero, thousands and lakhs', () {
      expect(amountInWords(0), 'Zero');
      expect(amountInWords(12000), 'Twelve Thousand');
      expect(amountInWords(45250),
          'Forty Five Thousand Two Hundred Fifty');
      expect(amountInWords(150000), 'One Lakh Fifty Thousand');
    });
  });
}
