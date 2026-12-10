import 'package:flutter_test/flutter_test.dart';
import 'package:study_planner/providers/app_auth_provider.dart';
import 'package:study_planner/utils/auth_errors.dart';

import 'fakes.dart';

void main() {
  late FakeAuthRepository repository;
  late AppAuthProvider provider;

  setUp(() {
    repository = FakeAuthRepository();
    provider = AppAuthProvider(repository);
  });

  tearDown(() => provider.dispose());

  test('login with wrong details returns false and shows a friendly message', () async {
    // Arrange
    repository.loginErrorMessage = friendlyAuthMessage('invalid-credential');

    // Act
    final success = await provider.login('student@test.com', 'wrongpass');

    // Assert
    expect(success, isFalse);
    expect(provider.errorMessage, 'Email or password is incorrect.');
    expect(provider.isLoading, isFalse);
  });

  test('a signed-in student profile becomes the current user', () async {
    // Arrange
    repository.emitUid('student1');
    await Future<void>.delayed(Duration.zero);

    // Act
    repository.emitUser(testStudent);
    await Future<void>.delayed(Duration.zero);

    // Assert
    expect(provider.isCheckingSession, isFalse);
    expect(provider.currentUser?.uid, 'student1');
    expect(provider.currentUser?.isAdmin, isFalse);
  });

  test('logging out clears the current user', () async {
    // Arrange
    repository.emitUid('student1');
    await Future<void>.delayed(Duration.zero);
    repository.emitUser(testStudent);
    await Future<void>.delayed(Duration.zero);

    // Act
    await provider.logout();
    await Future<void>.delayed(Duration.zero);

    // Assert
    expect(provider.currentUser, isNull);
  });

  test('friendlyAuthMessage gives a fallback message for unknown codes', () {
    // Arrange
    const code = 'some-new-error';

    // Act
    final message = friendlyAuthMessage(code);

    // Assert
    expect(message, 'Something went wrong. Please try again.');
  });
}
