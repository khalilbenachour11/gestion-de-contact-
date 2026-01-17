import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/user_model.dart';
import '../models/contact.dart';

class ApiService {
  // CONFIGURATION
  static const String baseUrl = 'http://10.0.2.2:8000'; // Android Emulator

  // ============ AUTH ENDPOINTS ============
  static Future<UserModel?> register({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/register'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'name': name,
          'email': email,
          'phone': phone,
          'password': password,
        }),
      );

      print('Register response status: ${response.statusCode}');
      print('Register response body: ${response.body}');

      if (response.statusCode == 201) {
        final data = json.decode(response.body);
        return UserModel(
          id: data['id'],
          name: data['name'],
          email: data['email'],
          phone: data['phone'],
        );
      } else if (response.statusCode == 400) {
        final errorData = json.decode(response.body);
        throw Exception(errorData['detail'] ?? 'Registration failed');
      } else {
        throw Exception('Registration failed with status ${response.statusCode}');
      }
    } catch (e) {
      print('Register error: $e');
      return null;
    }
  }

  static Future<UserModel?> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/login'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'email': email,
          'password': password,
        }),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return UserModel(
          id: data['id'],
          name: data['name'],
          email: data['email'],
          phone: data['phone'],
        );
      } else {
        return null;
      }
    } catch (e) {
      print('Login error: $e');
      return null;
    }
  }

  // ============ CONTACT ENDPOINTS ============
  static Future<List<Contact>> getContacts(int userId) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/contacts/$userId'));
      if (response.statusCode == 200) {
        List<dynamic> data = json.decode(response.body);
        return data.map((json) => Contact.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load contacts');
      }
    } catch (e) {
      print('Get contacts error: $e');
      return [];
    }
  }

  static Future<Contact?> addContact(Contact contact) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/contacts'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(contact.toJson()),
      );

      if (response.statusCode == 201) {
        return Contact.fromJson(json.decode(response.body));
      } else {
        throw Exception('Failed to add contact');
      }
    } catch (e) {
      print('Add contact error: $e');
      return null;
    }
  }

  static Future<Contact?> updateContact(Contact contact) async {
    if (contact.id == null) return null;
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/contacts/${contact.id}'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(contact.toJson()),
      );
      if (response.statusCode == 200) {
        return Contact.fromJson(json.decode(response.body));
      } else {
        throw Exception('Failed to update contact');
      }
    } catch (e) {
      print('Update contact error: $e');
      return null;
    }
  }

  static Future<bool> deleteContact(int contactId) async {
    try {
      final response = await http.delete(Uri.parse('$baseUrl/contacts/$contactId'));
      return response.statusCode == 200;
    } catch (e) {
      print('Delete contact error: $e');
      return false;
    }
  }

  // ============ DEBUG ============
  static Future<void> debugUsers() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/debug/users'));
      if (response.statusCode == 200) {
        print('=== USERS FROM API ===');
        print(response.body);
      }
    } catch (e) {
      print('Debug users error: $e');
    }
  }

  static Future<void> debugContacts() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/debug/contacts'));
      if (response.statusCode == 200) {
        print('=== CONTACTS FROM API ===');
        print(response.body);
      }
    } catch (e) {
      print('Debug contacts error: $e');
    }
  }
}
