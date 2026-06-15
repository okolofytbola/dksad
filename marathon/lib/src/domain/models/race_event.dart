import 'identity.dart';

class RaceEvent implements Identity {
  @override
  final String id;
  final String title;
  final String description;
  final double entryFee;
  final int distanceMeters;
  final DateTime eventDate;
  final int maxParticipants;

  const RaceEvent({
    required this.id,
    required this.title,
    required this.description,
    required this.entryFee,
    required this.distanceMeters,
    required this.eventDate,
    required this.maxParticipants,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'description': description,
        'entryFee': entryFee,
        'distanceMeters': distanceMeters,
        'eventDate': eventDate.toIso8601String(),
        'maxParticipants': maxParticipants,
      };

  factory RaceEvent.fromMap(Map<String, dynamic> map) {
    return RaceEvent(
      id: map['id'] as String,
      title: map['title'] as String,
      description: map['description'] as String? ?? '',
      entryFee: _asDouble(map['entryFee']),
      distanceMeters: _asInt(map['distanceMeters']),
      eventDate: DateTime.parse(map['eventDate'] as String),
      maxParticipants: _asInt(map['maxParticipants']),
    );
  }

  static double _asDouble(Object? v) {
    if (v is num) return v.toDouble();
    return double.parse(v.toString());
  }

  static int _asInt(Object? v) {
    if (v is int) return v;
    if (v is num) return v.toInt();
    return int.parse(v.toString());
  }

  @override
  String toString() =>
      '$title | ${distanceMeters}м | ${eventDate.toLocal().toString().substring(0, 10)} | взнос: ${entryFee.toStringAsFixed(2)} руб | макс: $maxParticipants уч.';
}
