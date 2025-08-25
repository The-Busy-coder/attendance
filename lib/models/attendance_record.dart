class AttendanceRecord {
  final int? id;
  final int subjectId;
  final DateTime date;
  final bool isPresent;

  AttendanceRecord({
    this.id,
    required this.subjectId,
    required this.date,
    required this.isPresent,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'subjectId': subjectId,
      'date': date.toIso8601String(),
      'isPresent': isPresent ? 1 : 0,
    };
  }

  factory AttendanceRecord.fromMap(Map<String, dynamic> map) {
    return AttendanceRecord(
      id: map['id'],
      subjectId: map['subjectId'],
      date: DateTime.parse(map['date']),
      isPresent: map['isPresent'] == 1,
    );
  }

  AttendanceRecord copyWith({
    int? id,
    int? subjectId,
    DateTime? date,
    bool? isPresent,
  }) {
    return AttendanceRecord(
      id: id ?? this.id,
      subjectId: subjectId ?? this.subjectId,
      date: date ?? this.date,
      isPresent: isPresent ?? this.isPresent,
    );
  }
}
