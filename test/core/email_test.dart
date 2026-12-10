import 'package:flutter_test/flutter_test.dart';
import 'package:musctogo/core/email.dart';

void main() {
  test('normalise en minuscules sans espaces', () {
    expect(Emails.normalize('  Kossi.Agbeko@Gmail.com '), 'kossi.agbeko@gmail.com');
  });

  test('refuse les adresses invalides', () {
    for (final input in ['', 'kossi', 'kossi@', '@gmail.com', 'kossi@gmail', 'ko ssi@gmail.com']) {
      expect(Emails.normalize(input), isNull, reason: input);
    }
  });
}
