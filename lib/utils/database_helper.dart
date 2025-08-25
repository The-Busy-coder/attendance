import 'package:attendance/models/attendance_record.dart';
import 'package:attendance/models/subject.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'attendance_tracker.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDatabase,
    );
  }

  Future<void> _createDatabase(Database db, int version) async {
    await db.execute('''
      CREATE TABLE subjects(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        code TEXT NOT NULL,
        totalClasses INTEGER DEFAULT 0,
        attendedClasses INTEGER DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE attendance_records(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        subjectId INTEGER NOT NULL,
        date TEXT NOT NULL,
        isPresent INTEGER NOT NULL,
        FOREIGN KEY (subjectId) REFERENCES subjects (id) ON DELETE CASCADE
      )
    ''');
  }

  // Subject CRUD operations
  Future<int> insertSubject(Subject subject) async {
    final db = await database;
    return await db.insert('subjects', subject.toMap());
  }

  Future<List<Subject>> getSubjects() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('subjects');
    return List.generate(maps.length, (i) => Subject.fromMap(maps[i]));
  }

  Future<Subject?> getSubject(int id) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'subjects',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) {
      return Subject.fromMap(maps.first);
    }
    return null;
  }

  Future<int> updateSubject(Subject subject) async {
    final db = await database;
    return await db.update(
      'subjects',
      subject.toMap(),
      where: 'id = ?',
      whereArgs: [subject.id],
    );
  }

  Future<int> deleteSubject(int id) async {
    final db = await database;
    // Delete attendance records first
    await db.delete(
      'attendance_records',
      where: 'subjectId = ?',
      whereArgs: [id],
    );
    // Then delete the subject
    return await db.delete(
      'subjects',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Attendance CRUD operations
  Future<int> insertAttendanceRecord(AttendanceRecord record) async {
    final db = await database;

    // First check if there's already a record for this subject on this date
    final existing = await db.query(
      'attendance_records',
      where: 'subjectId = ? AND date = ?',
      whereArgs: [record.subjectId, record.date.toIso8601String()],
    );

    if (existing.isNotEmpty) {
      // Update instead of insert
      return await db.update(
        'attendance_records',
        record.toMap(),
        where: 'id = ?',
        whereArgs: [existing.first['id']],
      );
    }

    // Insert new record
    final recordId = await db.insert('attendance_records', record.toMap());

    // Update subject's attendance stats
    final subject = await getSubject(record.subjectId);
    if (subject != null) {
      final newSubject = subject.copyWith(
        totalClasses: subject.totalClasses + 1,
        attendedClasses: subject.attendedClasses + (record.isPresent ? 1 : 0),
      );
      await updateSubject(newSubject);
    }

    return recordId;
  }

  Future<List<AttendanceRecord>> getAttendanceRecordsForSubject(
      int subjectId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'attendance_records',
      where: 'subjectId = ?',
      whereArgs: [subjectId],
      orderBy: 'date DESC',
    );
    return List.generate(maps.length, (i) => AttendanceRecord.fromMap(maps[i]));
  }

  Future<Map<DateTime, bool>> getAttendanceMapForSubject(int subjectId) async {
    final records = await getAttendanceRecordsForSubject(subjectId);
    return {for (var record in records) record.date: record.isPresent};
  }

  Future<int> updateAttendanceRecord(AttendanceRecord record) async {
    final db = await database;

    // Get the old record to check if presence status changed
    final List<Map<String, dynamic>> oldRecords = await db.query(
      'attendance_records',
      where: 'id = ?',
      whereArgs: [record.id],
    );

    if (oldRecords.isNotEmpty) {
      final oldRecord = AttendanceRecord.fromMap(oldRecords.first);

      // Update the record
      final result = await db.update(
        'attendance_records',
        record.toMap(),
        where: 'id = ?',
        whereArgs: [record.id],
      );

      // Only update subject stats if presence status changed
      if (oldRecord.isPresent != record.isPresent) {
        final subject = await getSubject(record.subjectId);
        if (subject != null) {
          final newAttendedClasses =
              subject.attendedClasses + (record.isPresent ? 1 : -1);

          final newSubject = subject.copyWith(
            attendedClasses: newAttendedClasses,
          );
          await updateSubject(newSubject);
        }
      }

      return result;
    }

    return 0;
  }

  Future<int> deleteAttendanceRecord(int id) async {
    final db = await database;

    // Get the record before deleting
    final List<Map<String, dynamic>> records = await db.query(
      'attendance_records',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (records.isNotEmpty) {
      final record = AttendanceRecord.fromMap(records.first);

      // Delete the record
      final result = await db.delete(
        'attendance_records',
        where: 'id = ?',
        whereArgs: [id],
      );

      // Update subject stats
      final subject = await getSubject(record.subjectId);
      if (subject != null) {
        final newSubject = subject.copyWith(
          totalClasses: subject.totalClasses - 1,
          attendedClasses: subject.attendedClasses - (record.isPresent ? 1 : 0),
        );
        await updateSubject(newSubject);
      }

      return result;
    }

    return 0;
  }
}
