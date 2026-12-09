import 'package:flutter_test/flutter_test.dart';
import 'package:musctogo/core/phone.dart';

void main() {
  test('normalise les numéros togolais saisis de plusieurs façons', () {
    for (final input in ['90112233', '90 11 22 33', '+228 90-11-22-33', '0022890112233', '(+228) 90.11.22.33']) {
      expect(PhoneNumbers.normalize(input), '+22890112233', reason: input);
    }
  });

  test('accepte un numéro étranger au format international', () {
    expect(PhoneNumbers.normalize('+33 6 12 34 56 78'), '+33612345678');
  });

  test('refuse les saisies invalides', () {
    for (final input in ['', '9011223', '901122334', '+2289011223', 'abc', '+0123456789']) {
      expect(PhoneNumbers.normalize(input), isNull, reason: input);
    }
  });

  test('affiche un numéro togolais par paires', () {
    expect(PhoneNumbers.format('+22890112233'), '+228 90 11 22 33');
    expect(PhoneNumbers.format('+33612345678'), '+33612345678');
  });
}
