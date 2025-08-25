class Subject {
  final int? id;
  final String name;
  final String code;
  final int totalClasses;
  final int attendedClasses;

  Subject({
    this.id,
    required this.name,
    required this.code,
    this.totalClasses = 0,
    this.attendedClasses = 0,
  });

  double get attendancePercentage {
    if (totalClasses == 0) return 0.0;
    return (attendedClasses / totalClasses) * 100;
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'code': code,
      'totalClasses': totalClasses,
      'attendedClasses': attendedClasses,
    };
  }

  factory Subject.fromMap(Map<String, dynamic> map) {
    return Subject(
      id: map['id'],
      name: map['name'],
      code: map['code'],
      totalClasses: map['totalClasses'],
      attendedClasses: map['attendedClasses'],
    );
  }

  Subject copyWith({
    int? id,
    String? name,
    String? code,
    int? totalClasses,
    int? attendedClasses,
  }) {
    return Subject(
      id: id ?? this.id,
      name: name ?? this.name,
      code: code ?? this.code,
      totalClasses: totalClasses ?? this.totalClasses,
      attendedClasses: attendedClasses ?? this.attendedClasses,
    );
  }
}
