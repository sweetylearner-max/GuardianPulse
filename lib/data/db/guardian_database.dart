import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

// ─── Models ────────────────────────────────────────────────

class ContactEntity {
  final int? id;
  final String name;
  final String phone;
  final int addedAt;

  ContactEntity({
    this.id,
    required this.name,
    required this.phone,
    int? addedAt,
  }) : addedAt = addedAt ?? DateTime.now().millisecondsSinceEpoch;

  Map<String, dynamic> toMap() => {
    if (id != null) 'id': id,
    'name': name,
    'phone': phone,
    'addedAt': addedAt,
  };

  factory ContactEntity.fromMap(Map<String, dynamic> m) => ContactEntity(
    id: m['id'],
    name: m['name'],
    phone: m['phone'],
    addedAt: m['addedAt'],
  );
}

class IncidentEntity {
  final int? id;
  final String type;
  final double latitude;
  final double longitude;
  final String? audioPath;
  final int timestamp;
  final bool alertSent;

  IncidentEntity({
    this.id,
    required this.type,
    required this.latitude,
    required this.longitude,
    this.audioPath,
    int? timestamp,
    this.alertSent = false,
  }) : timestamp = timestamp ?? DateTime.now().millisecondsSinceEpoch;

  Map<String, dynamic> toMap() => {
    if (id != null) 'id': id,
    'type': type,
    'latitude': latitude,
    'longitude': longitude,
    'audioPath': audioPath,
    'timestamp': timestamp,
    'alertSent': alertSent ? 1 : 0,
  };

  factory IncidentEntity.fromMap(Map<String, dynamic> m) => IncidentEntity(
    id: m['id'],
    type: m['type'],
    latitude: m['latitude'],
    longitude: m['longitude'],
    audioPath: m['audioPath'],
    timestamp: m['timestamp'],
    alertSent: m['alertSent'] == 1,
  );
}

// ─── Database ──────────────────────────────────────────────

class GuardianDatabase {
  static GuardianDatabase? _instance;
  static Database? _db;

  GuardianDatabase._();

  static GuardianDatabase get instance {
    _instance ??= GuardianDatabase._();
    return _instance!;
  }

  Future<Database> get database async {
    _db ??= await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    return openDatabase(
      join(dbPath, 'guardian_db.sqlite'),
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE contacts (
            id      INTEGER PRIMARY KEY AUTOINCREMENT,
            name    TEXT NOT NULL,
            phone   TEXT NOT NULL,
            addedAt INTEGER NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE incidents (
            id        INTEGER PRIMARY KEY AUTOINCREMENT,
            type      TEXT NOT NULL,
            latitude  REAL NOT NULL,
            longitude REAL NOT NULL,
            audioPath TEXT,
            timestamp INTEGER NOT NULL,
            alertSent INTEGER NOT NULL DEFAULT 0
          )
        ''');
      },
    );
  }

  // ── Contact DAO ──────────────────────────────────────────

  Future<List<ContactEntity>> getAllContacts() async {
    final db = await database;
    final rows = await db.query('contacts', orderBy: 'addedAt DESC');
    return rows.map(ContactEntity.fromMap).toList();
  }

  Future<int> insertContact(ContactEntity contact) async {
    final db = await database;
    return db.insert('contacts', contact.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> deleteContact(int id) async {
    final db = await database;
    await db.delete('contacts', where: 'id = ?', whereArgs: [id]);
  }

  // ── Incident DAO ─────────────────────────────────────────

  Future<List<IncidentEntity>> getAllIncidents() async {
    final db = await database;
    final rows = await db.query('incidents', orderBy: 'timestamp DESC');
    return rows.map(IncidentEntity.fromMap).toList();
  }

  Future<int> insertIncident(IncidentEntity incident) async {
    final db = await database;
    return db.insert('incidents', incident.toMap());
  }
}
