import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/contact.dart';
import '../models/app_user.dart';

class DataService {
  static const String _contactsKey        = 'whatsapp_contacts';
  static const String _homeAddressKey     = 'home_address_text';
  static const String _homeLatKey         = 'home_address_lat';
  static const String _homeLngKey         = 'home_address_lng';
  static const String _usersKey           = 'app_users';
  static const String _loggedInUserKey    = 'logged_in_user_id';

  static final DataService _instance = DataService._internal();
  factory DataService() => _instance;
  DataService._internal();

  // ─────────────────────────────────────────────
  //  CONTACT CRUD
  // ─────────────────────────────────────────────

  Future<List<Contact>> getContacts() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_contactsKey) ?? [];
    return raw
        .map((e) => Contact.fromMap(jsonDecode(e) as Map<String, dynamic>))
        .toList();
  }

  Future<void> addContact(Contact contact) async {
    final list = await getContacts();
    list.add(contact);
    await _saveContacts(list);
  }

  Future<void> updateContact(Contact updated) async {
    final list = await getContacts();
    final i = list.indexWhere((c) => c.id == updated.id);
    if (i != -1) { list[i] = updated; await _saveContacts(list); }
  }

  Future<void> deleteContact(String id) async {
    final list = await getContacts();
    list.removeWhere((c) => c.id == id);
    await _saveContacts(list);
  }

  Future<void> _saveContacts(List<Contact> list) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_contactsKey, list.map((c) => jsonEncode(c.toMap())).toList());
  }

  // ─────────────────────────────────────────────
  //  SHARED HOME ADDRESS CRUD  (used by Grab & Google)
  // ─────────────────────────────────────────────

  Future<String> getHomeAddress() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_homeAddressKey) ?? '';
  }

  Future<double?> getHomeLat() async {
    final prefs = await SharedPreferences.getInstance();
    final v = prefs.getString(_homeLatKey);
    return v != null ? double.tryParse(v) : null;
  }

  Future<double?> getHomeLng() async {
    final prefs = await SharedPreferences.getInstance();
    final v = prefs.getString(_homeLngKey);
    return v != null ? double.tryParse(v) : null;
  }

  Future<void> saveHomeAddress(String address, double lat, double lng) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_homeAddressKey, address);
    await prefs.setString(_homeLatKey, lat.toString());
    await prefs.setString(_homeLngKey, lng.toString());
  }

  Future<void> deleteHomeAddress() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_homeAddressKey);
    await prefs.remove(_homeLatKey);
    await prefs.remove(_homeLngKey);
  }

  // ─────────────────────────────────────────────
  //  AUTH / USER CRUD
  // ─────────────────────────────────────────────

  String _hashPassword(String password) {
    int hash = 0;
    for (final ch in password.codeUnits) {
      hash = (hash * 31 + ch) & 0x7FFFFFFF;
    }
    return hash.toRadixString(16);
  }

  Future<List<AppUser>> _getUsers() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_usersKey) ?? [];
    return raw
        .map((e) => AppUser.fromMap(jsonDecode(e) as Map<String, dynamic>))
        .toList();
  }

  Future<void> _saveUsers(List<AppUser> users) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
        _usersKey, users.map((u) => jsonEncode(u.toMap())).toList());
  }

  Future<String?> registerUser({
    required String fullName,
    required String email,
    required String password,
  }) async {
    final users = await _getUsers();
    if (users.any((u) => u.email.toLowerCase() == email.toLowerCase().trim())) {
      return 'An account with this email already exists.';
    }
    users.add(AppUser(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      fullName: fullName,
      email: email.toLowerCase().trim(),
      passwordHash: _hashPassword(password),
    ));
    await _saveUsers(users);
    return null;
  }

  Future<String?> loginUser({required String email, required String password}) async {
    final users = await _getUsers();
    AppUser? found;
    for (final u in users) {
      if (u.email.toLowerCase() == email.toLowerCase().trim()) { found = u; break; }
    }
    if (found == null) return 'No account found with this email.';
    if (found.passwordHash != _hashPassword(password)) return 'Incorrect password. Please try again.';
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_loggedInUserKey, found.id);
    return null;
  }

  Future<AppUser?> getLoggedInUser() async {
    final prefs = await SharedPreferences.getInstance();
    final id = prefs.getString(_loggedInUserKey);
    if (id == null || id.isEmpty) return null;
    final users = await _getUsers();
    for (final u in users) { if (u.id == id) return u; }
    return null;
  }

  Future<void> logoutUser() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_loggedInUserKey);
  }

  Future<String?> resetPassword({required String email, required String newPassword}) async {
    final users = await _getUsers();
    int index = -1;
    for (int i = 0; i < users.length; i++) {
      if (users[i].email.toLowerCase() == email.toLowerCase().trim()) { index = i; break; }
    }
    if (index == -1) return 'No account found with this email.';
    users[index] = users[index].copyWith(passwordHash: _hashPassword(newPassword));
    await _saveUsers(users);
    return null;
  }
}
