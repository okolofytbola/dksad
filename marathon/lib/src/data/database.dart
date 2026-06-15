import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart';

class MarathonDatabase {
  final Database _sqlite;

  Database get sqlite => _sqlite;

  MarathonDatabase(String filePath) : _sqlite = sqlite3.open(filePath) {
    _createTables();
  }

  factory MarathonDatabase.inApp() {
    final filePath = p.join(Directory.current.path, 'marathon.db');
    return MarathonDatabase(filePath);
  }

  factory MarathonDatabase.inMemory() {
    return MarathonDatabase._fromDb(sqlite3.openInMemory());
  }

  MarathonDatabase._fromDb(this._sqlite) {
    _createTables();
  }

  void _createTables() {
    _sqlite.execute('PRAGMA foreign_keys = ON;');

    _sqlite.execute('''
      CREATE TABLE IF NOT EXISTS participants (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        phone TEXT NOT NULL,
        age INTEGER NOT NULL,
        category TEXT NOT NULL,
        emergencyContact TEXT NOT NULL
      );
    ''');

    _sqlite.execute('''
      CREATE TABLE IF NOT EXISTS race_events (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        description TEXT,
        entryFee REAL NOT NULL,
        distanceMeters INTEGER NOT NULL,
        eventDate TEXT NOT NULL,
        maxParticipants INTEGER NOT NULL
      );
    ''');

    _sqlite.execute('''
      CREATE TABLE IF NOT EXISTS registrations (
        id TEXT PRIMARY KEY,
        registeredAt TEXT NOT NULL,
        participantId TEXT NOT NULL,
        eventId TEXT NOT NULL,
        bibNumber INTEGER,
        paymentStatus TEXT NOT NULL DEFAULT 'pending',
        FOREIGN KEY (participantId) REFERENCES participants(id) ON DELETE CASCADE,
        FOREIGN KEY (eventId) REFERENCES race_events(id) ON DELETE CASCADE
      );
    ''');

    _sqlite.execute('''
      CREATE TABLE IF NOT EXISTS results (
        id TEXT PRIMARY KEY,
        registrationId TEXT NOT NULL UNIQUE,
        finishTimeSeconds INTEGER,
        overallPlace INTEGER,
        categoryPlace INTEGER,
        status TEXT NOT NULL DEFAULT 'finished',
        FOREIGN KEY (registrationId) REFERENCES registrations(id) ON DELETE CASCADE
      );
    ''');
  }

  void close() {
    _sqlite.dispose();
  }
}
