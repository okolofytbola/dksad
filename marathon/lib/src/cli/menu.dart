import 'dart:io';

import '../data/database.dart';
import '../data/repositories/participant_repository.dart';
import '../data/repositories/race_event_repository.dart';
import '../data/repositories/registration_repository.dart';
import '../data/repositories/race_result_repository.dart';
import '../domain/models/participant.dart';
import '../domain/models/race_event.dart';
import '../domain/models/registration.dart';
import '../domain/models/race_result.dart';
import '../domain/validators/text_validator.dart';
import '../domain/validators/number_validator.dart';
import 'input_helper.dart';
import 'logger_service.dart';
import 'report_service.dart';

Future<void> runMenu(MarathonDatabase db, LoggerService logger) async {
  final participants = ParticipantRepository(db);
  final events = RaceEventRepository(db);
  final registrations = RegistrationRepository(db);
  final results = RaceResultRepository(db);

  while (true) {
    stdout.writeln('''

СИСТЕМА УПРАВЛЕНИЯ МАРАФОНАМИ

  Участники
  1  Список участников
  2  Добавить участника
  3  Изменить участника
  4  Удалить участника

  Забеги
  5  Список забегов
  6  Добавить забег
  7  Изменить забег
  8  Удалить забег

  Регистрации
  9  Список регистраций
  10 Добавить регистрацию
  11 Изменить регистрацию
  12 Удалить регистрацию

  Результаты
  13 Список результатов
  14 Добавить результат
  15 Изменить результат
  16 Удалить результат

  17 Показать всё из БД
  18 Показать логи
  19 Асинхронный отчёт
   0 Выход

Выберите пункт:''');

    final choice = stdin.readLineSync()?.trim() ?? '';

    switch (choice) {
      case '1':
        _listParticipants(participants);
        logger.log(ActionType.list, 'Просмотр списка участников');
      case '2':
        _addParticipant(participants, logger);
      case '3':
        _updateParticipant(participants, logger);
      case '4':
        _deleteParticipant(participants, logger);
      case '5':
        _listEvents(events);
        logger.log(ActionType.list, 'Просмотр списка забегов');
      case '6':
        _addEvent(events, logger);
      case '7':
        _updateEvent(events, logger);
      case '8':
        _deleteEvent(events, logger);
      case '9':
        _listRegistrations(registrations);
        logger.log(ActionType.list, 'Просмотр списка регистраций');
      case '10':
        _addRegistration(registrations, participants, events, logger);
      case '11':
        _updateRegistration(registrations, logger);
      case '12':
        _deleteRegistration(registrations, logger);
      case '13':
        _listResults(results);
        logger.log(ActionType.list, 'Просмотр списка результатов');
      case '14':
        _addResult(results, registrations, logger);
      case '15':
        _updateResult(results, logger);
      case '16':
        _deleteResult(results, logger);
      case '17':
        _printAll(participants, events, registrations, results);
        logger.log(ActionType.list, 'Просмотр всей БД');
      case '18':
        _showLogs(logger);
      case '19':
        await _runReport(participants, events, registrations, results, logger);
      case '0':
        logger.log(ActionType.exit, 'Приложение завершено');
        await Future.delayed(const Duration(milliseconds: 300));
        stdout.writeln('До свидания!');
        return;
      default:
        stdout.writeln('Неизвестная команда. Попробуйте снова.');
        logger.log(ActionType.error, 'Неизвестная команда: $choice');
    }
    stdout.writeln();
  }
}

void _listParticipants(ParticipantRepository repo) {
  final list = repo.getAll();
  if (list.isEmpty) {
    stdout.writeln('Участников нет.');
    return;
  }
  stdout.writeln('\nУчастники:');
  for (final p in list) {
    stdout.writeln('  $p');
  }
}

void _addParticipant(ParticipantRepository repo, LoggerService logger) {
  stdout.writeln('\nДобавить участника');
  final id = askString('ID: ', validator: (v) => validateRequiredText(v, fieldName: 'ID'));
  final name = askString('Имя: ', validator: (v) => validateRequiredText(v, fieldName: 'Имя'));
  final phone = askString('Телефон: ', validator: (v) => validateRequiredText(v, fieldName: 'Телефон'));
  final age = askInt('Возраст: ', validator: (v) => validatePositiveInt(v, fieldName: 'Возраст'));
  final category = askString('Категория (M/F/M40+/F40+ и др.): ',
      validator: (v) => validateRequiredText(v, fieldName: 'Категория'));
  final emergency = askString('Контакт для экстренной связи: ',
      validator: (v) => validateRequiredText(v, fieldName: 'Контакт'));

  repo.insert(Participant(
    id: id,
    name: name,
    phone: phone,
    age: age,
    category: category,
    emergencyContact: emergency,
  ));
  logger.log(ActionType.add, 'Добавлен участник ID=$id name=$name');
  stdout.writeln('Участник сохранён.');
}

void _updateParticipant(ParticipantRepository repo, LoggerService logger) {
  stdout.writeln('\nИзменить участника');
  _listParticipants(repo);
  final id = askString('ID участника для изменения: ',
      validator: (v) => validateRequiredText(v, fieldName: 'ID'));
  final existing = repo.getById(id);
  if (existing == null) {
    stdout.writeln('Участник с ID "$id" не найден.');
    logger.log(ActionType.error, 'Участник не найден ID=$id');
    return;
  }
  stdout.writeln('Текущие данные: $existing');
  final name = askString('Новое имя [${existing.name}]: ');
  final phone = askString('Новый телефон [${existing.phone}]: ');
  final ageStr = askString('Новый возраст [${existing.age}]: ');
  final category = askString('Новая категория [${existing.category}]: ');
  final emergency = askString('Новый контакт [${existing.emergencyContact}]: ');

  repo.update(Participant(
    id: id,
    name: name.isEmpty ? existing.name : name,
    phone: phone.isEmpty ? existing.phone : phone,
    age: ageStr.isEmpty ? existing.age : (int.tryParse(ageStr) ?? existing.age),
    category: category.isEmpty ? existing.category : category,
    emergencyContact: emergency.isEmpty ? existing.emergencyContact : emergency,
  ));
  logger.log(ActionType.edit, 'Изменён участник ID=$id');
  stdout.writeln('Участник обновлён.');
}

void _deleteParticipant(ParticipantRepository repo, LoggerService logger) {
  stdout.writeln('\nУдалить участника');
  _listParticipants(repo);
  final id = askString('ID участника для удаления: ',
      validator: (v) => validateRequiredText(v, fieldName: 'ID'));
  repo.delete(id);
  logger.log(ActionType.delete, 'Удалён участник ID=$id');
  stdout.writeln('Готово.');
}

void _listEvents(RaceEventRepository repo) {
  final list = repo.getAll();
  if (list.isEmpty) {
    stdout.writeln('Забегов нет.');
    return;
  }
  stdout.writeln('\nЗабеги:');
  for (final e in list) {
    stdout.writeln('  id: ${e.id} | $e');
  }
}

void _addEvent(RaceEventRepository repo, LoggerService logger) {
  stdout.writeln('\nДобавить забег');
  final id = askString('ID: ', validator: (v) => validateRequiredText(v, fieldName: 'ID'));
  final title = askString('Название: ', validator: (v) => validateRequiredText(v, fieldName: 'Название'));
  final desc = askString('Описание: ');
  final fee = askDouble('Взнос (руб): ', validator: (v) => validatePositiveDouble(v, fieldName: 'Взнос'));
  final dist = askInt('Дистанция (метров): ', validator: (v) => validatePositiveInt(v, fieldName: 'Дистанция'));
  final date = askDate('Дата события (2026-06-15 или 2026-06-15T10:00:00): ');
  final maxP = askInt('Макс. участников: ', validator: (v) => validatePositiveInt(v, fieldName: 'Макс. участников'));

  repo.insert(RaceEvent(
    id: id,
    title: title,
    description: desc,
    entryFee: fee,
    distanceMeters: dist,
    eventDate: date,
    maxParticipants: maxP,
  ));
  logger.log(ActionType.add, 'Добавлен забег ID=$id title=$title');
  stdout.writeln('Забег сохранён.');
}

void _updateEvent(RaceEventRepository repo, LoggerService logger) {
  stdout.writeln('\nИзменить забег');
  _listEvents(repo);
  final id = askString('ID забега для изменения: ',
      validator: (v) => validateRequiredText(v, fieldName: 'ID'));
  final existing = repo.getById(id);
  if (existing == null) {
    stdout.writeln('Забег с ID "$id" не найден.');
    logger.log(ActionType.error, 'Забег не найден ID=$id');
    return;
  }
  stdout.writeln('Текущие данные: $existing');
  final title = askString('Новое название [${existing.title}]: ');
  final desc = askString('Новое описание [${existing.description}]: ');
  final feeStr = askString('Новый взнос [${existing.entryFee}]: ');
  final distStr = askString('Новая дистанция (м) [${existing.distanceMeters}]: ');
  final dateStr = askString('Новая дата [${existing.eventDate.toIso8601String().substring(0, 10)}]: ');
  final maxStr = askString('Новый макс. участников [${existing.maxParticipants}]: ');

  repo.update(RaceEvent(
    id: id,
    title: title.isEmpty ? existing.title : title,
    description: desc.isEmpty ? existing.description : desc,
    entryFee: feeStr.isEmpty ? existing.entryFee : (double.tryParse(feeStr.replaceAll(',', '.')) ?? existing.entryFee),
    distanceMeters: distStr.isEmpty ? existing.distanceMeters : (int.tryParse(distStr) ?? existing.distanceMeters),
    eventDate: dateStr.isEmpty ? existing.eventDate : (DateTime.tryParse(dateStr) ?? existing.eventDate),
    maxParticipants: maxStr.isEmpty ? existing.maxParticipants : (int.tryParse(maxStr) ?? existing.maxParticipants),
  ));
  logger.log(ActionType.edit, 'Изменён забег ID=$id');
  stdout.writeln('Забег обновлён.');
}

void _deleteEvent(RaceEventRepository repo, LoggerService logger) {
  stdout.writeln('\nУдалить забег');
  _listEvents(repo);
  final id = askString('ID забега для удаления: ',
      validator: (v) => validateRequiredText(v, fieldName: 'ID'));
  repo.delete(id);
  logger.log(ActionType.delete, 'Удалён забег ID=$id');
  stdout.writeln('Готово.');
}

void _listRegistrations(RegistrationRepository repo) {
  final list = repo.getAll();
  if (list.isEmpty) {
    stdout.writeln('Регистраций нет.');
    return;
  }
  stdout.writeln('\nРегистрации:');
  for (final r in list) {
    stdout.writeln('  $r');
  }
}

void _addRegistration(
  RegistrationRepository repo,
  ParticipantRepository participants,
  RaceEventRepository events,
  LoggerService logger,
) {
  stdout.writeln('\nДобавить регистрацию');
  stdout.writeln('Доступные участники:');
  _listParticipants(participants);
  stdout.writeln('Доступные забеги:');
  _listEvents(events);

  final id = askString('ID регистрации: ', validator: (v) => validateRequiredText(v, fieldName: 'ID'));
  final participantId = askString('ID участника: ', validator: (v) => validateRequiredText(v, fieldName: 'ID участника'));
  final eventId = askString('ID забега: ', validator: (v) => validateRequiredText(v, fieldName: 'ID забега'));
  final bibStr = askString('Нагрудный номер (или Enter для пропуска): ');
  final payment = askString('Статус оплаты (pending/paid/refunded) [pending]: ');

  repo.insert(Registration(
    id: id,
    registeredAt: DateTime.now(),
    participantId: participantId,
    eventId: eventId,
    bibNumber: bibStr.isEmpty ? null : int.tryParse(bibStr),
    paymentStatus: payment.isEmpty ? 'pending' : payment,
  ));
  logger.log(ActionType.add, 'Добавлена регистрация ID=$id participantId=$participantId eventId=$eventId');
  stdout.writeln('Регистрация сохранена.');
}

void _updateRegistration(RegistrationRepository repo, LoggerService logger) {
  stdout.writeln('\nИзменить регистрацию');
  _listRegistrations(repo);
  final id = askString('ID регистрации для изменения: ',
      validator: (v) => validateRequiredText(v, fieldName: 'ID'));
  final existing = repo.getById(id);
  if (existing == null) {
    stdout.writeln('Регистрация с ID "$id" не найдена.');
    logger.log(ActionType.error, 'Регистрация не найдена ID=$id');
    return;
  }
  stdout.writeln('Текущие данные: $existing');
  final bibStr = askString('Новый нагрудный номер [${existing.bibNumber ?? "-"}]: ');
  final payment = askString('Новый статус оплаты [${existing.paymentStatus}]: ');

  repo.update(Registration(
    id: id,
    registeredAt: existing.registeredAt,
    participantId: existing.participantId,
    eventId: existing.eventId,
    bibNumber: bibStr.isEmpty ? existing.bibNumber : int.tryParse(bibStr),
    paymentStatus: payment.isEmpty ? existing.paymentStatus : payment,
  ));
  logger.log(ActionType.edit, 'Изменена регистрация ID=$id');
  stdout.writeln('Регистрация обновлена.');
}

void _deleteRegistration(RegistrationRepository repo, LoggerService logger) {
  stdout.writeln('\nУдалить регистрацию');
  _listRegistrations(repo);
  final id = askString('ID регистрации для удаления: ',
      validator: (v) => validateRequiredText(v, fieldName: 'ID'));
  repo.delete(id);
  logger.log(ActionType.delete, 'Удалена регистрация ID=$id');
  stdout.writeln('Готово.');
}

void _listResults(RaceResultRepository repo) {
  final list = repo.getAll();
  if (list.isEmpty) {
    stdout.writeln('Результатов нет.');
    return;
  }
  stdout.writeln('\nРезультаты:');
  for (final r in list) {
    stdout.writeln('  $r');
  }
}

void _addResult(RaceResultRepository repo, RegistrationRepository registrations, LoggerService logger) {
  stdout.writeln('\nДобавить результат');
  stdout.writeln('Доступные регистрации:');
  _listRegistrations(registrations);

  final id = askString('ID результата: ', validator: (v) => validateRequiredText(v, fieldName: 'ID'));
  final regId = askString('ID регистрации: ', validator: (v) => validateRequiredText(v, fieldName: 'ID регистрации'));
  final timeStr = askString('Финишное время в секундах (или Enter для пропуска): ');
  final overallStr = askString('Общее место (или Enter): ');
  final catStr = askString('Место в категории (или Enter): ');
  final status = askString('Статус (finished/dnf/dns) [finished]: ');

  repo.insert(RaceResult(
    id: id,
    registrationId: regId,
    finishTimeSeconds: timeStr.isEmpty ? null : int.tryParse(timeStr),
    overallPlace: overallStr.isEmpty ? null : int.tryParse(overallStr),
    categoryPlace: catStr.isEmpty ? null : int.tryParse(catStr),
    status: status.isEmpty ? 'finished' : status,
  ));
  logger.log(ActionType.add, 'Добавлен результат ID=$id registrationId=$regId');
  stdout.writeln('Результат сохранён.');
}

void _updateResult(RaceResultRepository repo, LoggerService logger) {
  stdout.writeln('\nИзменить результат');
  _listResults(repo);
  final id = askString('ID результата для изменения: ',
      validator: (v) => validateRequiredText(v, fieldName: 'ID'));
  final existing = repo.getById(id);
  if (existing == null) {
    stdout.writeln('Результат с ID "$id" не найден.');
    logger.log(ActionType.error, 'Результат не найден ID=$id');
    return;
  }
  stdout.writeln('Текущие данные: $existing');
  final timeStr = askString('Новое время (сек) [${existing.finishTimeSeconds ?? "-"}]: ');
  final overallStr = askString('Новое общее место [${existing.overallPlace ?? "-"}]: ');
  final catStr = askString('Новое место в категории [${existing.categoryPlace ?? "-"}]: ');
  final status = askString('Новый статус [${existing.status}]: ');

  repo.update(RaceResult(
    id: id,
    registrationId: existing.registrationId,
    finishTimeSeconds: timeStr.isEmpty ? existing.finishTimeSeconds : int.tryParse(timeStr),
    overallPlace: overallStr.isEmpty ? existing.overallPlace : int.tryParse(overallStr),
    categoryPlace: catStr.isEmpty ? existing.categoryPlace : int.tryParse(catStr),
    status: status.isEmpty ? existing.status : status,
  ));
  logger.log(ActionType.edit, 'Изменён результат ID=$id');
  stdout.writeln('Результат обновлён.');
}

void _deleteResult(RaceResultRepository repo, LoggerService logger) {
  stdout.writeln('\nУдалить результат');
  _listResults(repo);
  final id = askString('ID результата для удаления: ',
      validator: (v) => validateRequiredText(v, fieldName: 'ID'));
  repo.delete(id);
  logger.log(ActionType.delete, 'Удалён результат ID=$id');
  stdout.writeln('Готово.');
}

void _printAll(
  ParticipantRepository participants,
  RaceEventRepository events,
  RegistrationRepository registrations,
  RaceResultRepository results,
) {
  stdout.writeln('\nВСЯ БАЗА ДАННЫХ');
  stdout.writeln('\nУчастники:');
  _listParticipants(participants);
  stdout.writeln('\nЗабеги:');
  _listEvents(events);
  stdout.writeln('\nРегистрации:');
  _listRegistrations(registrations);
  stdout.writeln('\nРезультаты:');
  _listResults(results);
}

void _showLogs(LoggerService logger) {
  logger.log(ActionType.viewLogs, 'Просмотр логов');
  stdout.writeln('\nПоследние 20 записей из logs.txt:');
  final lines = logger.getLastLines(20);
  if (lines.isEmpty) {
    stdout.writeln('Лог пуст.');
    return;
  }
  for (final line in lines) {
    stdout.writeln(line);
  }
}

Future<void> _runReport(
  ParticipantRepository participants,
  RaceEventRepository events,
  RegistrationRepository registrations,
  RaceResultRepository results,
  LoggerService logger,
) async {
  stdout.writeln('\nОтчёт генерируется...');
  logger.log(ActionType.report, 'Запущена генерация отчёта');

  final pMaps = participants.getAll().map((p) => p.toMap()).toList();
  final eMaps = events.getAll().map((e) => e.toMap()).toList();
  final rMaps = registrations.getAll().map((r) => r.toMap()).toList();
  final resMaps = results.getAll().map((r) => r.toMap()).toList();

  final report = await generateReport(
    participants: pMaps,
    events: eMaps,
    registrations: rMaps,
    results: resMaps,
  );

  stdout.writeln('''
ИТОГОВЫЙ ОТЧЁТ

  Участников в базе:      ${report.totalParticipants}
  Забегов в базе:         ${report.totalEvents}
  Регистраций:            ${report.totalRegistrations}
    из них оплачено:      ${report.paidCount}
    ожидают оплаты:       ${report.pendingCount}
  Результатов:            ${report.totalResults}
    финишировали:         ${report.finishedCount}
    не финишировали (DNF):${report.dnfCount}
  Лучшее время финиша:    ${report.fastestTime ?? "нет данных"}
  Средний взнос:          ${report.avgEntryFee.toStringAsFixed(2)} руб
''');

  logger.log(ActionType.report, 'Отчёт сгенерирован: участников=${report.totalParticipants} забегов=${report.totalEvents}');
}
