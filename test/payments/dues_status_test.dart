import 'package:flutter_test/flutter_test.dart';
import 'package:musctogo/features/payments/domain/dues_status.dart';

void main() {
  final now = DateTime.utc(2026, 12, 10, 12);

  test('statut de cotisation', () {
    expect(duesStatus(paidUntil: null, now: now), DuesStatus.toPay);
    expect(duesStatus(paidUntil: DateTime.utc(2027, 1, 1), now: now), DuesStatus.upToDate);
    expect(duesStatus(paidUntil: DateTime.utc(2026, 12, 1), now: now), DuesStatus.late);
    expect(duesStatus(paidUntil: now, now: now), DuesStatus.late);
  });

  test("jours avant l'échéance", () {
    expect(daysUntilDue(paidUntil: null, now: now), isNull);
    expect(daysUntilDue(paidUntil: now.add(const Duration(days: 7)), now: now), 7);
    expect(daysUntilDue(paidUntil: now.subtract(const Duration(days: 3)), now: now), -3);
  });
}
