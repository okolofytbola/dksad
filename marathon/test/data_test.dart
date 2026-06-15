import 'package:test/test.dart';
import 'package:marathon/marathon.dart';

void main() {
  late MarathonDatabase db;
  late ParticipantRepository participants;
  late RaceEventRepository events;
  late RegistrationRepository registrations;
  late RaceResultRepository results;

  setUp(() {
    db = MarathonDatabase.inMemory();
    participants = ParticipantRepository(db);
    events = RaceEventRepository(db);
    registrations = RegistrationRepository(db);
    results = RaceResultRepository(db);
  });

  tearDown(() => db.close());

  group('ParticipantRepository', () {
    test('insert и getAll', () {
      participants.insert(Participant(
        id: 'p1', name: 'Иван', phone: '+7900',
        age: 28, category: 'M', emergencyContact: 'Мама',
      ));
      expect(participants.getAll().length, equals(1));
      expect(participants.getAll().first.name, equals('Иван'));
    });

    test('getById найден', () {
      participants.insert(Participant(
        id: 'p2', name: 'Ольга', phone: '+7911',
        age: 35, category: 'F', emergencyContact: 'Муж',
      ));
      expect(participants.getById('p2')?.name, equals('Ольга'));
    });

    test('getById не найден', () {
      expect(participants.getById('nonexistent'), isNull);
    });

    test('update обновляет данные', () {
      participants.insert(Participant(
        id: 'p3', name: 'Старое', phone: '000',
        age: 20, category: 'M', emergencyContact: 'Кто-то',
      ));
      participants.update(Participant(
        id: 'p3', name: 'Новое', phone: '111',
        age: 21, category: 'M', emergencyContact: 'Другой',
      ));
      expect(participants.getById('p3')?.name, equals('Новое'));
    });

    test('delete удаляет участника', () {
      participants.insert(Participant(
        id: 'p4', name: 'Удалить', phone: '999',
        age: 30, category: 'M', emergencyContact: 'Никто',
      ));
      participants.delete('p4');
      expect(participants.getById('p4'), isNull);
    });
  });

  group('RaceEventRepository', () {
    test('insert и getAll', () {
      events.insert(RaceEvent(
        id: 'e1', title: 'Весенний марафон', description: 'Описание',
        entryFee: 1000.0, distanceMeters: 42195,
        eventDate: DateTime(2026, 5, 1), maxParticipants: 300,
      ));
      expect(events.getAll().length, equals(1));
      expect(events.getAll().first.title, equals('Весенний марафон'));
    });

    test('delete удаляет забег', () {
      events.insert(RaceEvent(
        id: 'e2', title: 'Осенний', description: '',
        entryFee: 500.0, distanceMeters: 10000,
        eventDate: DateTime(2026, 9, 1), maxParticipants: 100,
      ));
      events.delete('e2');
      expect(events.getById('e2'), isNull);
    });
  });

  group('RegistrationRepository', () {
    setUp(() {
      participants.insert(Participant(
        id: 'p1', name: 'Тест', phone: '123',
        age: 25, category: 'M', emergencyContact: 'Кто-то',
      ));
      events.insert(RaceEvent(
        id: 'e1', title: 'Марафон', description: '',
        entryFee: 1000.0, distanceMeters: 42195,
        eventDate: DateTime(2026, 6, 1), maxParticipants: 200,
      ));
    });

    test('insert и getAll', () {
      registrations.insert(Registration(
        id: 'r1', registeredAt: DateTime(2026, 4, 1),
        participantId: 'p1', eventId: 'e1',
        bibNumber: 7, paymentStatus: 'paid',
      ));
      expect(registrations.getAll().first.bibNumber, equals(7));
    });

    test('update меняет статус оплаты', () {
      registrations.insert(Registration(
        id: 'r2', registeredAt: DateTime.now(),
        participantId: 'p1', eventId: 'e1', paymentStatus: 'pending',
      ));
      registrations.update(Registration(
        id: 'r2', registeredAt: DateTime.now(),
        participantId: 'p1', eventId: 'e1', paymentStatus: 'paid',
      ));
      expect(registrations.getById('r2')?.paymentStatus, equals('paid'));
    });
  });

  group('RaceResultRepository', () {
    setUp(() {
      participants.insert(Participant(
        id: 'p1', name: 'Тест', phone: '1',
        age: 20, category: 'M', emergencyContact: 'X',
      ));
      events.insert(RaceEvent(
        id: 'e1', title: 'Старт', description: '', entryFee: 100,
        distanceMeters: 5000, eventDate: DateTime(2026, 7, 1), maxParticipants: 50,
      ));
      registrations.insert(Registration(
        id: 'r1', registeredAt: DateTime.now(),
        participantId: 'p1', eventId: 'e1',
      ));
    });

    test('insert и getAll', () {
      results.insert(RaceResult(
        id: 'res1', registrationId: 'r1',
        finishTimeSeconds: 3600, overallPlace: 1, status: 'finished',
      ));
      expect(results.getAll().first.overallPlace, equals(1));
    });

    test('delete удаляет результат', () {
      results.insert(RaceResult(id: 'res2', registrationId: 'r1', status: 'dnf'));
      results.delete('res2');
      expect(results.getById('res2'), isNull);
    });
  });
}
