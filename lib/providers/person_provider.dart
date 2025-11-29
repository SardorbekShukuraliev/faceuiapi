import 'dart:io';

import 'package:flutter/foundation.dart';
import '../models/person_model.dart';
import '../services/api_service.dart';

class PersonProvider with ChangeNotifier {
  List<Person> _whiteList = [];
  List<Person> _blackList = [];
  List<Person> _oldList = [];
  bool _isLoading = false;
  String? _error;

  List<Person> get whiteList => _whiteList;
  List<Person> get blackList => _blackList;
  List<Person> get oldList => _oldList;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Загрузка всех списков
  Future<void> loadAllPersons() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _whiteList = await ApiService.getPersons(listType: 'white');
      _blackList = await ApiService.getPersons(listType: 'black');
      _oldList = await ApiService.getPersons(listType: 'old');

      print('Loaded: ${_whiteList.length} white, ${_blackList.length} black, ${_oldList.length} old');
    } catch (e) {
      _error = e.toString();
      print('Error loading persons: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Добавление person
  Future<void> addPerson({
    required String personId,
    required String name,
    required String listType,
    required dynamic imageFile,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await ApiService.addPerson(
        imageFile: imageFile,
        personId: personId,
        name: name,
        listType: listType,
      );

      await loadAllPersons(); // Перезагружаем списки
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  // Обновление person
  Future<void> updatePerson(Person person) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await ApiService.updatePerson(person);
      await loadAllPersons(); // Перезагружаем списки
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  // Перемещение между списками
  Future<void> updatePersonListType(Person person, String newListType) async {
    final updatedPerson = person.copyWith(listType: newListType);
    await updatePerson(updatedPerson);
  }

  // Удаление person
  Future<void> deletePerson(Person person) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await ApiService.deletePerson(person.id);
      await loadAllPersons(); // Перезагружаем списки
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  // Поиск person по ID
  Person? findPersonById(String id) {
    final allPersons = [..._whiteList, ..._blackList, ..._oldList];
    return allPersons.firstWhere((person) => person.id == id);
  }
  Future<void> updatePersonImage(Person person, File imageFile) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await ApiService.updatePersonImage(person.id, imageFile);

      // Обновляем URL фото в объекте person
      final updatedImageUrl = response['image_url'];
      final updatedPerson = person.copyWith(imageUrl: updatedImageUrl);

      // Обновляем списки
      await loadAllPersons();

    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}