import 'package:flutter_test/flutter_test.dart';
import 'package:urclinic_patient_app/core/utils/arabic_digits.dart';
import 'package:urclinic_patient_app/dev/demo_catalog.g.dart';
import 'package:urclinic_patient_app/dev/demo_nav.dart';

void main() {
  test('arDigits converts western digits', () {
    expect('5:30 ١٢٤٨'.arDigits, '٥:٣٠ ١٢٤٨');
    expect(24.arDigits, '٢٤');
  });

  test('every demo link target has a route or a sheet', () {
    for (final s in demoCatalog.values) {
      for (final l in s.links) {
        expect(
          DemoNav.locations.containsKey(l.target) ||
              DemoNav.sheetHosts.containsKey(l.target),
          isTrue,
          reason: 'no route for ${l.target}',
        );
      }
    }
  });
}
