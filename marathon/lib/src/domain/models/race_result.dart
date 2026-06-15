import 'identity.dart';

class RaceResult implements Identity {
  @override
  final String id;
  final String registrationId;
  final int? finishTimeSeconds;
  final int? overallPlace;
  final int? categoryPlace;
  final String status;

  const RaceResult({
    required this.id,
    required this.registrationId,
    this.finishTimeSeconds,
    this.overallPlace,
    this.categoryPlace,
    this.status = 'finished',
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'registrationId': registrationId,
        'finishTimeSeconds': finishTimeSeconds,
        'overallPlace': overallPlace,
        'categoryPlace': categoryPlace,
        'status': status,
      };

  factory RaceResult.fromMap(Map<String, dynamic> map) {
    return RaceResult(
      id: map['id'] as String,
      registrationId: map['registrationId'] as String,
      finishTimeSeconds: map['finishTimeSeconds'] as int?,
      overallPlace: map['overallPlace'] as int?,
      categoryPlace: map['categoryPlace'] as int?,
      status: map['status'] as String? ?? 'finished',
    );
  }

  String get formattedTime {
    if (finishTimeSeconds == null) return '-';
    final h = finishTimeSeconds! ~/ 3600;
    final m = (finishTimeSeconds! % 3600) ~/ 60;
    final s = finishTimeSeconds! % 60;
    return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  @override
  String toString() =>
      'Результат $id | рег: $registrationId | время: $formattedTime | место (общее): ${overallPlace ?? "-"} | место (категория): ${categoryPlace ?? "-"} | статус: $status';
}
