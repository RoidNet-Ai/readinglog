import 'package:flutter_test/flutter_test.dart';

import 'package:readinglog/core/l10n.dart';

// The counted phrase(s) that were built by hand. Each key is read at 1, 2, 3, 5
// and 11: the dual and the eleven-and-up form are the two a hand-written
// sentence gets wrong, and a two-test suite misses both.
void main() {
  String ar(String key, int n) => countedNoun(true, key, n);

  group('booksCount', () {
    test('1', () {
      expect(ar('booksCount', 1), 'كتاب واحد');
      expect(countedNoun(false, 'booksCount', 1), '1 book');
    });
    test('2', () => expect(ar('booksCount', 2), 'كتابان'));
    test('3', () => expect(ar('booksCount', 3), '3 كتب'));
    test('5', () => expect(ar('booksCount', 5), '5 كتب'));
    test('11', () => expect(ar('booksCount', 11), '11 كتاباً'));
  });
  test('no two Arabic counts in a row read the same', () {
    for (final key in ['booksCount']) {
      expect(ar(key, 2), isNot(ar(key, 3)), reason: '$key reads the same at 2 and 3');
      expect(ar(key, 3), isNot(ar(key, 11)), reason: '$key reads the same at 3 and 11');
    }
  });
}
