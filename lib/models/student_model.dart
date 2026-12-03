class StudentModel {

  // Firestore document id. Null for students that only live in the local list.
  final String? docId;
  final int id;
  final String name;
  final String department;
  final double cgpa;

  StudentModel({
    this.docId,
    required this.id,
    required this.name,
    required this.department,
    required this.cgpa,
  });

  // Firestore stores numbers as int or double, so read them as num and convert.
  factory StudentModel.fromJson(Map<String, dynamic> json, {String? docId}) {
    return StudentModel(
      docId: docId,
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name'] as String? ?? '',
      department: json['department'] as String? ?? '',
      cgpa: (json['cgpa'] as num?)?.toDouble() ?? 0.0,
    );
  }

  // docId is not saved inside the document; it is the document's own id.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'department': department,
      'cgpa': cgpa,
    };
  }

  StudentModel copyWith({
    String? docId,
    int? id,
    String? name,
    String? department,
    double? cgpa,
  }) {
    return StudentModel(
      docId: docId ?? this.docId,
      id: id ?? this.id,
      name: name ?? this.name,
      department: department ?? this.department,
      cgpa: cgpa ?? this.cgpa,
    );
  }

  @override
  String toString() {
    return "ID: $id , name: $name, dis: $department , CGPA: $cgpa ";
  }
}
