import '../database.dart';
import '../../domain/models/race_result.dart';

class RaceResultRepository {
  final MarathonDatabase _db;

  RaceResultRepository(this._db);

  void insert(RaceResult r) {
    _db.sqlite.execute(
      'INSERT OR REPLACE INTO results (id, registrationId, finishTimeSeconds, overallPlace, categoryPlace, status) VALUES (?, ?, ?, ?, ?, ?)',
      [r.id, r.registrationId, r.finishTimeSeconds, r.overallPlace, r.categoryPlace, r.status],
    );
  }

  List<RaceResult> getAll() {
    final rows = _db.sqlite.select('SELECT * FROM results');
    return rows.map((r) => RaceResult.fromMap(r)).toList();
  }

  RaceResult? getById(String id) {
    final rows = _db.sqlite.select('SELECT * FROM results WHERE id = ?', [id]);
    return rows.isNotEmpty ? RaceResult.fromMap(rows.first) : null;
  }

  void update(RaceResult r) {
    _db.sqlite.execute(
      'UPDATE results SET registrationId = ?, finishTimeSeconds = ?, overallPlace = ?, categoryPlace = ?, status = ? WHERE id = ?',
      [r.registrationId, r.finishTimeSeconds, r.overallPlace, r.categoryPlace, r.status, r.id],
    );
  }

  void delete(String id) {
    _db.sqlite.execute('DELETE FROM results WHERE id = ?', [id]);
  }
}
