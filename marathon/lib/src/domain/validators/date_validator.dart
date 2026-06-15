String? validateDate(String? value, {String fieldName = 'Дата'}) {
  if (value == null || value.trim().isEmpty) {
    return '$fieldName не может быть пустой.';
  }
  try {
    DateTime.parse(value.trim());
    return null;
  } catch (_) {
    return '$fieldName имеет неверный формат. Используйте: 2026-06-15 или 2026-06-15T10:00:00';
  }
}
