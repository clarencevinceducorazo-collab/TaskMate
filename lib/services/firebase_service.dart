import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/task_model.dart';

class FirebaseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = 'tasks';

  Future<void> saveTask(Task task) async {
    try {
      await _firestore.collection(_collection).add(task.toJson());
    } catch (e) {
      throw Exception('Firebase error: Failed to sync task. $e');
    }
  }

  Future<List<Task>> fetchTasks() async {
    try {
      final snapshot = await _firestore
          .collection(_collection)
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs.map((doc) => Task.fromJson(doc.data())).toList();
    } catch (e) {
      throw Exception('Firebase error: Failed to fetch tasks. $e');
    }
  }
}
