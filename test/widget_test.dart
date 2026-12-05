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
    const sheets = {
      'F1-Me',
      'F1-Dependant',
      'G2-CancelConfirm',
      'I3-DeleteConfirm',
      'H5-RelationOpen',
    };
    for (final s in demoCatalog.values) {
      for (final l in s.links) {
        expect(
          DemoNav.locations.containsKey(l.target) || sheets.contains(l.target),
          isTrue,
          reason: 'no route for ${l.target}',
        );
      }
    }
  });
}
