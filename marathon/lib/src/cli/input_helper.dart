import 'dart:io';

String askString(String label, {String? Function(String?)? validator}) {
  while (true) {
    stdout.write(label);
    final value = stdin.readLineSync()?.trim() ?? '';
    if (validator != null) {
      final error = validator(value);
      if (error != null) {
        stdout.writeln('  Ошибка: $error');
        continue;
      }
    }
    return value;
  }
}

int askInt(String label, {String? Function(String?)? validator}) {
  while (true) {
    final raw = askString(label, validator: validator);
    final parsed = int.tryParse(raw);
    if (parsed == null) {
      stdout.writeln('  Ошибка: введите целое число.');
      continue;
    }
    return parsed;
  }
}

double askDouble(String label, {String? Function(String?)? validator}) {
  while (true) {
    final raw = askString(label, validator: validator);
    final parsed = double.tryParse(raw.replaceAll(',', '.'));
    if (parsed == null) {
      stdout.writeln('  Ошибка: введите число.');
      continue;
    }
    return parsed;
  }
}

DateTime askDate(String label) {
  while (true) {
    stdout.write(label);
    final raw = stdin.readLineSync()?.trim() ?? '';
    try {
      return DateTime.parse(raw);
    } catch (_) {
      stdout.writeln('  Ошибка: неверный формат даты. Пример: 2026-06-15 или 2026-06-15T10:00:00');
    }
  }
}
