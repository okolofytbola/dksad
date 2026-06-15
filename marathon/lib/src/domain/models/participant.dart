import 'identity.dart';

class Participant implements Identity {
  @override
  final String id;
  final String name;
  final String phone;
  final int age;
  final String category;
  final String emergencyContact;

  const Participant({
    required this.id,
    required this.name,
    required this.phone,
    required this.age,
    required this.category,
    required this.emergencyContact,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'phone': phone,
        'age': age,
        'category': category,
        'emergencyContact': emergencyContact,
      };

  factory Participant.fromMap(Map<String, dynamic> map) {
    return Participant(
      id: map['id'] as String,
      name: map['name'] as String,
      phone: map['phone'] as String,
      age: _asInt(map['age']),
      category: map['category'] as String,
      emergencyContact: map['emergencyContact'] as String,
    );
  }

  static int _asInt(Object? v) {
    if (v is int) return v;
    if (v is num) return v.toInt();
    return int.parse(v.toString());
  }

  @override
  String toString() =>
      '$name | тел: $phone | возраст: $age | категория: $category';
}
