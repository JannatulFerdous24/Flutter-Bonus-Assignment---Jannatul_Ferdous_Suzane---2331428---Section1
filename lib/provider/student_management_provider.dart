import 'package:aut_cse464_class_project/models/student_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class StudentManagementProvider with ChangeNotifier {

  // ---------------------- Local list
  List<StudentModel> studentList = [];

  void addStudent({required StudentModel student}){
    studentList.add(student);
    notifyListeners();
    print("----------------------------");
    print(student);
    print(studentList.length);
    print("----------------------------");
  }

  void printStudentList(){
    print(studentList);

  }

  // ---------------------- Firebase (Firestore "students" collection)
  final CollectionReference<Map<String, dynamic>> studentsCollection =
      FirebaseFirestore.instance.collection('students');

  Future<void> addStudentToFirebase({required StudentModel student}) async {
    await studentsCollection.add(student.toJson());
  }

  // Emits the full list again every time anything in the collection changes.
  Stream<List<StudentModel>> getStudentsStream() {
    return studentsCollection.snapshots().map(
      (snapshot) => snapshot.docs
          .map((doc) => StudentModel.fromJson(doc.data(), docId: doc.id))
          .toList(),
    );
  }

  Future<void> updateStudentInFirebase({required StudentModel student}) async {
    if (student.docId == null) {
      throw ArgumentError("Cannot update a student without a docId");
    }
    await studentsCollection.doc(student.docId).update(student.toJson());
  }

  Future<void> deleteStudentFromFirebase({required String docId}) async {
    await studentsCollection.doc(docId).delete();
  }
}
