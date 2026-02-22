import 'package:flutter_test/flutter_test.dart';
import 'package:swarm_core/swarm_core.dart';

void main() {
  group('Result', () {
    group('Ok', () {
      test('isOk returns true', () {
        const result = Ok<int, String>(42);
        expect(result.isOk, isTrue);
        expect(result.isErr, isFalse);
      });

      test('valueOrNull returns the value', () {
        const result = Ok<int, String>(42);
        expect(result.valueOrNull, 42);
      });

      test('errorOrNull returns null', () {
        const result = Ok<int, String>(42);
        expect(result.errorOrNull, isNull);
      });

      test('valueOr returns the value ignoring fallback', () {
        const result = Ok<int, String>(42);
        expect(result.valueOr(0), 42);
      });

      test('map transforms the value', () {
        const result = Ok<int, String>(5);
        final mapped = result.map((v) => v * 2);
        expect(mapped, const Ok<int, String>(10));
      });

      test('mapErr leaves Ok unchanged', () {
        const result = Ok<int, String>(5);
        final mapped = result.mapErr((e) => 42);
        expect(mapped, const Ok<int, int>(5));
      });

      test('flatMap chains Ok results', () {
        const result = Ok<int, String>(5);
        final chained = result.flatMap((v) => Ok<String, String>('value: $v'));
        expect(chained, const Ok<String, String>('value: 5'));
      });

      test('fold calls onOk', () {
        const result = Ok<int, String>(10);
        final output = result.fold((v) => 'ok:$v', (e) => 'err:$e');
        expect(output, 'ok:10');
      });

      test('equality works', () {
        expect(const Ok<int, String>(1), const Ok<int, String>(1));
        expect(const Ok<int, String>(1), isNot(const Ok<int, String>(2)));
      });

      test('toString is descriptive', () {
        expect(const Ok<int, String>(42).toString(), contains('42'));
      });
    });

    group('Err', () {
      test('isErr returns true', () {
        const result = Err<int, String>('oops');
        expect(result.isErr, isTrue);
        expect(result.isOk, isFalse);
      });

      test('errorOrNull returns the error', () {
        const result = Err<int, String>('oops');
        expect(result.errorOrNull, 'oops');
      });

      test('valueOrNull returns null', () {
        const result = Err<int, String>('oops');
        expect(result.valueOrNull, isNull);
      });

      test('valueOr returns the fallback', () {
        const result = Err<int, String>('oops');
        expect(result.valueOr(99), 99);
      });

      test('map leaves Err unchanged', () {
        const result = Err<int, String>('bad');
        final mapped = result.map((v) => v * 2);
        expect(mapped, const Err<int, String>('bad'));
      });

      test('mapErr transforms the error', () {
        const result = Err<int, String>('bad');
        final mapped = result.mapErr((e) => e.toUpperCase());
        expect(mapped, const Err<int, String>('BAD'));
      });

      test('flatMap leaves Err unchanged', () {
        const result = Err<int, String>('bad');
        final chained = result.flatMap((v) => const Ok<String, String>('ok'));
        expect(chained, const Err<String, String>('bad'));
      });

      test('fold calls onErr', () {
        const result = Err<int, String>('fail');
        final output = result.fold((v) => 'ok:$v', (e) => 'err:$e');
        expect(output, 'err:fail');
      });

      test('equality works', () {
        expect(
          const Err<int, String>('x'),
          const Err<int, String>('x'),
        );
        expect(
          const Err<int, String>('x'),
          isNot(const Err<int, String>('y')),
        );
      });
    });
  });

  group('AppException', () {
    test('message is set', () {
      const e = AppException('Something went wrong');
      expect(e.message, 'Something went wrong');
    });

    test('cause is optional', () {
      const e = AppException('Error');
      expect(e.cause, isNull);
    });

    test('cause can be set', () {
      final cause = Exception('root');
      final e = AppException('Wrapped', cause: cause);
      expect(e.cause, cause);
    });

    test('toString contains message', () {
      const e = AppException('Test error');
      expect(e.toString(), contains('Test error'));
    });

    test('NetworkException is an AppException', () {
      const e = NetworkException('Timeout');
      expect(e, isA<AppException>());
      expect(e.message, 'Timeout');
    });

    test('ValidationException exposes field', () {
      const e = ValidationException('Required', field: 'email');
      expect(e.field, 'email');
    });

    test('NotFoundException is an AppException', () {
      expect(const NotFoundException('Not found'), isA<AppException>());
    });

    test('UnauthorizedException is an AppException', () {
      expect(
        const UnauthorizedException('Unauthorized'),
        isA<AppException>(),
      );
    });
  });

  group('AppLogger', () {
    test('minimumLevel can be changed', () {
      AppLogger.minimumLevel = LogLevel.error;
      expect(AppLogger.minimumLevel, LogLevel.error);
      AppLogger.minimumLevel = LogLevel.debug; // restore
    });

    test('all log methods complete without throwing', () {
      expect(
        () {
          AppLogger.debug('debug message');
          AppLogger.info('info message');
          AppLogger.warn('warn message');
          AppLogger.error('error message');
        },
        returnsNormally,
      );
    });

    test('LogLevel enum has all required values', () {
      expect(LogLevel.values, contains(LogLevel.debug));
      expect(LogLevel.values, contains(LogLevel.info));
      expect(LogLevel.values, contains(LogLevel.warn));
      expect(LogLevel.values, contains(LogLevel.error));
    });
  });
}
