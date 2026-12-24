/// Pure calculators for the homestay app. No Flutter imports here, so they
/// are easy to unit-test. All money is in Indian rupees (₹).
library;

/// Guest stay quote: rooms x nights x rate, plus meals, extras, then tax.
double quoteTotal({
  required int rooms,
  required int nights,
  required double ratePerRoomNight,
  double mealsPerPersonPerDay = 0,
  int guests = 0,
  double extraBedTotal = 0,
  double taxiTotal = 0,
  double taxPercent = 0,
}) {
  final roomsCost = rooms * nights * ratePerRoomNight;
  final mealsCost = mealsPerPersonPerDay * guests * nights;
  final subtotal = roomsCost + mealsCost + extraBedTotal + taxiTotal;
  return subtotal * (1 + taxPercent / 100);
}

double quoteSubtotal({
  required int rooms,
  required int nights,
  required double ratePerRoomNight,
  double mealsPerPersonPerDay = 0,
  int guests = 0,
  double extraBedTotal = 0,
  double taxiTotal = 0,
}) {
  return rooms * nights * ratePerRoomNight +
      mealsPerPersonPerDay * guests * nights +
      extraBedTotal +
      taxiTotal;
}

double advanceAmount(double total, double advancePercent) =>
    total * advancePercent / 100;

double balanceAmount(double total, double advancePercent) =>
    total - advanceAmount(total, advancePercent);

/// Break-even room-nights per month.
/// Returns null when the contribution per room-night is not positive.
double? breakEvenRoomNights({
  required double fixedMonthly,
  required double pricePerRoomNight,
  required double variablePerRoomNight,
}) {
  final contribution = pricePerRoomNight - variablePerRoomNight;
  if (contribution <= 0) return null;
  return fixedMonthly / contribution;
}

/// Maximum monthly rent the homestay can afford (rent ceiling).
/// expectedRoomNights * contribution - other fixed costs, floored at 0.
double rentCeiling({
  required double expectedRoomNights,
  required double pricePerRoomNight,
  required double variablePerRoomNight,
  double otherFixedMonthly = 0,
}) {
  final value = expectedRoomNights * (pricePerRoomNight - variablePerRoomNight) -
      otherFixedMonthly;
  return value < 0 ? 0 : value;
}

/// Setup budget split by share, following the roadmap (Ch. 11):
/// rooms & bathrooms ~40%, kitchen & dining ~20%, safety/water/power ~15%,
/// linen/small items/listing ~10%, contingency ~15%.
Map<String, double> setupBudgetByShare(double totalSetup) => {
      'Rooms & bathrooms (40%)': totalSetup * 0.40,
      'Kitchen & dining (20%)': totalSetup * 0.20,
      'Safety, water & power (15%)': totalSetup * 0.15,
      'Linen, small items & listing (10%)': totalSetup * 0.10,
      'Contingency (15%)': totalSetup * 0.15,
    };

/// Monthly staff salary breakup.
double salaryGross({
  double basic = 0,
  double hra = 0,
  double food = 0,
  double travel = 0,
  double mobile = 0,
  double hill = 0,
  double other = 0,
}) =>
    basic + hra + food + travel + mobile + hill + other;

double salaryNet({
  required double gross,
  double pf = 0,
  double esi = 0,
  double advanceRecovery = 0,
}) =>
    gross - pf - esi - advanceRecovery;

/// Amount in words (Indian system: crore / lakh / thousand), e.g.
/// 45250 -> "Forty Five Thousand Two Hundred Fifty".
/// Only the whole-rupee part is worded; paise are ignored.
String amountInWords(int rupees) {
  if (rupees == 0) return 'Zero';
  if (rupees < 0) return 'Minus ${amountInWords(-rupees)}';
  const ones = [
    '', 'One', 'Two', 'Three', 'Four', 'Five', 'Six', 'Seven', 'Eight',
    'Nine', 'Ten', 'Eleven', 'Twelve', 'Thirteen', 'Fourteen', 'Fifteen',
    'Sixteen', 'Seventeen', 'Eighteen', 'Nineteen'
  ];
  const tens = [
    '', '', 'Twenty', 'Thirty', 'Forty', 'Fifty', 'Sixty', 'Seventy',
    'Eighty', 'Ninety'
  ];
  String twoDigits(int n) {
    if (n < 20) return ones[n];
    final t = tens[n ~/ 10];
    final o = ones[n % 10];
    return o.isEmpty ? t : '$t $o';
  }

  String threeDigits(int n) {
    final h = n ~/ 100;
    final rest = n % 100;
    final head = h > 0 ? '${ones[h]} Hundred' : '';
    if (rest == 0) return head;
    return head.isEmpty ? twoDigits(rest) : '$head ${twoDigits(rest)}';
  }

  final parts = <String>[];
  var n = rupees;
  final crore = n ~/ 10000000;
  if (crore > 0) {
    parts.add('${threeDigits(crore)} Crore');
    n %= 10000000;
  }
  final lakh = n ~/ 100000;
  if (lakh > 0) {
    parts.add('${twoDigits(lakh)} Lakh');
    n %= 100000;
  }
  final thousand = n ~/ 1000;
  if (thousand > 0) {
    parts.add('${twoDigits(thousand)} Thousand');
    n %= 1000;
  }
  if (n > 0) parts.add(threeDigits(n));
  return parts.join(' ');
}

String inr(double value) => '₹${value.toStringAsFixed(0)}';
