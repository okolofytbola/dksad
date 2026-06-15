import '../database.dart';
import '../../domain/models/race_event.dart';

class RaceEventRepository {
  final MarathonDatabase _db;

  RaceEventRepository(this._db);

  void insert(RaceEvent e) {
    _db.sqlite.execute(
      'INSERT OR REPLACE INTO race_events (id, title, description, entryFee, distanceMeters, eventDate, maxParticipants) VALUES (?, ?, ?, ?, ?, ?, ?)',
      [e.id, e.title, e.description, e.entryFee, e.distanceMeters, e.eventDate.toIso8601String(), e.maxParticipants],
    );
  }

  List<RaceEvent> getAll() {
    final rows = _db.sqlite.select('SELECT * FROM race_events');
    return rows.map((r) => RaceEvent.fromMap(r)).toList();
  }

  RaceEvent? getById(String id) {
    final rows = _db.sqlite.select('SELECT * FROM race_events WHERE id = ?', [id]);
    return rows.isNotEmpty ? RaceEvent.fromMap(rows.first) : null;
  }

  void update(RaceEvent e) {
    _db.sqlite.execute(
      'UPDATE race_events SET title = ?, description = ?, entryFee = ?, distanceMeters = ?, eventDate = ?, maxParticipants = ? WHERE id = ?',
      [e.title, e.description, e.entryFee, e.distanceMeters, e.eventDate.toIso8601String(), e.maxParticipants, e.id],
    );
  }

  void delete(String id) {
    _db.sqlite.execute('DELETE FROM race_events WHERE id = ?', [id]);
  }
}
