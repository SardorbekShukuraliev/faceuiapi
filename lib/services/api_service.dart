import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/person_model.dart';

class ApiService {
  static const String baseUrl = 'http://10.20.1.147:8000/api';

  // Получение всех persons
  static Future<List<Person>> getPersons({String? listType}) async {
    try {
      final url = listType != null
          ? '$baseUrl/persons/?list_type=$listType'
          : '$baseUrl/persons/';

      print('Fetching persons from: $url');
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final persons = (data['persons'] as List)
            .map((person) => Person.fromJson(person))
            .toList();
        print('Fetched ${persons.length} persons');
        return persons;
      } else {
        throw Exception('Failed to load persons: ${response.statusCode}');
      }
    } catch (e) {
      print('API Error in getPersons: $e');
      throw Exception('API Error: $e');
    }
  }

  // Добавление person
  static Future<Map<String, dynamic>> addPerson({
    required File imageFile,
    required String personId,
    required String name,
    required String listType,
  }) async {
    try {
      var request = http.MultipartRequest('POST', Uri.parse('$baseUrl/add-person/'));

      // Добавляем файл
      request.files.add(await http.MultipartFile.fromPath('image', imageFile.path));

      // Добавляем поля
      request.fields['person_id'] = personId;
      request.fields['name'] = name;
      request.fields['list_type'] = listType;

      print('Adding person: $name, ID: $personId, List: $listType');

      var response = await request.send();
      var responseData = await response.stream.bytesToString();

      print('Add person response: ${response.statusCode} - $responseData');

      if (response.statusCode == 200) {
        return json.decode(responseData);
      } else {
        final errorData = json.decode(responseData);
        throw Exception(errorData['error'] ?? 'Failed to add person: ${response.statusCode}');
      }
    } catch (e) {
      print('API Error in addPerson: $e');
      throw Exception('API Error: $e');
    }
  }

  // Обновление person
  static Future<Map<String, dynamic>> updatePerson(Person person) async {
    try {
      final url = '$baseUrl/persons/${person.id}/';
      print('Updating person at: $url');

      final response = await http.put(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'name': person.name,
          'list_type': person.listType,
          'is_active': person.isActive,
        }),
      );

      print('Update response: ${response.statusCode} - ${response.body}');

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to update person: ${response.statusCode}');
      }
    } catch (e) {
      print('API Error in updatePerson: $e');
      throw Exception('API Error: $e');
    }
  }

  // Удаление person - ИСПРАВЛЕННЫЙ URL
  static Future<void> deletePerson(String personId) async {
    try {
      // Используем правильный URL с /delete/ в конце
      final url = '$baseUrl/persons/$personId/delete/';
      print('Deleting person at: $url');

      final response = await http.delete(Uri.parse(url));

      print('Delete response: ${response.statusCode} - ${response.body}');

      if (response.statusCode == 200) {
        return;
      } else {
        final errorData = json.decode(response.body);
        throw Exception(errorData['error'] ?? 'Failed to delete person: ${response.statusCode}');
      }
    } catch (e) {
      print('API Error in deletePerson: $e');
      throw Exception('API Error: $e');
    }
  }

  static Future<Map<String, dynamic>> updatePersonImage(String personId, File imageFile) async {
    try {
      var request = http.MultipartRequest('POST', Uri.parse('$baseUrl/persons/$personId/update-image/'));
      request.files.add(await http.MultipartFile.fromPath('image', imageFile.path));

      print('Updating image for person: $personId');

      var response = await request.send();
      var responseData = await response.stream.bytesToString();

      print('Update image response: ${response.statusCode} - $responseData');

      if (response.statusCode == 200) {
        return json.decode(responseData);
      } else {
        final errorData = json.decode(responseData);
        throw Exception(errorData['error'] ?? 'Failed to update person image: ${response.statusCode}');
      }
    } catch (e) {
      print('API Error in updatePersonImage: $e');
      throw Exception('API Error: $e');
    }
  }
  // После получения результатов от API
  void _sendToESP32(bool accessGranted, String? personName, String? personId) async {
    try {
      final response = await http.post(
        Uri.parse('http://10.40.6.224/update'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'status': accessGranted ? 'granted' : 'denied',
          'person_name': personName,
          'person_id': personId,
          'timestamp': DateTime.now().toIso8601String(),
        }),
      );

      if (response.statusCode == 200) {
        print('Status sent to ESP32');
      } else {
        print('Failed to send status to ESP32');
      }
    } catch (e) {
      print('Error sending to ESP32: $e');
    }
  }
}