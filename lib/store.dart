import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Local-only storage. Everything is kept on the device in
/// SharedPreferences as JSON — no backend, no account, no cloud sync.
/// Demo admin PIN is 1234; replace with real auth before production.
class HomestayStore extends ChangeNotifier {
  static const demoAdminPin = '1234';

  SharedPreferences? _prefs;
  bool loaded = false;

  Map<String, dynamic> settings = {
    'homestayName': 'Homion',
    'phone': '[Phone / WhatsApp]',
    'email': '[Email]',
    'address': '[Full address], Darjeeling / Kalimpong, West Bengal',
    'checkIn': '[Check-in time]',
    'checkOut': '[Check-out time]',
    'advancePercent': 50.0,
    'quietHours': '10 pm – 7 am',
    'cancel15Days': 100.0, // % refunded when cancelled 15+ days before
    'cancel7Days': 50.0, // % refunded 7–14 days before
    'cancelUnder7Days': 0.0,
  };

  List<Map<String, dynamic>> enquiries = [];
  List<Map<String, dynamic>> bookings = [];
  List<Map<String, dynamic>> staff = [];
  List<Map<String, dynamic>> guests = [];
  List<Map<String, dynamic>> feedback = [];
  List<Map<String, dynamic>> complaints = [];
  List<Map<String, dynamic>> maintenance = [];
  List<Map<String, dynamic>> documents = [];
  Map<String, bool> dailyChecklist = {};

  /// Guest login session (demo, local only): {'name': ..., 'contact': ...}.
  /// Null when no guest is logged in. Saved on this device only.
  Map<String, dynamic>? guestSession;

  /// Staff login session (demo, local only): 'Owner / Admin', 'Manager'
  /// or 'Helper'. Null when nobody is logged in as staff — then the app
  /// is guest-only and Stays / Finance / Documents / Settings are hidden.
  String? staffRole;

  static const dailyChecklistItems = [
    'Breakfast on time; water tank, geyser, Wi-Fi checked',
    'Today’s arrivals and departures confirmed on WhatsApp',
    'Turnover rooms: linen stripped, bathroom disinfected, bed remade',
    'Hot water, lights and heater tested in every ready room',
    'Room-ready photo sent to owner',
    'Dinner service done; next-day meal plan noted',
    'Cash / UPI entries recorded; guest register updated',
    'Doors secured at night',
  ];

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    settings = {...settings, ..._readMap('settings')};
    enquiries = _readList('enquiries');
    bookings = _readList('bookings');
    staff = _readList('staff');
    guests = _readList('guests');
    feedback = _readList('feedback');
    complaints = _readList('complaints');
    maintenance = _readList('maintenance');
    documents = _readList('documents');
    final gs = _readMap('guestSession');
    if (gs.isNotEmpty) guestSession = gs;
    final sr = _prefs?.getString('staffRole');
    if (sr != null && sr.isNotEmpty) staffRole = sr;
    final cl = _readMap('checklist');
    dailyChecklist = {
      for (final item in dailyChecklistItems) item: cl[item] == true,
    };
    if (staff.isEmpty) {
      staff = [
        {
          'name': '[Resident host name]',
          'role': 'Resident host / caretaker-cook',
          'phone': '',
          'joining': '',
          'status': 'To hire',
          'notes': 'Lives on site (owner/family in Route A).',
        },
        {
          'name': '[Part-time helper name]',
          'role': 'Cleaner / laundry help (turnover days)',
          'phone': '',
          'joining': '',
          'status': 'To hire',
          'notes': 'Per-day / per-turnover payment, local hire.',
        },
      ];
    }
    loaded = true;
    notifyListeners();
  }

  Map<String, dynamic> _readMap(String key) {
    final raw = _prefs?.getString(key);
    if (raw == null) return {};
    try {
      final decoded = jsonDecode(raw);
      return decoded is Map<String, dynamic> ? decoded : {};
    } catch (_) {
      return {};
    }
  }

  List<Map<String, dynamic>> _readList(String key) {
    final raw = _prefs?.getString(key);
    if (raw == null) return [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        return decoded
            .whereType<Map>()
            .map((e) => Map<String, dynamic>.from(e))
            .toList();
      }
    } catch (_) {}
    return [];
  }

  Future<void> _save(String key, Object value) async {
    await _prefs?.setString(key, jsonEncode(value));
  }

  Future<void> updateSetting(String key, dynamic value) async {
    settings[key] = value;
    await _save('settings', settings);
    notifyListeners();
  }

  Future<void> _saveList(String key, List<Map<String, dynamic>> list) async {
    await _save(key, list);
    notifyListeners();
  }

  Future<void> loginGuest({required String name, required String contact}) async {
    guestSession = {
      'name': name,
      'contact': contact,
      'when': DateTime.now().toIso8601String(),
    };
    await _save('guestSession', guestSession!);
    notifyListeners();
  }

  Future<void> loginStaff(String role) async {
    staffRole = role;
    await _save('staffRole', role);
    notifyListeners();
  }

  Future<void> logoutStaff() async {
    staffRole = null;
    await _prefs?.remove('staffRole');
    notifyListeners();
  }

  Future<void> logoutGuest() async {
    guestSession = null;
    await _prefs?.remove('guestSession');
    notifyListeners();
  }

  Future<void> addEnquiry(Map<String, dynamic> e) async {
    enquiries.insert(0, e);
    await _saveList('enquiries', enquiries);
  }

  Future<void> addBooking(Map<String, dynamic> b) async {
    bookings.insert(0, b);
    await _saveList('bookings', bookings);
  }

  Future<void> addGuest(Map<String, dynamic> g) async {
    guests.insert(0, g);
    await _saveList('guests', guests);
  }

  Future<void> addFeedback(Map<String, dynamic> f) async {
    feedback.insert(0, f);
    await _saveList('feedback', feedback);
  }

  Future<void> addComplaint(Map<String, dynamic> c) async {
    complaints.insert(0, c);
    await _saveList('complaints', complaints);
  }

  Future<void> addMaintenance(Map<String, dynamic> m) async {
    maintenance.insert(0, m);
    await _saveList('maintenance', maintenance);
  }

  Future<void> addDocument(Map<String, dynamic> d) async {
    documents.insert(0, d);
    await _saveList('documents', documents);
  }

  Future<void> addStaff(Map<String, dynamic> s) async {
    staff.add(s);
    await _saveList('staff', staff);
  }

  Future<void> updateStaff(int i, Map<String, dynamic> s) async {
    staff[i] = s;
    await _saveList('staff', staff);
  }

  Future<void> removeStaff(int i) async {
    staff.removeAt(i);
    await _saveList('staff', staff);
  }

  Future<void> setChecklist(String item, bool value) async {
    dailyChecklist[item] = value;
    await _save('checklist', dailyChecklist);
    notifyListeners();
  }

  Future<void> updateBookingStatus(int i, String status) async {
    bookings[i]['status'] = status;
    await _saveList('bookings', bookings);
  }

  double get advancePercent =>
      (settings['advancePercent'] as num?)?.toDouble() ?? 50;
}
