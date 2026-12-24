import 'package:flutter/material.dart';

import 'calculators.dart';
import 'main.dart';
import 'store.dart';

/// Hidden admin area. NOT in the guest navigation — reached only from
/// Settings → Staff login, with a local demo PIN (1234).
/// Replace with real auth before production.
class AdminLoginScreen extends StatefulWidget {
  final HomestayStore store;
  const AdminLoginScreen({super.key, required this.store});

  @override
  State<AdminLoginScreen> createState() => _AdminLoginScreenState();
}

/// Demo staff accounts (local only, for now). The role comes from the
/// account used — Owner / Admin has full access, Manager has
/// operations + guests (no finance settings), Helper has daily
/// checklists only. All use PIN 1234. Replace with real auth before
/// production; never ship these accounts.
const demoStaffAccounts = {
  'owner@homestay.demo': 'Owner / Admin',
  'manager@homestay.demo': 'Manager',
  'helper@homestay.demo': 'Helper',
};

class _AdminLoginScreenState extends State<AdminLoginScreen> {
  final _pin = TextEditingController();
  final _user = TextEditingController();
  String _role = 'Owner / Admin';
  String? _error;

  @override
  void dispose() {
    _pin.dispose();
    _user.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: HomionAppBar(store: widget.store),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text('Staff login', style: headingStyle(size: 20)),
                const SizedBox(height: 8),
                const Text(
                  'Staff only. Guests do not see this area.\n'
                  'Demo accounts (all PIN 1234) — replace with real auth '
                  'before production.',
                  style: TextStyle(color: Colors.grey),
                ),
          const SizedBox(height: 12),
          const Text(
            'DEMO — owner@homestay.demo (Owner / Admin, full access) • '
            'manager@homestay.demo (Manager) • helper@homestay.demo '
            '(Helper, checklists only)',
            style: TextStyle(fontSize: 13),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _user,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              labelText: 'Staff email (demo account)',
              hintText: 'owner@homestay.demo',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _pin,
            keyboardType: TextInputType.number,
            obscureText: true,
            decoration: InputDecoration(
              labelText: 'PIN',
              errorText: _error,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          // Shown for reference only — the account decides the role.
          DropdownButtonFormField<String>(
            value: _role,
            decoration: const InputDecoration(
              labelText: 'Your role',
              border: OutlineInputBorder(),
            ),
            items: const [
              DropdownMenuItem(
                  value: 'Owner / Admin', child: Text('Owner / Admin (Saha)')),
              DropdownMenuItem(
                  value: 'Manager',
                  child: Text('Manager (resident host)')),
              DropdownMenuItem(
                  value: 'Helper', child: Text('Helper (limited)')),
            ],
            onChanged: (v) => setState(() => _role = v ?? 'Owner / Admin'),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () async {
              final user = _user.text.trim().toLowerCase();
              final accountRole = demoStaffAccounts[user];
              if (accountRole == null) {
                setState(() => _error =
                    'Unknown demo account — use one shown above.');
                return;
              }
              if (_pin.text.trim() != HomestayStore.demoAdminPin) {
                setState(() => _error = 'Wrong PIN (demo PIN is 1234).');
                return;
              }
              await widget.store.loginStaff(accountRole);
              if (!context.mounted) return;
              // Back to the root: it rebuilds into the staff shell
              // showing only this role's sections.
              Navigator.of(context).pop();
            },
            child: const Text('Log in'),
          ),
          const SizedBox(height: 12),
          const Text(
            'Roles: Owner / Admin — full access. Manager — operations '
            'and guests, no finance settings. Helper — daily checklists '
            'only.',
          ),
          const SizedBox(height: 8),
        ],
      ),
          ),
          HomionFooter(store: widget.store),
        ],
      ),
    );
  }
}

class AdminScreen extends StatefulWidget {
  final HomestayStore store;
  final String role;
  const AdminScreen({super.key, required this.store, required this.role});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  int _tab = 0;
  final Map<String, String> _roomStatus = {
    'Darjeeling — Room 1': 'Ready',
    'Darjeeling — Room 2': 'Ready',
    'Darjeeling — Room 3': 'Ready',
    'Kalimpong — Room 1': 'Coming soon',
    'Kalimpong — Room 2': 'Coming soon',
    'Kalimpong — Room 3': 'Coming soon',
  };

  bool get _isOwner => widget.role == 'Owner / Admin';
  bool get _isHelper => widget.role == 'Helper';

  @override
  Widget build(BuildContext context) {
    final tabs = _isHelper
        ? ['Operations']
        : ['Operations', 'Employees', 'Guests'];
    final bodies = _isHelper
        ? [_operationsTab()]
        : [_operationsTab(), _employeesTab(), _guestsTab()];
    // The shared header already carries the staff role chip and the
    // staff log-out button, so this screen needs no second app bar.
    return Scaffold(
      appBar: HomionAppBar(store: widget.store),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.amber.shade100,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              'Signed in as ${widget.role}. '
              '${_isHelper ? 'Helper: checklists only.' : _isOwner ? 'Full access.' : 'Operations + guests. No finance settings.'}',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(height: 12),
          SegmentedButton<int>(
            segments: [
              for (var i = 0; i < tabs.length; i++)
                ButtonSegment(value: i, label: Text(tabs[i])),
            ],
            selected: {_tab},
            onSelectionChanged: (s) => setState(() => _tab = s.first),
          ),
          const SizedBox(height: 8),
          bodies[_tab],
          const SizedBox(height: 8),
        ],
      ),
          ),
          HomionFooter(store: widget.store),
        ],
      ),
    );
  }

  // ----- Operations -----
  Widget _operationsTab() {
    final store = widget.store;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        sectionTitle('Room status'),
        for (final e in _roomStatus.entries)
          ListTile(
            title: Text(e.key),
            trailing: DropdownButton<String>(
              value: e.value,
              items: const [
                DropdownMenuItem(value: 'Ready', child: Text('Ready')),
                DropdownMenuItem(value: 'Occupied', child: Text('Occupied')),
                DropdownMenuItem(
                    value: 'Turnover', child: Text('Turnover')),
                DropdownMenuItem(
                    value: 'Out of order', child: Text('Out of order')),
                DropdownMenuItem(
                    value: 'Coming soon', child: Text('Coming soon')),
              ],
              onChanged: (v) =>
                  setState(() => _roomStatus[e.key] = v ?? 'Ready'),
            ),
          ),
        sectionTitle('Daily host checklist'),
        for (final item in HomestayStore.dailyChecklistItems)
          CheckboxListTile(
            title: Text(item),
            value: store.dailyChecklist[item] ?? false,
            onChanged: (v) => store.setChecklist(item, v ?? false),
          ),
        sectionTitle('Enquiries (register-interest)'),
        if (store.enquiries.isEmpty)
          const Text('No enquiries yet.', style: TextStyle(color: Colors.grey)),
        for (final e in store.enquiries)
          Card(
            child: ListTile(
              title: Text('${e['name'] ?? ''} — ${e['property'] ?? ''}'),
              subtitle: Text(
                  '${e['guests'] ?? ''} guests • ${e['dates'] ?? ''} • ${e['phone'] ?? ''}'),
            ),
          ),
        sectionTitle('Bookings'),
        if (store.bookings.isEmpty)
          const Text(
              'No bookings yet — both homes are coming soon.',
              style: TextStyle(color: Colors.grey)),
        for (var i = 0; i < store.bookings.length; i++)
          Card(
            child: ListTile(
              title: Text('${store.bookings[i]['guestName'] ?? ''}'),
              subtitle: Text('${store.bookings[i]['status'] ?? ''}'),
              trailing: PopupMenuButton<String>(
                onSelected: (s) => store.updateBookingStatus(i, s),
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 'Enquiry', child: Text('Enquiry')),
                  PopupMenuItem(value: 'Confirmed', child: Text('Confirmed')),
                  PopupMenuItem(
                      value: 'Checked in', child: Text('Checked in')),
                  PopupMenuItem(
                      value: 'Checked out', child: Text('Checked out')),
                  PopupMenuItem(
                      value: 'Cancelled', child: Text('Cancelled')),
                ],
              ),
            ),
          ),
        sectionTitle('Maintenance'),
        if (store.maintenance.isEmpty)
          const Text('No maintenance entries yet.',
              style: TextStyle(color: Colors.grey)),
        for (final m in store.maintenance)
          Card(
            child: ListTile(
              title: Text('${m['title'] ?? ''}'),
              subtitle: Text('${m['detail'] ?? ''}'),
            ),
          ),
        FilledButton.icon(
          onPressed: () => _addSimple(context, 'Maintenance',
              ['Title', 'Detail'], (v) => store.addMaintenance({
                    'title': v[0],
                    'detail': v[1],
                    'when': DateTime.now().toIso8601String().substring(0, 10),
                  })),
          icon: const Icon(Icons.build),
          label: const Text('Add maintenance entry'),
        ),
        sectionTitle('Complaints'),
        if (store.complaints.isEmpty)
          const Text('No complaints logged — good.',
              style: TextStyle(color: Colors.grey)),
        for (final c in store.complaints)
          Card(
            child: ListTile(
              title: Text('${c['guestName'] ?? ''} — ${c['category'] ?? ''}'),
              subtitle: Text('${c['description'] ?? ''}'),
            ),
          ),
        FilledButton.icon(
          onPressed: () => _addSimple(context, 'Complaint',
              ['Guest name', 'Category', 'Description'], (v) =>
                  store.addComplaint({
                    'guestName': v[0],
                    'category': v[1],
                    'description': v[2],
                  })),
          icon: const Icon(Icons.report_problem),
          label: const Text('Log a complaint'),
        ),
      ],
    );
  }

  // ----- Employees -----
  Widget _employeesTab() {
    final store = widget.store;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        sectionTitle('Staff'),
        for (var i = 0; i < store.staff.length; i++)
          Card(
            child: ListTile(
              title: Text('${store.staff[i]['name'] ?? ''}'),
              subtitle: Text(
                  '${store.staff[i]['role'] ?? ''} • ${store.staff[i]['status'] ?? ''}'),
              trailing: IconButton(
                icon: const Icon(Icons.delete),
                onPressed: _isOwner ? () => store.removeStaff(i) : null,
              ),
            ),
          ),
        FilledButton.icon(
          onPressed: () => _addSimple(context, 'Add staff',
              ['Name', 'Role', 'Phone'], (v) => store.addStaff({
                    'name': v[0],
                    'role': v[1],
                    'phone': v[2],
                    'status': 'Active',
                  })),
          icon: const Icon(Icons.person_add),
          label: const Text('Add staff member'),
        ),
        sectionTitle('Salary quick check'),
        const Text(
          'Use the Staff Offer Letter in Document Studio for the full '
          'breakup. Quick check: gross = basic + HRA + food + travel + '
          'mobile + hill; net = gross − PF − ESI − advance recovery.',
        ),
        const SizedBox(height: 8),
        _salaryChecker(),
        sectionTitle('Joining documents'),
        const Text(
          'Photo ID, address proof, photographs, bank copy, PAN if '
          'available, previous-employer note, signed offer letter + '
          'policy, police verification if locally required. Track '
          'received / pending in the Staff Joining Form.',
        ),
        sectionTitle('Attendance & leave'),
        const Text(
          'Weekly off: one day a week, covered by blocking dates or '
          'part-time help. Paid leave: 12 days a year after probation '
          '(placeholder — confirm locally). Salary date: fixed each '
          'month; never delay salary to cover a slow month — use the '
          'reserve.',
        ),
      ],
    );
  }

  Widget _salaryChecker() {
    final basic = TextEditingController(text: '12000');
    final hra = TextEditingController(text: '2000');
    final food = TextEditingController(text: '1500');
    final pf = TextEditingController(text: '0');
    String result = '';
    return StatefulBuilder(
      builder: (ctx, setS) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Expanded(child: numField('Basic ₹', basic)),
            const SizedBox(width: 8),
            Expanded(child: numField('HRA ₹', hra)),
          ]),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(child: numField('Food ₹', food)),
            const SizedBox(width: 8),
            Expanded(child: numField('PF ₹', pf)),
          ]),
          const SizedBox(height: 8),
          FilledButton(
            onPressed: () {
              final gross = salaryGross(
                basic: double.tryParse(basic.text) ?? 0,
                hra: double.tryParse(hra.text) ?? 0,
                food: double.tryParse(food.text) ?? 0,
              );
              final net = salaryNet(
                  gross: gross, pf: double.tryParse(pf.text) ?? 0);
              setS(() => result =
                  'Gross: ${inr(gross)} • Net take-home: ${inr(net)}');
            },
            child: const Text('Check salary'),
          ),
          if (result.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(result, style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ],
      ),
    );
  }

  // ----- Guests -----
  Widget _guestsTab() {
    final store = widget.store;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        sectionTitle('Guest register'),
        if (store.guests.isEmpty)
          const Text(
              'No guests registered yet. Add a guest at check-in '
              '(ID seen for every adult; foreign guests reported '
              'within 24 hours).',
              style: TextStyle(color: Colors.grey)),
        for (final g in store.guests)
          Card(
            child: ListTile(
              title: Text('${g['name'] ?? ''}'),
              subtitle: Text('${g['property'] ?? ''} • ${g['dates'] ?? ''}'),
            ),
          ),
        FilledButton.icon(
          onPressed: () => _addSimple(context, 'Add guest',
              ['Name', 'Property', 'Stay dates', 'ID type & number'], (v) =>
                  store.addGuest({
                    'name': v[0],
                    'property': v[1],
                    'dates': v[2],
                    'id': v[3],
                  })),
          icon: const Icon(Icons.person_add),
          label: const Text('Add guest to register'),
        ),
        sectionTitle('Feedback received'),
        if (store.feedback.isEmpty)
          const Text('No feedback yet.', style: TextStyle(color: Colors.grey)),
        for (final f in store.feedback)
          Card(
            child: ListTile(
              title: Text('Overall ${f['overall'] ?? ''}/5'),
              subtitle: Text('${f['liked'] ?? ''}'),
            ),
          ),
        sectionTitle('Cancellations & refunds'),
        const Text(
          'Generate a Cancellation / Refund Request in Document Studio. '
          'Slabs (placeholder): 15+ days 100% refund, 7–14 days 50%, '
          'under 7 days 0% — set real slabs in Settings / documents.',
        ),
        const SizedBox(height: 8),
        for (final d in store.documents
            .where((x) => '${x['title'] ?? ''}'.contains('Cancellation')))
          Card(
            child: ListTile(
              title: Text('${d['title'] ?? ''}'),
              subtitle: Text('${d['when'] ?? ''}'),
              onTap: () => showSummaryDialog(
                  context, '${d['title']}', '${d['text'] ?? ''}'),
            ),
          ),
      ],
    );
  }

  Future<void> _addSimple(BuildContext context, String title,
      List<String> labels, void Function(List<String>) onSave) async {
    final controllers = [for (final _ in labels) TextEditingController()];
    final values = await showDialog<List<String>>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < labels.length; i++) ...[
                TextField(
                  controller: controllers[i],
                  decoration: InputDecoration(labelText: labels[i]),
                ),
                const SizedBox(height: 8),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancel')),
          FilledButton(
            onPressed: () => Navigator.of(ctx)
                .pop([for (final c in controllers) c.text.trim()]),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (values != null) onSave(values);
  }
}
