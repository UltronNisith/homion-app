import 'package:flutter/material.dart';

import 'calculators.dart';
import 'main.dart';
import 'store.dart';

class DocField {
  final String key;
  final String label;
  final bool numeric;
  final bool multiline;
  const DocField(this.key, this.label, {this.numeric = false, this.multiline = false});
}

class DocDef {
  final String id;
  final String title;
  final String subtitle;
  final List<DocField> fields;
  const DocDef(this.id, this.title, this.subtitle, this.fields);
}

const docDefs = [
  DocDef('booking', 'Booking Form',
      'One form per booking. Confirmed only after advance + receipt.',
      [
        DocField('bookingId', 'Booking ID (e.g. BK-2027-001)'),
        DocField('guestName', 'Lead guest full name'),
        DocField('phone', 'Phone / WhatsApp'),
        DocField('email', 'Email'),
        DocField('property', 'Property (Darjeeling / Kalimpong)'),
        DocField('checkInDate', 'Check-in date'),
        DocField('checkOutDate', 'Check-out date'),
        DocField('nights', 'Nights', numeric: true),
        DocField('rooms', 'Rooms required (1–3)', numeric: true),
        DocField('guests', 'Total guests (max 6)', numeric: true),
        DocField('guestNames', 'Names of all guests', multiline: true),
        DocField('mealPlan', 'Meal plan (Room only / Breakfast / Breakfast + dinner / All meals)'),
        DocField('foodPref', 'Food preference / allergies'),
        DocField('pickup', 'Pickup needed? From where?'),
        DocField('special', 'Special requests', multiline: true),
      ]),
  DocDef('confirmation', 'Booking Confirmation Receipt',
      'Full breakup, advance received, balance payable.',
      [
        DocField('receiptNo', 'Receipt No.'),
        DocField('bookingId', 'Booking ID'),
        DocField('guestName', 'Guest name'),
        DocField('property', 'Property (Darjeeling / Kalimpong)'),
        DocField('dates', 'Stay dates'),
        DocField('rooms', 'Rooms', numeric: true),
        DocField('nights', 'Nights', numeric: true),
        DocField('rate', 'Rate per room per night (₹)', numeric: true),
        DocField('meals', 'Meals total (₹)', numeric: true),
        DocField('taxPercent', 'Tax %', numeric: true),
        DocField('advancePaid', 'Advance received (₹)', numeric: true),
      ]),
  DocDef('payment', 'Payment Receipt',
      'Guest copy + office copy for every payment.',
      [
        DocField('receiptNo', 'Receipt No.'),
        DocField('bookingId', 'Booking ID'),
        DocField('guestName', 'Guest name'),
        DocField('dates', 'Stay dates'),
        DocField('purpose', 'Purpose (Advance / Balance / Food / Extras)'),
        DocField('mode', 'Payment mode (Cash / UPI / Bank / Card)'),
        DocField('txnRef', 'Transaction / UTR reference'),
        DocField('amount', 'Amount received (₹)', numeric: true),
        DocField('totalPayable', 'Total payable (₹)', numeric: true),
        DocField('paidEarlier', 'Paid earlier (₹)', numeric: true),
      ]),
  DocDef('checkin', 'Check-in Registration & House Rules',
      'ID record for up to 6 guests + signed house rules.',
      [
        DocField('bookingId', 'Booking ID'),
        DocField('guestName', 'Lead guest name'),
        DocField('phone', 'Phone'),
        DocField('checkInDate', 'Check-in date & time'),
        DocField('checkOutDate', 'Check-out date & time'),
        DocField('rooms', 'Rooms allotted'),
        DocField('guestNames', 'All guests — name, age, ID type & number', multiline: true),
        DocField('emergency', 'Emergency contact (name + phone)'),
        DocField('total', 'Total payable (₹)', numeric: true),
        DocField('advancePaid', 'Advance paid (₹)', numeric: true),
        DocField('deposit', 'Security deposit (₹)', numeric: true),
      ]),
  DocDef('offer', 'Staff Offer Letter',
      'Role, hours, probation + monthly salary breakup table.',
      [
        DocField('refNo', 'Ref. No. (EMP-…)'),
        DocField('staffName', 'Staff name'),
        DocField('phone', 'Phone'),
        DocField('position', 'Position (Resident host / Cook / Housekeeping / Helper)'),
        DocField('joining', 'Joining date'),
        DocField('probation', 'Probation (months)', numeric: true),
        DocField('basic', 'Basic salary (₹/month)', numeric: true),
        DocField('hra', 'HRA (₹/month)', numeric: true),
        DocField('food', 'Food allowance (₹/month)', numeric: true),
        DocField('travel', 'Travel allowance (₹/month)', numeric: true),
        DocField('mobile', 'Mobile allowance (₹/month)', numeric: true),
        DocField('hill', 'Hill allowance (₹/month)', numeric: true),
        DocField('pf', 'Less: PF (₹)', numeric: true),
        DocField('esi', 'Less: ESI (₹)', numeric: true),
        DocField('advanceRecovery', 'Less: Advance recovery (₹)', numeric: true),
      ]),
  DocDef('policy', 'Staff Policy & Code of Conduct',
      'Guest privacy, money honesty, cleanliness, attendance, discipline.',
      [
        DocField('staffName', 'Staff name'),
        DocField('position', 'Position'),
        DocField('date', 'Date'),
        DocField('notes', 'Notes / exceptions agreed', multiline: true),
      ]),
  DocDef('joining', 'Staff Joining Form & Document Checklist',
      'References, bank details, documents received, items handed over.',
      [
        DocField('staffName', 'Staff name'),
        DocField('phone', 'Phone / WhatsApp'),
        DocField('address', 'Permanent address', multiline: true),
        DocField('position', 'Position'),
        DocField('joining', 'Joining date'),
        DocField('bank', 'Bank account / IFSC'),
        DocField('emergency', 'Emergency contact'),
        DocField('references', 'Two references', multiline: true),
        DocField('documents', 'Documents received (ID, address proof, photos, bank copy, PAN)', multiline: true),
        DocField('items', 'Items handed over (keys, uniform, phone/SIM, tools)', multiline: true),
      ]),
  DocDef('feedback', 'Guest Feedback Form',
      '1–5 ratings across 10 areas + open comments.',
      [
        DocField('guestName', 'Guest name (optional)'),
        DocField('dates', 'Stay dates'),
        DocField('property', 'Property (Darjeeling / Kalimpong)'),
        DocField('room', 'Room'),
        DocField('overall', 'Overall stay (1–5)', numeric: true),
        DocField('roomScore', 'Room & bathroom (1–5)', numeric: true),
        DocField('foodScore', 'Food (1–5)', numeric: true),
        DocField('staffScore', 'Staff (1–5)', numeric: true),
        DocField('valueScore', 'Value for money (1–5)', numeric: true),
        DocField('liked', 'What did you like most?', multiline: true),
        DocField('improve', 'What should we improve first?', multiline: true),
        DocField('stayAgain', 'Would you stay again? (Definitely / Maybe / No)'),
        DocField('recommend', 'Would you recommend us? (Yes / Maybe / No)'),
        DocField('quoteOk', 'May we quote your feedback? (Yes / No)'),
      ]),
  DocDef('cancellation', 'Cancellation / Date-change & Refund Request',
      'Refund calculation with the cancellation slabs.',
      [
        DocField('bookingId', 'Booking ID'),
        DocField('guestName', 'Guest name'),
        DocField('dates', 'Original stay dates'),
        DocField('requestType', 'Request (Full cancellation / Partial / Date change / Early check-out)'),
        DocField('reason', 'Reason', multiline: true),
        DocField('totalPaid', 'Total paid so far (₹)', numeric: true),
        DocField('refundPercent', 'Refund % as per slab', numeric: true),
        DocField('refundMethod', 'Refund method (UPI / Bank)'),
        DocField('refundDetails', 'UPI ID / bank account for refund'),
      ]),
  DocDef('complaint', 'Complaint & Incident Log',
      'One entry per case: cause, fix, checklist change.',
      [
        DocField('logNo', 'Log No.'),
        DocField('date', 'Date & time'),
        DocField('property', 'Property / room'),
        DocField('bookingId', 'Booking ID'),
        DocField('guestName', 'Guest name'),
        DocField('category', 'Category (Room / Food / Water / Power / Service / Safety / Other)'),
        DocField('severity', 'Severity (S1 Critical / S2 Serious / S3 Minor / Near-miss)'),
        DocField('description', 'What happened', multiline: true),
        DocField('action', 'Immediate action taken', multiline: true),
        DocField('compensation', 'Compensation / refund given (₹)', numeric: true),
        DocField('rootCause', 'Root cause', multiline: true),
        DocField('fix', 'Checklist change to prevent a repeat', multiline: true),
      ]),
];

class DocumentsScreen extends StatelessWidget {
  final HomestayStore store;
  const DocumentsScreen({super.key, required this.store});

  @override
  Widget build(BuildContext context) {
    // Content-only: the staff shell provides the one shared
    // HomionAppBar. No second Scaffold/AppBar here — that used to
    // render a second header stacked under the shared one.
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Document Studio', style: headingStyle(size: 20)),
          const SizedBox(height: 8),
          const Text(
            'Fill a form in the app and generate a plain-text summary to '
            'copy, share or print. House details come from Settings — '
            'set them once and they appear on every document. '
            'All rates, times and slabs are placeholders until real '
            'local figures are set.',
          ),
          const SizedBox(height: 8),
          for (final def in docDefs)
            Card(
              child: ListTile(
                leading: const Icon(Icons.description, color: teal),
                title: Text(def.title),
                subtitle: Text(def.subtitle),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => DocFormScreen(store: store, def: def))),
              ),
            ),
          sectionTitle('Generated documents (saved on this device)'),
          if (store.documents.isEmpty)
            const Text('None yet — generate one from a form above.',
                style: TextStyle(color: Colors.grey)),
          for (final d in store.documents)
            Card(
              child: ListTile(
                title: Text('${d['title'] ?? ''}'),
                subtitle: Text('${d['when'] ?? ''}'),
                trailing: const Icon(Icons.copy),
                onTap: () => showSummaryDialog(
                    context, '${d['title']}', '${d['text'] ?? ''}'),
              ),
            ),
          const SizedBox(height: 16),
          HomionFooter(store: store),
        ],
    );
  }
}

class DocFormScreen extends StatefulWidget {
  final HomestayStore store;
  final DocDef def;
  const DocFormScreen({super.key, required this.store, required this.def});

  @override
  State<DocFormScreen> createState() => _DocFormScreenState();
}

class _DocFormScreenState extends State<DocFormScreen> {
  final _controllers = <String, TextEditingController>{};

  @override
  void initState() {
    super.initState();
    for (final f in widget.def.fields) {
      _controllers[f.key] = TextEditingController();
    }
  }

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  String _v(String key) => _controllers[key]?.text.trim() ?? '';
  double _n(String key) => double.tryParse(_v(key)) ?? 0;

  String _header() {
    final s = widget.store.settings;
    return '${s['homestayName']}\n${s['address']}\n'
        '${s['phone']} • ${s['email']}\n'
        'Check-in ${s['checkIn']} • Check-out ${s['checkOut']} • '
        'Quiet hours ${s['quietHours']}\n';
  }

  String _generate() {
    final s = widget.store.settings;
    final b = StringBuffer('${widget.def.title}\n${_header()}\n');
    switch (widget.def.id) {
      case 'confirmation':
        final total = quoteTotal(
          rooms: _n('rooms').round(),
          nights: _n('nights').round(),
          ratePerRoomNight: _n('rate'),
          mealsPerPersonPerDay: 0,
          extraBedTotal: 0,
          taxiTotal: 0,
        ) + _n('meals');
        final withTax = total * (1 + _n('taxPercent') / 100);
        final adv = _n('advancePaid');
        b.writeln('Receipt No.: ${_v('receiptNo')}');
        b.writeln('Booking ID: ${_v('bookingId')}');
        b.writeln('Guest: ${_v('guestName')} — ${_v('property')}');
        b.writeln('Stay: ${_v('dates')}');
        b.writeln('Total payable: ${inr(withTax)} '
            '(${amountInWords(withTax.round())} rupees)');
        b.writeln('Advance received: ${inr(adv)}');
        b.writeln('Balance payable at check-in: ${inr(withTax - adv)}');
        b.writeln(
            'Cancellation slabs (placeholder): 15+ days ${s['cancel15Days']}% refund, '
            '7–14 days ${s['cancel7Days']}%, under 7 days ${s['cancelUnder7Days']}%.');
        break;
      case 'payment':
        final total = _n('totalPayable');
        final paid = _n('paidEarlier') + _n('amount');
        b.writeln('Receipt No.: ${_v('receiptNo')}');
        b.writeln('Booking ID: ${_v('bookingId')}');
        b.writeln('Guest: ${_v('guestName')} — ${_v('dates')}');
        b.writeln('Purpose: ${_v('purpose')}');
        b.writeln('Mode: ${_v('mode')} — Ref: ${_v('txnRef')}');
        b.writeln('Amount received: ${inr(_n('amount'))} '
            '(${amountInWords(_n('amount').round())} rupees)');
        b.writeln('Total payable: ${inr(total)}');
        b.writeln('Paid so far: ${inr(paid)}');
        b.writeln('Balance still payable: ${inr(total - paid)}');
        break;
      case 'offer':
        final gross = salaryGross(
          basic: _n('basic'),
          hra: _n('hra'),
          food: _n('food'),
          travel: _n('travel'),
          mobile: _n('mobile'),
          hill: _n('hill'),
        );
        final net = salaryNet(
            gross: gross, pf: _n('pf'), esi: _n('esi'),
            advanceRecovery: _n('advanceRecovery'));
        b.writeln('Ref: ${_v('refNo')} — To: ${_v('staffName')} '
            '(${_v('phone')})');
        b.writeln('Position: ${_v('position')} — Joining: ${_v('joining')}');
        b.writeln('Probation: ${_v('probation')} months');
        b.writeln('Salary breakup (monthly):');
        b.writeln('  Basic ${inr(_n('basic'))} • HRA ${inr(_n('hra'))} • '
            'Food ${inr(_n('food'))} • Travel ${inr(_n('travel'))} • '
            'Mobile ${inr(_n('mobile'))} • Hill ${inr(_n('hill'))}');
        b.writeln('  GROSS: ${inr(gross)}');
        b.writeln('  Less PF ${inr(_n('pf'))} • ESI ${inr(_n('esi'))} • '
            'Advance recovery ${inr(_n('advanceRecovery'))}');
        b.writeln('  NET TAKE-HOME: ${inr(net)} '
            '(${amountInWords(net.round())} rupees)');
        b.writeln('Terms: see Staff Policy & Code of Conduct (separate '
            'document). PF/ESI applicability to be confirmed with a CA.');
        break;
      case 'cancellation':
        final refund = _n('totalPaid') * _n('refundPercent') / 100;
        b.writeln('Booking ID: ${_v('bookingId')} — Guest: ${_v('guestName')}');
        b.writeln('Original dates: ${_v('dates')}');
        b.writeln('Request: ${_v('requestType')}');
        b.writeln('Reason: ${_v('reason')}');
        b.writeln('Total paid: ${inr(_n('totalPaid'))}');
        b.writeln('Refund ${_n('refundPercent').toStringAsFixed(0)}%: '
            '${inr(refund)} (${amountInWords(refund.round())} rupees)');
        b.writeln('Refund by: ${_v('refundMethod')} — ${_v('refundDetails')}');
        break;
      default:
        for (final f in widget.def.fields) {
          b.writeln('${f.label}: ${_v(f.key)}');
        }
    }
    b.writeln('\n— Generated in the homestay app (local copy). '
        'Replace every [bracket] with real details before first use.');
    return b.toString();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: HomionAppBar(store: widget.store),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(widget.def.title, style: headingStyle(size: 20)),
          const SizedBox(height: 6),
          Text(widget.def.subtitle,
              style: const TextStyle(color: Colors.grey)),
          const SizedBox(height: 12),
          for (final f in widget.def.fields) ...[
            TextField(
              controller: _controllers[f.key],
              keyboardType: f.numeric
                  ? const TextInputType.numberWithOptions(decimal: true)
                  : TextInputType.text,
              maxLines: f.multiline ? 3 : 1,
              decoration: InputDecoration(
                labelText: f.label,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
          ],
          FilledButton(
            onPressed: () async {
              final text = _generate();
              await widget.store.addDocument({
                'title': widget.def.title,
                'when': DateTime.now().toIso8601String().substring(0, 10),
                'text': text,
              });
              if (!context.mounted) return;
              showSummaryDialog(context, widget.def.title, text);
            },
            child: const Text('Generate document'),
          ),
          const SizedBox(height: 16),
          HomionFooter(store: widget.store),
        ],
      ),
    );
  }
}
