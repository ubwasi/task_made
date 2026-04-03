import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../../task_model/task_model.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  static const String tableGroups = 'groups';
  static const String tableTasks = 'tasks';

  static const String colGroupId = 'id';
  static const String colGroupName = 'name';
  static const String colGroupCategory = 'category';
  static const String colGroupDesc = 'description';

  static const String colTaskId = 'id';
  static const String colTaskTitle = 'title';
  static const String colTaskDesc = 'description';
  static const String colTaskTime = 'time';
  static const String colTaskStatus = 'isCompleted';
  static const String colTaskGroupId = 'group_id';

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('task_manager.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 4) {
          await db.execute("DROP TABLE IF EXISTS $tableTasks");
          await db.execute("DROP TABLE IF EXISTS $tableGroups");
          _createDB(db, newVersion);
        }
      },
      onConfigure: (db) async => await db.execute('PRAGMA foreign_keys = ON'),
    );
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $tableGroups (
        $colGroupId INTEGER PRIMARY KEY AUTOINCREMENT,
        $colGroupName TEXT NOT NULL,
        $colGroupCategory TEXT,
        $colGroupDesc TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE $tableTasks (
        $colTaskId INTEGER PRIMARY KEY AUTOINCREMENT,
        $colTaskTitle TEXT NOT NULL,
        $colTaskDesc TEXT,
        $colTaskTime TEXT,
        $colTaskStatus INTEGER DEFAULT 0,
        $colTaskGroupId INTEGER NOT NULL,
        FOREIGN KEY ($colTaskGroupId) REFERENCES $tableGroups ($colGroupId) ON DELETE CASCADE
      )
    ''');
  }

  Future<Map<String, dynamic>> getGroupTaskStats(int groupId) async {
    final db = await instance.database;

    final total = Sqflite.firstIntValue(await db.rawQuery(
        'SELECT COUNT(*) FROM $tableTasks WHERE $colTaskGroupId = ?', [groupId])) ?? 0;
    final completed = Sqflite.firstIntValue(await db.rawQuery(
        'SELECT COUNT(*) FROM $tableTasks WHERE $colTaskGroupId = ? AND $colTaskStatus = 1', [groupId])) ?? 0;

    double progress = total == 0 ? 0.0 : completed / total;

    return {
      'total': total,
      'completed': completed,
      'progress': progress,
    };
  }

  Future<int> updateTaskStatus(int taskId, dynamic status) async {
    final db = await instance.database;
    return await db.update(
      tableTasks,
      {colTaskStatus: status is bool ? (status ? 1 : 0) : status},
      where: '$colTaskId = ?',
      whereArgs: [taskId],
    );
  }

  Future<int> deleteGroup(int groupId) async {
    final db = await instance.database;
    return await db.delete(tableGroups, where: '$colGroupId = ?', whereArgs: [groupId]);
  }


  Future<int> insertGroup(String name, String category, String desc) async {
    final db = await instance.database;
    return await db.insert(tableGroups, {
      colGroupName: name,
      colGroupCategory: category,
      colGroupDesc: desc,
    });
  }

  Future<List<Map<String, dynamic>>> getGroups() async {
    final db = await instance.database;
    return await db.query(tableGroups);
  }

  Future<int> insertTask(TaskModel task) async {
    final db = await instance.database;
    return await db.insert(tableTasks, {
      colTaskTitle: task.title,
      colTaskDesc: task.description,
      colTaskTime: task.time,
      colTaskStatus: task.isCompleted,
      colTaskGroupId: task.groupId,
    });
  }

  Future<List<Map<String, dynamic>>> getTasksByGroupId(int groupId) async {
    final db = await instance.database;
    return await db.query(tableTasks, where: '$colTaskGroupId = ?', whereArgs: [groupId]);
  }
  Future<List<Map<String, dynamic>>> getTasksByStatus(int groupId, int isCompleted) async {
    final db = await instance.database;
    return await db.query(
      tableTasks,
      where: '$colTaskGroupId = ? AND $colTaskStatus = ?',
      whereArgs: [groupId, isCompleted],
    );
  }


  Future<int> deleteTask(int taskId) async {
    final db = await instance.database;
    return await db.delete(tableTasks, where: '$colTaskId = ?', whereArgs: [taskId]);
  }

  Future<int> updateTask(int taskId, String title, String description) async {
    final db = await instance.database;
    return await db.update(
      tableTasks,
      {
        colTaskTitle: title,
        colTaskDesc: description,
      },
      where: '$colTaskId = ?',
      whereArgs: [taskId],
    );
  }

  Future<List<Map<String, dynamic>>> getTodayTasks() async {
    final db = await instance.database;

    return await db.rawQuery('''
      SELECT $tableTasks.*, $tableGroups.$colGroupName as groupName 
      FROM $tableTasks 
      LEFT JOIN $tableGroups ON $tableTasks.$colTaskGroupId = $tableGroups.$colGroupId
    ''');
  }

  Future<List<Map<String, dynamic>>> getTasksByDate(String date) async {
    final db = await instance.database;

    return await db.rawQuery('''
    SELECT tasks.*, groups.name as groupName 
    FROM tasks 
    LEFT JOIN groups ON tasks.group_id = groups.id 
    WHERE date(tasks.time) = ?
  ''', [date]);
  }

  Future<int> updateGroup(int id, String name, String category, String desc) async {
    final db = await database;
    return await db.update(
      'groups',
      {
        'name': name,
        'category': category,
        'description': desc,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

}