String? validateRequiredText(String? value, {String fieldName = 'Поле'}) {
  if (value == null || value.trim().isEmpty) {
    return '$fieldName не может быть пустым.';
  }
  return null;
}
