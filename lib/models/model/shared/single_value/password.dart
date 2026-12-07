import 'package:darzi_nearby/models/models.dart';

class Password extends SingleValue {
  final String value;
  Password(dynamic value) : value = _getValue(value);
  static final emppty = Password('');

  /// Firebase Authentication requires at least 6 characters.
  static const int minLength = 6;

  @override
  String? get isValid {
    if (value.isEmpty) return "Please enter password";
    if (value.length < minLength) {
      return "Password must be at least $minLength characters long";
    }
    return null;
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Password &&
          runtimeType == other.runtimeType &&
          value == other.value;

  @override
  int get hashCode => value.hashCode;

  static _getValue(dynamic value) {
    if (value is List<String> && value.isNotEmpty) value = value[0];

    if (value is String) {
      value = value.trim();
      return value;
    } else if (value is Password) {
      return value.value;
    }
    return '';
  }

  String get match => value == '' ? '' : value;

  @override
  toString() {
    return value;
  }
}
