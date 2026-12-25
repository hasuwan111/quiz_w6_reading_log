import 'config.dart';

/// Title is required and at least [minTitle] characters after trim.
/// Return an error message, or null when the value is valid.
String? validateTitle(String? v) {
  final text = v?.trim() ?? '';
  if (text.isEmpty) return 'กรุณากรอกชื่อหนังสือ';
  if (text.length < minTitle) {
    return 'ชื่อหนังสือต้องยาวอย่างน้อย $minTitle ตัวอักษร';
  }
  return null;
}

/// Pages is a whole number from 1 to [maxPages].
String? validatePages(String? v) {
  final text = v?.trim() ?? '';
  if (text.isEmpty) return 'กรุณากรอกจำนวนหน้า';
  final pages = int.tryParse(text);
  if (pages == null) return 'กรุณากรอกจำนวนเต็มเท่านั้น';
  if (pages < 1 || pages > maxPages) {
    return 'จำนวนหน้าต้องอยู่ระหว่าง 1–$maxPages หน้า';
  }
  return null;
}

// Used so the import is not reported as unused before you write the code.
String limitsText() => 'ชื่อ ≥ $minTitle ตัวอักษร · 1–$maxPages หน้า';
