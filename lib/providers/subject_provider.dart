import 'package:attendance/models/subject.dart';
import 'package:attendance/utils/database_helper.dart';
import 'package:flutter/foundation.dart';

class SubjectProvider with ChangeNotifier {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  List<Subject> _subjects = [];
  bool _isLoading = false;

  List<Subject> get subjects => _subjects;
  bool get isLoading => _isLoading;

  SubjectProvider() {
    fetchSubjects();
  }

  Future<void> fetchSubjects() async {
    _isLoading = true;
    notifyListeners();

    try {
      _subjects = await _dbHelper.getSubjects();
    } catch (e) {
      debugPrint('Error fetching subjects: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addSubject(Subject subject) async {
    try {
      final id = await _dbHelper.insertSubject(subject);
      final newSubject = subject.copyWith(id: id);
      _subjects.add(newSubject);
      notifyListeners();
    } catch (e) {
      debugPrint('Error adding subject: $e');
      rethrow;
    }
  }

  Future<void> updateSubject(Subject subject) async {
    try {
      await _dbHelper.updateSubject(subject);
      final index = _subjects.indexWhere((s) => s.id == subject.id);
      if (index != -1) {
        _subjects[index] = subject;
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error updating subject: $e');
      rethrow;
    }
  }

  Future<void> deleteSubject(int id) async {
    try {
      await _dbHelper.deleteSubject(id);
      _subjects.removeWhere((subject) => subject.id == id);
      notifyListeners();
    } catch (e) {
      debugPrint('Error deleting subject: $e');
      rethrow;
    }
  }

  Future<Subject?> getSubject(int id) async {
    try {
      return await _dbHelper.getSubject(id);
    } catch (e) {
      debugPrint('Error getting subject: $e');
      return null;
    }
  }

  Future<void> refreshSubjects() async {
    await fetchSubjects();
  }
}
