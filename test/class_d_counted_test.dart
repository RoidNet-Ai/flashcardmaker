import 'package:flutter_test/flutter_test.dart';

import 'package:flashcardmaker/core/l10n.dart';

// The counted phrase(s) that were built by hand. Each key is read at 1, 2, 3, 5
// and 11: the dual and the eleven-and-up form are the two a hand-written
// sentence gets wrong, and a two-test suite misses both.
void main() {
  String ar(String key, int n) => countedNoun(true, key, n);

  group('cardsCount', () {
    test('1', () {
      expect(ar('cardsCount', 1), 'بطاقة واحدة');
      expect(countedNoun(false, 'cardsCount', 1), '1 card');
    });
    test('2', () => expect(ar('cardsCount', 2), 'بطاقتان'));
    test('3', () => expect(ar('cardsCount', 3), '3 بطاقات'));
    test('5', () => expect(ar('cardsCount', 5), '5 بطاقات'));
    test('11', () => expect(ar('cardsCount', 11), '11 بطاقةً'));
  });
  test('no two Arabic counts in a row read the same', () {
    for (final key in ['cardsCount']) {
      expect(ar(key, 2), isNot(ar(key, 3)), reason: '$key reads the same at 2 and 3');
      expect(ar(key, 3), isNot(ar(key, 11)), reason: '$key reads the same at 3 and 11');
    }
  });
}
