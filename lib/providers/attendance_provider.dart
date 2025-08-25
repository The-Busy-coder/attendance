import 'package:flutter/foundation.dart';
import 'package:attendance/models/attendance_record.dart';
import 'package:attendance/utils/database_helper.dart';

class AttendanceProvider with ChangeNotifier {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  Map<int, List<AttendanceRecord>> _attendanceRecords = {};
  bool _isLoading = false;

  bool get isLoading => _isLoading;

  List<AttendanceRecord> getRecordsForSubject(int subjectId) {
    return _attendanceRecords[subjectId] ?? [];
  }

  Future<void> loadAttendanceForSubject(int subjectId) async {
    _isLoading = true;
    notifyListeners();

    try {
      final records = await _dbHelper.getAttendanceRecordsForSubject(subjectId);
      _attendanceRecords[subjectId] = records;
    } catch (e) {
      debugPrint('Error loading attendance: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> markAttendance(
      int subjectId, DateTime date, bool isPresent) async {
    try {
      final record = AttendanceRecord(
        subjectId: subjectId,
        date: date,
        isPresent: isPresent,
      );

      final id = await _dbHelper.insertAttendanceRecord(record);

      if (_attendanceRecords.containsKey(subjectId)) {
        // Check if we need to update or add
        final existingIndex = _attendanceRecords[subjectId]!.indexWhere((r) =>
            r.date.year == date.year &&
            r.date.month == date.month &&
            r.date.day == date.day);

        if (existingIndex != -1) {
          // Update existing record
          _attendanceRecords[subjectId]![existingIndex] =
              record.copyWith(id: id);
        } else {
          // Add new record
          _attendanceRecords[subjectId]!.add(record.copyWith(id: id));
          // Sort by date (newest first)
          _attendanceRecords[subjectId]!
              .sort((a, b) => b.date.compareTo(a.date));
        }
      } else {
        // Initialize the list if it doesn't exist
        _attendanceRecords[subjectId] = [record.copyWith(id: id)];
      }

      notifyListeners();
    } catch (e) {
      debugPrint('Error marking attendance: $e');
      rethrow;
    }
  }

  Future<void> updateAttendance(AttendanceRecord record) async {
    try {
      await _dbHelper.updateAttendanceRecord(record);

      if (_attendanceRecords.containsKey(record.subjectId)) {
        final index = _attendanceRecords[record.subjectId]!
            .indexWhere((r) => r.id == record.id);

        if (index != -1) {
          _attendanceRecords[record.subjectId]![index] = record;
          notifyListeners();
        }
      }
    } catch (e) {
      debugPrint('Error updating attendance: $e');
      rethrow;
    }
  }

  Future<void> deleteAttendance(int id, int subjectId) async {
    try {
      await _dbHelper.deleteAttendanceRecord(id);

      if (_attendanceRecords.containsKey(subjectId)) {
        _attendanceRecords[subjectId]!.removeWhere((record) => record.id == id);
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error deleting attendance: $e');
      rethrow;
    }
  }

  Future<Map<DateTime, bool>> getAttendanceMapForSubject(int subjectId) async {
    try {
      return await _dbHelper.getAttendanceMapForSubject(subjectId);
    } catch (e) {
      debugPrint('Error getting attendance map: $e');
      return {};
    }
  }

  Future<void> refreshAttendance(int subjectId) async {
    await loadAttendanceForSubject(subjectId);
  }
}
