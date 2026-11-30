import 'package:challenge_netforemost/core/error/failures.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const failures = <Failure>[
    NetworkFailure(),
    TimeoutFailure(),
    BadRequestFailure(),
    InvalidApiKeyFailure(),
    LocationNotFoundFailure(),
    ServerFailure(),
    ParsingFailure(),
    UnexpectedFailure(),
  ];

  group('default messages', () {
    for (final failure in failures) {
      test('${failure.runtimeType} has a user-facing message', () {
        expect(failure.message.trim(), isNotEmpty);
        // Messages are for end users: no technical HTTP jargon.
        expect(failure.message, isNot(contains('HTTP')));
      });
    }

    test('each failure type has its own message', () {
      expect(failures.map((failure) => failure.message).toSet(), hasLength(8));
    });
  });

  group('equality', () {
    test('same type and message are equal', () {
      expect(const NetworkFailure(), const NetworkFailure());
      expect(
        const ServerFailure('Maintenance'),
        const ServerFailure('Maintenance'),
      );
    });

    test('a custom message overrides the default one', () {
      const failure = InvalidApiKeyFailure('Key expired');

      expect(failure.message, 'Key expired');
      expect(failure, isNot(const InvalidApiKeyFailure()));
    });

    test('different types with the same message are not equal', () {
      expect(const NetworkFailure('Oops'), isNot(const TimeoutFailure('Oops')));
    });
  });
}
