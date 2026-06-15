import 'identity.dart';

class Registration implements Identity {
  @override
  final String id;
  final DateTime registeredAt;
  final String participantId;
  final String eventId;
  final int? bibNumber;
  final String paymentStatus;

  const Registration({
    required this.id,
    required this.registeredAt,
    required this.participantId,
    required this.eventId,
    this.bibNumber,
    this.paymentStatus = 'pending',
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'registeredAt': registeredAt.toIso8601String(),
        'participantId': participantId,
        'eventId': eventId,
        'bibNumber': bibNumber,
        'paymentStatus': paymentStatus,
      };

  factory Registration.fromMap(Map<String, dynamic> map) {
    return Registration(
      id: map['id'] as String,
      registeredAt: DateTime.parse(map['registeredAt'] as String),
      participantId: map['participantId'] as String,
      eventId: map['eventId'] as String,
      bibNumber: map['bibNumber'] as int?,
      paymentStatus: map['paymentStatus'] as String? ?? 'pending',
    );
  }

  @override
  String toString() =>
      'Регистрация $id | участник: $participantId | событие: $eventId | нагрудный номер: ${bibNumber ?? "-"} | оплата: $paymentStatus';
}
