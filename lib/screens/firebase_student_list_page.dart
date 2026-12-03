import 'package:aut_cse464_class_project/models/student_model.dart';
import 'package:aut_cse464_class_project/provider/student_management_provider.dart';
import 'package:aut_cse464_class_project/widgets/student_card.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class FirebaseStudentListPage extends StatefulWidget {
  const FirebaseStudentListPage({super.key});

  @override
  State<FirebaseStudentListPage> createState() => _FirebaseStudentListPageState();
}

class _FirebaseStudentListPageState extends State<FirebaseStudentListPage> {

  late final StudentManagementProvider studentManagementProvider;
  late final Stream<List<StudentModel>> studentsStream;

  // Swiped-away students are hidden right away, before Firestore confirms the
  // delete. A Dismissible must leave the list as soon as it is dismissed.
  final Set<String> deletingIds = {};

  @override
  void initState() {
    super.initState();
    studentManagementProvider = Provider.of<StudentManagementProvider>(context, listen: false);
    // Create the stream once so rebuilds don't start a new listener each time.
    studentsStream = studentManagementProvider.getStudentsStream();
  }

  void showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> editStudent(StudentModel student) async {
    final StudentModel? updated = await showDialog<StudentModel>(
      context: context,
      builder: (context) => EditStudentDialog(student: student),
    );
    if (updated == null) return; // cancelled

    try {
      await studentManagementProvider.updateStudentInFirebase(student: updated);
      showMessage("Student updated");
    } catch (e) {
      showMessage("Could not update student: $e");
    }
  }

  Future<bool> confirmDelete(StudentModel student) async {
    final bool? result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Delete student?"),
        content: Text("${student.name} will be removed from Firebase."),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text("Cancel"),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text("Delete", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  void deleteStudent(StudentModel student) {
    final String docId = student.docId!;
    setState(() => deletingIds.add(docId));

    studentManagementProvider.deleteStudentFromFirebase(docId: docId).then((_) {
      showMessage("${student.name} deleted");
    }).catchError((Object e) {
      // Put the student back in the list if the delete failed.
      if (mounted) setState(() => deletingIds.remove(docId));
      showMessage("Could not delete student: $e");
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.pink,
        foregroundColor: Colors.white,
        title: Text("Firebase Student List"),
      ),

      body: StreamBuilder<List<StudentModel>>(
        stream: studentsStream,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Text("Something went wrong:\n${snapshot.error}", textAlign: TextAlign.center),
              ),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator(color: Colors.pink));
          }

          final students = (snapshot.data ?? [])
              .where((s) => !deletingIds.contains(s.docId))
              .toList();

          if (students.isEmpty) {
            return Center(child: Text("No students in Firebase yet"));
          }

          return ListView.builder(
            padding: EdgeInsets.all(10),
            itemCount: students.length,
            itemBuilder: (context, index) {
              final student = students[index];
              return Dismissible(
                key: ValueKey(student.docId),
                direction: DismissDirection.endToStart,
                background: Container(
                  alignment: Alignment.centerRight,
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  margin: EdgeInsets.symmetric(vertical: 4),
                  color: Colors.red,
                  child: Icon(Icons.delete, color: Colors.white),
                ),
                confirmDismiss: (_) => confirmDelete(student),
                onDismissed: (_) => deleteStudent(student),
                child: GestureDetector(
                  onTap: () => editStudent(student),
                  child: StudentCard(student: student),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

// Dialog with the student's fields. Pops the edited StudentModel, or null on cancel.
class EditStudentDialog extends StatefulWidget {
  final StudentModel student;

  const EditStudentDialog({super.key, required this.student});

  @override
  State<EditStudentDialog> createState() => _EditStudentDialogState();
}

class _EditStudentDialogState extends State<EditStudentDialog> {

  final formKey = GlobalKey<FormState>();

  late final TextEditingController nameController;
  late final TextEditingController idController;
  late final TextEditingController cgpaController;
  late final TextEditingController disController;

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController(text: widget.student.name);
    idController = TextEditingController(text: widget.student.id.toString());
    cgpaController = TextEditingController(text: widget.student.cgpa.toString());
    disController = TextEditingController(text: widget.student.department);
  }

  @override
  void dispose() {
    nameController.dispose();
    idController.dispose();
    cgpaController.dispose();
    disController.dispose();
    super.dispose();
  }

  void save() {
    if (!formKey.currentState!.validate()) return;

    final updated = widget.student.copyWith(
      name: nameController.text,
      id: int.parse(idController.text),
      cgpa: double.tryParse(cgpaController.text) ?? 0.0,
      department: disController.text,
    );
    Navigator.of(context).pop(updated);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text("Edit Student"),
      content: SingleChildScrollView(
        child: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: nameController,
                decoration: InputDecoration(label: Text("Student Name")),
                validator: (value) {
                  if (value == null || value.isEmpty) return "Name is required";
                  if (value.length < 5) return "Name must be at least 5 letters";
                  return null;
                },
              ),
              TextFormField(
                controller: idController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(label: Text("Student ID")),
                validator: (value) {
                  if (value == null || int.tryParse(value) == null) return "Enter a valid id";
                  if (value.length != 7) return "Id must be 7 digits";
                  return null;
                },
              ),
              TextFormField(
                controller: cgpaController,
                keyboardType: TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(label: Text("Student CGPA")),
              ),
              TextFormField(
                controller: disController,
                maxLines: 3,
                decoration: InputDecoration(label: Text("Student Info")),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text("Cancel"),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            foregroundColor: Colors.white,
            backgroundColor: Colors.pink,
          ),
          onPressed: save,
          child: Text("Save"),
        ),
      ],
    );
  }
}
