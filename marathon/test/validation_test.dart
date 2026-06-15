import 'package:test/test.dart';
import 'package:marathon/marathon.dart';

void main() {
  group('validateRequiredText', () {
    test('null - ошибка', () => expect(validateRequiredText(null), isNotNull));
    test('пустая строка - ошибка', () => expect(validateRequiredText(''), isNotNull));
    test('пробелы - ошибка', () => expect(validateRequiredText('   '), isNotNull));
    test('непустая строка - успех', () => expect(validateRequiredText('Иван'), isNull));
    test('строка с пробелами вокруг - успех', () => expect(validateRequiredText('  текст  '), isNull));
  });

  group('validatePositiveDouble', () {
    test('null - ошибка', () => expect(validatePositiveDouble(null), isNotNull));
    test('пустая - ошибка', () => expect(validatePositiveDouble(''), isNotNull));
    test('не число - ошибка', () => expect(validatePositiveDouble('abc'), isNotNull));
    test('0 - ошибка', () => expect(validatePositiveDouble('0'), isNotNull));
    test('отрицательное - ошибка', () => expect(validatePositiveDouble('-5'), isNotNull));
    test('положительное - успех', () => expect(validatePositiveDouble('1500.50'), isNull));
    test('запятая вместо точки - успех', () => expect(validatePositiveDouble('1500,50'), isNull));
  });

  group('validatePositiveInt', () {
    test('null - ошибка', () => expect(validatePositiveInt(null), isNotNull));
    test('0 - ошибка', () => expect(validatePositiveInt('0'), isNotNull));
    test('отрицательное - ошибка', () => expect(validatePositiveInt('-10'), isNotNull));
    test('дробное - ошибка', () => expect(validatePositiveInt('3.5'), isNotNull));
    test('положительное целое - успех', () => expect(validatePositiveInt('42'), isNull));
  });

  group('validateDate', () {
    test('null - ошибка', () => expect(validateDate(null), isNotNull));
    test('пустая - ошибка', () => expect(validateDate(''), isNotNull));
    test('невалидная дата - ошибка', () => expect(validateDate('не-дата'), isNotNull));
    test('YYYY-MM-DD - успех', () => expect(validateDate('2026-06-15'), isNull));
    test('ISO8601 - успех', () => expect(validateDate('2026-06-15T10:00:00'), isNull));
    test('несуществующая дата - ошибка', () => expect(validateDate('2026-13-45'), isNotNull));
  });
}
