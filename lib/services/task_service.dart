import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/task.dart';
import 'auth_service.dart';

class TaskService {
  TaskService._();
  static final TaskService instance = TaskService._();

  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _tasksCol() {
    final uid = AuthService.instance.currentUser?.uid;
    if (uid == null) {
      throw StateError('No authenticated user.');
    }
    return _db.collection('users').doc(uid).collection('tasks');
  }

  Stream<List<Task>> watchTasks() {
    return _tasksCol()
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(Task.fromDoc).toList());
  }

  Future<void> addTask({
    required String title,
    required String description,
  }) {
    return _tasksCol().add({
      'title': title.trim(),
      'description': description.trim(),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateTask({
    required String id,
    required String title,
    required String description,
  }) {
    return _tasksCol().doc(id).update({
      'title': title.trim(),
      'description': description.trim(),
    });
  }

  Future<void> deleteTask(String id) {
    return _tasksCol().doc(id).delete();
  }
}
