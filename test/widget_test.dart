import 'package:flutter_test/flutter_test.dart';
import 'package:urclinic_patient_app/core/utils/arabic_digits.dart';

void main() {
  test('arDigits converts western digits', () {
    expect('5:30 ١٢٤٨'.arDigits, '٥:٣٠ ١٢٤٨');
    expect(24.arDigits, '٢٤');
  });
}
