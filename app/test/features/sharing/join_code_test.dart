import 'package:flutter_test/flutter_test.dart';
import 'package:sooner/features/sharing/domain/join_code.dart';

void main() {
  group('the unambiguous alphabet', () {
    test('excludes the characters people misread', () {
      // No 0/O, no 1/I/L — these codes get read aloud and typed from
      // screenshots (backend-design.md §10.2).
      expect(JoinCode.alphabet, isNot(contains('0')));
      expect(JoinCode.alphabet, isNot(contains('O')));
      expect(JoinCode.alphabet, isNot(contains('1')));
      expect(JoinCode.alphabet, isNot(contains('I')));
      expect(
        JoinCode.alphabet,
        isNot(contains('L')),
        reason: 'L reads as 1; excluded per backend-design.md §10.2.1',
      );
    });

    test('matches the Postgres check constraint [A-HJKMNP-Z2-9]', () {
      // Deliberately spells out J, K, M, N rather than J-N: the range form
      // admits L, which is what the constraint used to get wrong.
      final pattern = RegExp(r'^[A-HJKMNP-Z2-9]+$');
      expect(pattern.hasMatch(JoinCode.alphabet), isTrue);
    });

    test('is exactly the 31 symbols the server mints from', () {
      // Kept as a literal so a change on either side of the wire fails here
      // rather than at a user's 404 (backend-design.md §10.2.1).
      expect(JoinCode.alphabet, 'ABCDEFGHJKMNPQRSTUVWXYZ23456789');
      expect(JoinCode.alphabet.length, 31);
    });

    test('gives ~887 million combinations at six characters', () {
      final combinations = BigInt.from(JoinCode.alphabet.length)
          .pow(JoinCode.length);
      expect(combinations, BigInt.from(887503681));
    });
  });

  group('parsing', () {
    test('accepts a well-formed code', () {
      expect(JoinCode.tryParse('ABC234'), isNotNull);
    });

    test('normalises lowercase, whitespace and the display hyphen', () {
      expect(JoinCode.tryParse('  abc-234 ')?.raw, 'ABC234');
    });

    test('rejects the wrong length', () {
      expect(JoinCode.tryParse('ABC23'), isNull);
      expect(JoinCode.tryParse('ABC2345'), isNull);
      expect(JoinCode.tryParse(''), isNull);
    });

    test('rejects characters outside the alphabet', () {
      expect(
        JoinCode.tryParse('ABC01O'),
        isNull,
        reason: 'contains 0, 1 and O',
      );
      expect(JoinCode.tryParse('ABC!23'), isNull);
      expect(JoinCode.tryParse('ABCIJK'), isNull, reason: 'contains I');
      expect(JoinCode.tryParse('ABCLMN'), isNull, reason: 'contains L');
    });
  });

  group('display', () {
    test('groups for legibility', () {
      expect(JoinCode.tryParse('ABC234')?.formatted, 'ABC-234');
    });

    test('the grouped form round-trips back through the parser', () {
      final code = JoinCode.tryParse('XYZ789')!;
      expect(JoinCode.tryParse(code.formatted)?.raw, code.raw);
    });
  });
}
