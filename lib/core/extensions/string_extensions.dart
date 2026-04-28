extension StringExtensions on String {
  bool get isValidPhone => RegExp(r'^(01)[0-9]{9}$').hasMatch(replaceAll(' ', ''));
  bool get isValidEmail => RegExp(r'^[a-zA-Z0-9.]+@[a-zA-Z0-9]+\.[a-zA-Z]+').hasMatch(this);
  String get toWhatsappNumber {
    var num = replaceAll(RegExp(r'[^0-9]'), '');
    if (num.startsWith('0')) num = '2$num';
    return num;
  }
}

extension DoubleExtensions on double {
  String get toDistanceLabel {
    if (this < 1) return '${(this * 1000).toInt()} م';
    return '${toStringAsFixed(1)} كم';
  }
}
