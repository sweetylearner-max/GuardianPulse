import 'package:flutter/foundation.dart';
import '../data/db/guardian_database.dart';
import '../data/prefs/guardian_prefs.dart';
import '../service/guardian_service.dart';

class GuardianViewModel extends ChangeNotifier {
  final GuardianDatabase _db = GuardianDatabase.instance;
  final GuardianPrefs _prefs = GuardianPrefs.instance;

  List<ContactEntity>  _contacts  = [];
  List<IncidentEntity> _incidents = [];
  bool   _isActive = false;
  String _safeWord = 'help me';

  List<ContactEntity>  get contacts  => _contacts;
  List<IncidentEntity> get incidents => _incidents;
  bool                 get isActive  => _isActive;
  String               get safeWord  => _safeWord;

  GuardianViewModel() {
    _loadAll();
  }

  Future<void> _loadAll() async {
    _isActive = _prefs.isActive;
    _safeWord = _prefs.safeWord;
    await _loadContacts();
    await _loadIncidents();
    if (_isActive) {
      await GuardianService.instance.start();
    }
  }

  Future<void> _loadContacts() async {
    _contacts = await _db.getAllContacts();
    notifyListeners();
  }

  Future<void> _loadIncidents() async {
    _incidents = await _db.getAllIncidents();
    notifyListeners();
  }

  Future<void> toggleActive() async {
    _isActive = !_isActive;
    await _prefs.setActive(_isActive);
    if (_isActive) {
      await GuardianService.instance.start();
    } else {
      GuardianService.instance.stop();
    }
    notifyListeners();
  }

  Future<void> activateCovert() async {
    await GuardianService.instance.activateCovert();
    await _loadIncidents();
  }

  Future<void> addContact(String name, String phone) async {
    await _db.insertContact(ContactEntity(name: name, phone: phone));
    await _loadContacts();
  }

  Future<void> deleteContact(ContactEntity contact) async {
    await _db.deleteContact(contact.id!);
    await _loadContacts();
  }

  Future<void> setSafeWord(String word) async {
    _safeWord = word;
    await _prefs.setSafeWord(word);
    notifyListeners();
  }

  Future<void> refreshIncidents() => _loadIncidents();
}
