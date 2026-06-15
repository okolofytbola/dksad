import '../database.dart';
import '../../domain/models/registration.dart';

class RegistrationRepository {
  final MarathonDatabase _db;

  RegistrationRepository(this._db);

  void insert(Registration r) {
    _db.sqlite.execute(
      'INSERT OR REPLACE INTO registrations (id, registeredAt, participantId, eventId, bibNumber, paymentStatus) VALUES (?, ?, ?, ?, ?, ?)',
      [r.id, r.registeredAt.toIso8601String(), r.participantId, r.eventId, r.bibNumber, r.paymentStatus],
    );
  }

  List<Registration> getAll() {
    final rows = _db.sqlite.select('SELECT * FROM registrations');
    return rows.map((r) => Registration.fromMap(r)).toList();
  }

  Registration? getById(String id) {
    final rows = _db.sqlite.select('SELECT * FROM registrations WHERE id = ?', [id]);
    return rows.isNotEmpty ? Registration.fromMap(rows.first) : null;
  }

  void update(Registration r) {
    _db.sqlite.execute(
      'UPDATE registrations SET registeredAt = ?, participantId = ?, eventId = ?, bibNumber = ?, paymentStatus = ? WHERE id = ?',
      [r.registeredAt.toIso8601String(), r.participantId, r.eventId, r.bibNumber, r.paymentStatus, r.id],
    );
  }

  void delete(String id) {
    _db.sqlite.execute('DELETE FROM registrations WHERE id = ?', [id]);
  }
}
