import 'package:flutter/material.dart';
import '../models/contact.dart';
import '../service/api_service.dart';

class ContactProvider extends ChangeNotifier {
  List<Contact> _contacts = [];
  List<Contact> get contacts => _contacts;

  // ================= LOAD =================
  Future<void> loadContacts(int userId) async {
    try {
      _contacts = await ApiService.getContacts(userId);
      notifyListeners();
    } catch (e) {
      debugPrint("LOAD CONTACTS ERROR: $e");
    }
  }

  // ================= ADD =================
  Future<void> addContact(Contact contact) async {
    try {
      final created = await ApiService.addContact(contact);
      if (created != null) {
        _contacts.add(created);
        notifyListeners();
      }
    } catch (e) {
      debugPrint("ADD CONTACT ERROR: $e");
    }
  }

  // ================= UPDATE =================
  Future<void> updateContact(Contact contact) async {
    if (contact.id == null) return;

    try {
      final updated = await ApiService.updateContact(contact);
      if (updated != null) {
        final index = _contacts.indexWhere((c) => c.id == updated.id);
        if (index != -1) {
          _contacts[index] = updated;
          notifyListeners();
        }
      }
    } catch (e) {
      debugPrint("UPDATE CONTACT ERROR: $e");
    }
  }

  // ================= DELETE =================
  Future<void> deleteContact(int contactId) async {
    try {
      final success = await ApiService.deleteContact(contactId);
      if (success) {
        _contacts.removeWhere((c) => c.id == contactId);
        notifyListeners();
      }
    } catch (e) {
      debugPrint("DELETE CONTACT ERROR: $e");
    }
  }

  // ================= CLEAR =================
  void clearContacts() {
    _contacts.clear();
    notifyListeners();
  }
}
