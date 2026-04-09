import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/task_model.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initSQLite();
    return _db!;
  }

  Future<Database> _initSQLite() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'taskmate.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE tasks (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT NOT NULL,
            description TEXT,
            isCompleted INTEGER NOT NULL DEFAULT 0,
            createdAt TEXT NOT NULL
          )
        ''');
      },
    );
  }

  static const String _prefKey = 'tasks_web';

  Future<List<Task>> _webGetAll() async {
    final prefs = await SharedPreferences.getInstance();
    final String? raw = prefs.getString(_prefKey);
    if (raw == null) return [];
    final List<dynamic> decoded = json.decode(raw);
    return decoded.map((e) => Task.fromJson(e)).toList();
  }

  Future<void> _webSaveAll(List<Task> tasks) async {
    final prefs = await SharedPreferences.getInstance();
    final String encoded = json.encode(tasks.map((t) => t.toJson()).toList());
    await prefs.setString(_prefKey, encoded);
  }

  Future<void> insertTask(Task task) async {
    try {
      if (kIsWeb) {
        final tasks = await _webGetAll();
        task.id = DateTime.now().millisecondsSinceEpoch;
        tasks.insert(0, task);
        await _webSaveAll(tasks);
      } else {
        final db = await database;
        final id = await db.insert(
          'tasks',
          task.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
        task.id = id;
      }
    } catch (e) {
      throw Exception('Failed to save task: $e');
    }
  }

  Future<List<Task>> getAllTasks() async {
    try {
      if (kIsWeb) {
        return await _webGetAll();
      } else {
        final db = await database;
        final List<Map<String, dynamic>> maps = await db.query(
          'tasks',
          orderBy: 'createdAt DESC',
        );
        return maps.map((m) => Task.fromMap(m)).toList();
      }
    } catch (e) {
      throw Exception('Failed to load tasks: $e');
    }
  }

  Future<void> updateTask(Task task) async {
    try {
      if (kIsWeb) {
        final tasks = await _webGetAll();
        final index = tasks.indexWhere((t) => t.id == task.id);
        if (index != -1) tasks[index] = task;
        await _webSaveAll(tasks);
      } else {
        final db = await database;
        await db.update(
          'tasks',
          task.toMap(),
          where: 'id = ?',
          whereArgs: [task.id],
        );
      }
    } catch (e) {
      throw Exception('Failed to update task: $e');
    }
  }

  Future<void> deleteTask(int id) async {
    try {
      if (kIsWeb) {
        final tasks = await _webGetAll();
        tasks.removeWhere((t) => t.id == id);
        await _webSaveAll(tasks);
      } else {
        final db = await database;
        await db.delete('tasks', where: 'id = ?', whereArgs: [id]);
      }
    } catch (e) {
      throw Exception('Failed to delete task: $e');
    }
  }
}
