import 'dart:io';
import 'package:test/test.dart';
import 'package:marathon/marathon.dart';

void main() {
  group('LoggerService', () {
    late File testLog;

    setUp(() {
      testLog = File('test_logs.txt');
      if (testLog.existsSync()) testLog.deleteSync();
    });

    tearDown(() {
      if (testLog.existsSync()) testLog.deleteSync();
    });

    test('getLastLines возвращает пустой список если файл не существует', () {
      final logger = LoggerService();
      expect(logger.getLastLines(10), isEmpty);
    });

    test('getLastLines читает существующий файл', () {
      final file = File('logs.txt');
      final existed = file.existsSync();
      final backup = existed ? file.readAsStringSync() : null;

      file.writeAsStringSync('строка1\nстрока2\nстрока3\n');
      final logger = LoggerService();
      final lines = logger.getLastLines(2);
      expect(lines.length, equals(2));
      expect(lines.last, equals('строка3'));

      if (backup != null) {
        file.writeAsStringSync(backup);
      } else {
        file.deleteSync();
      }
    });

    test('ActionType все значения присутствуют', () {
      expect(ActionType.values.length, equals(11));
    });
  });
}
