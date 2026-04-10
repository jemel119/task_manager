import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/task.dart';

class TaskService {
  final _col = FirebaseFirestore.instance.collection('tasks');

  // CREATE
  Future<void> addTask(String title) async {
    if (title.trim().isEmpty) return;
    await _col.add({
      'title': title.trim(),
      'isCompleted': false,
      'subtasks': [],
      'createdAt': DateTime.now().toIso8601String(),
    });
    // No setState() needed — the stream will push the new doc automatically
  }

  // READ — returns a live stream
  Stream<List<Task>> streamTasks() {
    return _col.orderBy('createdAt').snapshots().map(
      (snap) => snap.docs
          .map((d) => Task.fromMap(d.id, d.data()))
          .toList(),
    );
  }

  // UPDATE — toggle completion
  Future<void> toggleTask(Task task) async {
    await _col.doc(task.id).update({'isCompleted': !task.isCompleted});
  }

  // UPDATE — replace subtask list
  Future<void> updateSubtasks(
      String taskId, List<Map<String, dynamic>> subtasks) async {
    await _col.doc(taskId).update({'subtasks': subtasks});
  }

  // DELETE
  Future<void> deleteTask(String taskId) async {
    await _col.doc(taskId).delete();
  }
}