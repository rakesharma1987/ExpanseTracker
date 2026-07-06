/// Small helpers for reading a single aggregate value (count/sum) out of a
/// raw query result row, used across repositories.
class SqlUtils {
  SqlUtils._();

  static int? firstIntValue(List<Map<String, Object?>> rows) {
    if (rows.isEmpty) return null;
    final value = rows.first.values.first;
    if (value == null) return null;
    return value is int ? value : (value as num).toInt();
  }

  static double firstDoubleValue(List<Map<String, Object?>> rows) {
    if (rows.isEmpty) return 0.0;
    final value = rows.first.values.first;
    if (value == null) return 0.0;
    return (value as num).toDouble();
  }
}
