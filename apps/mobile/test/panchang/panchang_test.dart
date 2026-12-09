import 'package:flutter_test/flutter_test.dart';
import 'package:tirth_now/features/panchang/data/panchang.dart';

void main() {
  test('new moon of 9 Dec 2026 gives Shukla Pratipada, Margashirsha', () {
    final p = panchangFor(DateTime(2026, 12, 9));
    expect(p.tithi.index, 0);
    expect(p.monthIndex, 8);
    expect(p.sunrise.hour * 60 + p.sunrise.minute, inInclusiveRange(85, 95)); // ~07:00 IST
    expect(p.weekday, 3);
  });

  test('24 Dec 2026 is Purnima', () {
    final p = panchangFor(DateTime(2026, 12, 23));
    final q = panchangFor(DateTime(2026, 12, 24));
    // Purnima starts after sunrise on the 23rd and is over by sunrise on the 24th.
    expect(p.tithi.index, 13);
    expect(q.tithi.index, 15);
    expect(p.tithi.endsAt.isBefore(q.sunrise), isTrue);
  });
}
