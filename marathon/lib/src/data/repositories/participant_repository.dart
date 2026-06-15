import '../database.dart';
import '../../domain/models/participant.dart';

class ParticipantRepository {
  final MarathonDatabase _db;

  ParticipantRepository(this._db);

  void insert(Participant p) {
    _db.sqlite.execute(
      'INSERT OR REPLACE INTO participants (id, name, phone, age, category, emergencyContact) VALUES (?, ?, ?, ?, ?, ?)',
      [p.id, p.name, p.phone, p.age, p.category, p.emergencyContact],
    );
  }

  List<Participant> getAll() {
    final rows = _db.sqlite.select('SELECT * FROM participants');
    return rows.map((r) => Participant.fromMap(r)).toList();
  }

  Participant? getById(String id) {
    final rows = _db.sqlite.select('SELECT * FROM participants WHERE id = ?', [id]);
    return rows.isNotEmpty ? Participant.fromMap(rows.first) : null;
  }

  void update(Participant p) {
    _db.sqlite.execute(
      'UPDATE participants SET name = ?, phone = ?, age = ?, category = ?, emergencyContact = ? WHERE id = ?',
      [p.name, p.phone, p.age, p.category, p.emergencyContact, p.id],
    );
  }

  void delete(String id) {
    _db.sqlite.execute('DELETE FROM participants WHERE id = ?', [id]);
  }
}
