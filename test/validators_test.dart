import 'package:flutter_test/flutter_test.dart';
import 'package:study_planner/utils/validators.dart';

void main() {
  group('validateEmail', () {
    test('returns an error when the email has no @ sign', () {
      // Arrange
      const input = 'student.example.com';

      // Act
      final result = validateEmail(input);

      // Assert
      expect(result, 'Please enter a valid email');
    });

    test('returns null for a correctly formatted email', () {
      // Arrange
      const input = 'student@nulondon.ac.uk';

      // Act
      final result = validateEmail(input);

      // Assert
      expect(result, isNull);
    });
  });

  group('validatePassword', () {
    test('rejects a password shorter than six characters', () {
      // Arrange
      const input = '12345';

      // Act
      final result = validatePassword(input);

      // Assert
      expect(result, 'Password must be at least 6 characters');
    });
  });

  group('validateWeeklyGoal', () {
    test('rejects zero, text and numbers above fifty', () {
      // Arrange
      const inputs = ['0', 'abc', '51'];

      // Act
      final results = inputs.map(validateWeeklyGoal).toList();

      // Assert
      expect(results, everyElement(isNotNull));
    });

    test('accepts a goal inside the allowed range', () {
      // Arrange
      const input = '7';

      // Act
      final result = validateWeeklyGoal(input);

      // Assert
      expect(result, isNull);
    });
  });
}
