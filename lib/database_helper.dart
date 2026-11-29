import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('yalla_shoot_v4.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE leagues (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        country TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE teams (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        country TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE matches (
        id TEXT PRIMARY KEY,
        leagueId TEXT NOT NULL,
        homeTeam TEXT NOT NULL,
        awayTeam TEXT NOT NULL,
        homeScore TEXT NOT NULL,
        awayScore TEXT NOT NULL,
        timeOrStatus TEXT NOT NULL,
        matchStartTime TEXT,
        status INTEGER NOT NULL,
        channel TEXT NOT NULL,
        commentator TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE news (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        time TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE standings (
        id TEXT PRIMARY KEY,
        leagueId TEXT NOT NULL,
        teamName TEXT NOT NULL,
        played INTEGER NOT NULL,
        won INTEGER NOT NULL,
        draw INTEGER NOT NULL,
        lost INTEGER NOT NULL,
        points INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE top_scorers (
        id TEXT PRIMARY KEY,
        leagueId TEXT NOT NULL,
        playerName TEXT NOT NULL,
        teamName TEXT NOT NULL,
        goals INTEGER NOT NULL,
        assists INTEGER NOT NULL
      )
    ''');
  }

  Future<void> clearAllData() async {
    final db = await instance.database;
    await db.delete('leagues');
    await db.delete('teams');
    await db.delete('matches');
    await db.delete('news');
    await db.delete('standings');
    await db.delete('top_scorers');
  }

  // --- LEAGUES ---
  Future<List<Map<String, dynamic>>> getLeagues() async {
    final db = await instance.database;
    return await db.query('leagues');
  }

  Future<int> insertLeague(Map<String, dynamic> row) async {
    final db = await instance.database;
    return await db.insert('leagues', row, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<int> deleteLeague(String id) async {
    final db = await instance.database;
    return await db.delete('leagues', where: 'id = ?', whereArgs: [id]);
  }

  // --- TEAMS ---
  Future<List<Map<String, dynamic>>> getTeams() async {
    final db = await instance.database;
    return await db.query('teams');
  }

  Future<int> insertTeam(Map<String, dynamic> row) async {
    final db = await instance.database;
    return await db.insert('teams', row, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<int> deleteTeam(String id) async {
    final db = await instance.database;
    return await db.delete('teams', where: 'id = ?', whereArgs: [id]);
  }

  // --- MATCHES ---
  Future<List<Map<String, dynamic>>> getMatches() async {
    final db = await instance.database;
    return await db.query('matches');
  }

  Future<int> insertMatch(Map<String, dynamic> row) async {
    final db = await instance.database;
    return await db.insert('matches', row, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<int> updateMatch(String id, Map<String, dynamic> row) async {
    final db = await instance.database;
    return await db.update('matches', row, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> deleteMatch(String id) async {
    final db = await instance.database;
    return await db.delete('matches', where: 'id = ?', whereArgs: [id]);
  }

  // --- NEWS ---
  Future<List<Map<String, dynamic>>> getNews() async {
    final db = await instance.database;
    return await db.query('news');
  }

  Future<int> insertNews(Map<String, dynamic> row) async {
    final db = await instance.database;
    return await db.insert('news', row, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<int> deleteNews(String id) async {
    final db = await instance.database;
    return await db.delete('news', where: 'id = ?', whereArgs: [id]);
  }

  // --- STANDINGS ---
  Future<List<Map<String, dynamic>>> getStandings() async {
    final db = await instance.database;
    return await db.query('standings', orderBy: 'points DESC');
  }

  Future<int> insertStanding(Map<String, dynamic> row) async {
    final db = await instance.database;
    return await db.insert('standings', row, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<int> deleteStanding(String id) async {
    final db = await instance.database;
    return await db.delete('standings', where: 'id = ?', whereArgs: [id]);
  }

  // --- TOP SCORERS ---
  Future<List<Map<String, dynamic>>> getTopScorers() async {
    final db = await instance.database;
    return await db.query('top_scorers', orderBy: 'goals DESC');
  }

  Future<int> insertTopScorer(Map<String, dynamic> row) async {
    final db = await instance.database;
    return await db.insert('top_scorers', row, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<int> deleteTopScorer(String id) async {
    final db = await instance.database;
    return await db.delete('top_scorers', where: 'id = ?', whereArgs: [id]);
  }
}
