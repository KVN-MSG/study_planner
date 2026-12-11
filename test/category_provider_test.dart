import 'package:flutter_test/flutter_test.dart';
import 'package:study_planner/models/app_user.dart';
import 'package:study_planner/models/module_category.dart';
import 'package:study_planner/providers/category_provider.dart';

import 'fakes.dart';

// Stream events are delivered asynchronously, so wait for them to arrive.
Future<void> flush() => Future<void>.delayed(Duration.zero);

const sampleCategories = [
  ModuleCategory(id: 'c1', name: 'LDSCI6206'),
  ModuleCategory(id: 'c2', name: 'Software Engineering'),
];

void main() {
  late FakeCategoryRepository repository;
  late CategoryProvider provider;

  setUp(() {
    repository = FakeCategoryRepository();
    provider = CategoryProvider(repository);
  });

  tearDown(() => provider.dispose());

  group('loading categories', () {
    test('setUser with a logged-in user starts loading and subscribes', () {
      // Arrange
      const user = testStudent;

      // Act
      provider.setUser(user);

      // Assert
      expect(provider.isLoading, isTrue);
      expect(repository.watchCount, 1);
      expect(repository.hasListener, isTrue);
    });

    test('categories from the stream are exposed and loading stops', () async {
      // Arrange
      var notifications = 0;
      provider.addListener(() => notifications++);
      provider.setUser(testStudent);

      // Act
      repository.emit(sampleCategories);
      await flush();

      // Assert
      expect(provider.categories.map((c) => c.name),
          ['LDSCI6206', 'Software Engineering']);
      expect(provider.isLoading, isFalse);
      expect(provider.errorMessage, isNull);
      expect(notifications, 1);
    });

    test('categories list cannot be modified from outside', () async {
      // Arrange
      provider.setUser(testStudent);
      repository.emit(sampleCategories);
      await flush();

      // Act
      void mutate() => provider.categories
          .add(const ModuleCategory(id: 'c3', name: 'Hacked'));

      // Assert
      expect(mutate, throwsUnsupportedError);
    });

    test('setUser with the same user again does not resubscribe', () async {
      // Arrange
      provider.setUser(testStudent);
      repository.emit(sampleCategories);
      await flush();

      // Act
      provider.setUser(testStudent);

      // Assert
      expect(repository.watchCount, 1);
      expect(provider.categories, hasLength(2));
    });

    test('an admin also loads categories for the admin screen', () async {
      // Arrange
      const admin = AppUser(
        uid: 'admin1',
        name: 'Test Admin',
        email: 'admin@test.com',
        role: AppUser.adminRole,
        weeklyGoal: 5,
      );
      provider.setUser(admin);

      // Act
      repository.emit(sampleCategories);
      await flush();

      // Assert
      expect(repository.watchCount, 1); // Unlike TaskProvider, admins are not skipped
      expect(provider.categories, hasLength(2));
    });

    test('switching to another user clears old categories and subscribes again',
        () async {
      // Arrange
      provider.setUser(testStudent);
      repository.emit(sampleCategories);
      await flush();
      const otherStudent = AppUser(
        uid: 'student2',
        name: 'Other Student',
        email: 'other@test.com',
        role: AppUser.studentRole,
        weeklyGoal: 5,
      );

      // Act
      provider.setUser(otherStudent);

      // Assert
      expect(provider.categories, isEmpty); // Old user's list is gone
      expect(provider.isLoading, isTrue);
      expect(repository.watchCount, 2);
    });
  });

  group('logout', () {
    test('setUser(null) clears categories and stops listening', () async {
      // Arrange
      provider.setUser(testStudent);
      repository.emit(sampleCategories);
      await flush();

      // Act
      provider.setUser(null);

      // Assert
      expect(provider.categories, isEmpty);
      expect(provider.isLoading, isFalse);
      expect(provider.errorMessage, isNull);
      expect(repository.hasListener, isFalse);
    });

    test('updates emitted after logout are ignored', () async {
      // Arrange
      provider.setUser(testStudent);
      repository.emit(sampleCategories);
      await flush();
      provider.setUser(null);

      // Act
      repository.emit(sampleCategories);
      await flush();

      // Assert
      expect(provider.categories, isEmpty);
    });
  });

  group('nameExists', () {
    setUp(() async {
      provider.setUser(testStudent);
      repository.emit(sampleCategories);
      await flush();
    });

    test('returns true for an exact existing name', () {
      // Arrange
      const name = 'LDSCI6206';

      // Act
      final exists = provider.nameExists(name);

      // Assert
      expect(exists, isTrue);
    });

    test('ignores letter case and surrounding spaces', () {
      // Arrange
      const name = '  software ENGINEERING  ';

      // Act
      final exists = provider.nameExists(name);

      // Assert
      expect(exists, isTrue);
    });

    test('returns false for a new name', () {
      // Arrange
      const name = 'Databases';

      // Act
      final exists = provider.nameExists(name);

      // Assert
      expect(exists, isFalse);
    });

    test('renaming a category to its own name is not a duplicate', () {
      // Arrange
      const id = 'c1';
      const newName = 'ldsci6206'; // Same name, only the case changes

      // Act
      final exists = provider.nameExists(newName, exceptId: id);

      // Assert
      expect(exists, isFalse);
    });

    test('renaming a category to another category\'s name is a duplicate',
        () {
      // Arrange
      const id = 'c1';
      const newName = 'Software Engineering';

      // Act
      final exists = provider.nameExists(newName, exceptId: id);

      // Assert
      expect(exists, isTrue);
    });

    test('returns false when no categories are loaded', () {
      // Arrange
      provider.setUser(null);

      // Act
      final exists = provider.nameExists('LDSCI6206');

      // Assert
      expect(exists, isFalse);
    });
  });

  group('stream errors', () {
    test('a stream error sets the error message and stops loading', () async {
      // Arrange
      var notifications = 0;
      provider.addListener(() => notifications++);
      provider.setUser(testStudent);

      // Act
      repository.emitError(Exception('permission-denied'));
      await flush();

      // Assert
      expect(provider.errorMessage, 'Could not load modules.');
      expect(provider.isLoading, isFalse);
      expect(provider.categories, isEmpty);
      expect(notifications, 1);
    });

    test('calling setUser again after an error retries the subscription',
        () async {
      // Arrange
      provider.setUser(testStudent);
      repository.emitError(Exception('network'));
      await flush();

      // Act
      provider.setUser(testStudent);
      repository.emit(sampleCategories);
      await flush();

      // Assert
      expect(repository.watchCount, 2);
      expect(provider.errorMessage, isNull);
      expect(provider.categories, hasLength(2));
    });
  });

  group('repository calls', () {
    test('addCategory passes the name to the repository', () async {
      // Arrange
      const name = 'Databases';

      // Act
      await provider.addCategory(name);

      // Assert
      expect(repository.added, ['Databases']);
    });

    test('renameCategory passes the id and new name to the repository',
        () async {
      // Arrange
      const id = 'c2';
      const newName = 'Software Eng';

      // Act
      await provider.renameCategory(id, newName);

      // Assert
      expect(repository.renamed, hasLength(1));
      expect(repository.renamed.single.id, 'c2');
      expect(repository.renamed.single.name, 'Software Eng');
    });

    test('deleteCategory passes the id to the repository', () async {
      // Arrange
      const id = 'c1';

      // Act
      await provider.deleteCategory(id);

      // Assert
      expect(repository.deleted, ['c1']);
    });
  });
}