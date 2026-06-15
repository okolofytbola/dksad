import 'package:test/test.dart';
import 'package:marathon/marathon.dart';

void main() {
  group('Participant toMap/fromMap', () {
    test('toMap содержит все поля', () {
      final p = Participant(
        id: 'p1', name: 'Иван Петров', phone: '+79001234567',
        age: 30, category: 'M', emergencyContact: 'Мария',
      );
      final map = p.toMap();
      expect(map['id'], equals('p1'));
      expect(map['name'], equals('Иван Петров'));
      expect(map['age'], equals(30));
    });

    test('fromMap восстанавливает объект', () {
      final map = {
        'id': 'p2', 'name': 'Анна', 'phone': '+79111111111',
        'age': 25, 'category': 'F', 'emergencyContact': 'Папа',
      };
      final p = Participant.fromMap(map);
      expect(p.id, equals('p2'));
      expect(p.age, equals(25));
    });

    test('симметричность toMap и fromMap', () {
      final original = Participant(
        id: 'p3', name: 'Тест', phone: '123',
        age: 40, category: 'M40+', emergencyContact: 'Контакт',
      );
      final restored = Participant.fromMap(original.toMap());
      expect(restored.id, equals(original.id));
      expect(restored.name, equals(original.name));
      expect(restored.age, equals(original.age));
    });
  });

  group('RaceEvent toMap/fromMap', () {
    test('симметричность toMap и fromMap', () {
      final date = DateTime(2026, 6, 15, 9, 0);
      final original = RaceEvent(
        id: 'e1', title: 'Городской марафон', description: 'Ежегодный',
        entryFee: 1500.0, distanceMeters: 42195,
        eventDate: date, maxParticipants: 500,
      );
      final restored = RaceEvent.fromMap(original.toMap());
      expect(restored.title, equals(original.title));
      expect(restored.entryFee, equals(original.entryFee));
      expect(restored.eventDate.toIso8601String(), equals(original.eventDate.toIso8601String()));
    });
  });

  group('Registration toMap/fromMap', () {
    test('симметричность toMap и fromMap', () {
      final original = Registration(
        id: 'r1', registeredAt: DateTime(2026, 5, 1),
        participantId: 'p1', eventId: 'e1',
        bibNumber: 42, paymentStatus: 'paid',
      );
      final restored = Registration.fromMap(original.toMap());
      expect(restored.bibNumber, equals(42));
      expect(restored.paymentStatus, equals('paid'));
    });

    test('bibNumber может быть null', () {
      final reg = Registration(
        id: 'r2', registeredAt: DateTime.now(),
        participantId: 'p1', eventId: 'e1',
      );
      final restored = Registration.fromMap(reg.toMap());
      expect(restored.bibNumber, isNull);
    });
  });

  group('RaceResult toMap/fromMap', () {
    test('симметричность toMap и fromMap', () {
      final original = RaceResult(
        id: 'res1', registrationId: 'r1',
        finishTimeSeconds: 14400, overallPlace: 5,
        categoryPlace: 2, status: 'finished',
      );
      final restored = RaceResult.fromMap(original.toMap());
      expect(restored.finishTimeSeconds, equals(14400));
      expect(restored.overallPlace, equals(5));
    });

    test('formattedTime корректно форматирует 14400 секунд', () {
      final result = RaceResult(id: 'res2', registrationId: 'r1', finishTimeSeconds: 14400);
      expect(result.formattedTime, equals('04:00:00'));
    });

    test('formattedTime возвращает прочерк при null', () {
      final result = RaceResult(id: 'res3', registrationId: 'r1');
      expect(result.formattedTime, equals('-'));
    });
  });
}
