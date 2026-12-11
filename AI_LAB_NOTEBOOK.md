# AI Lab Notebook

## 1.1-UserStories

**Task reference:** 1.1-UserStories

**AI tool used:** Claude (claude.ai)

**Prompt submitted:**

```
I'm building a Flutter mobile app called Study Planner for university students to manage
coursework deadlines, study goals and progress. It has two roles: student and admin.
Give me a quick first draft of 10 user stories in the format
"As a [role], I want to [action] so that [benefit]."
```

**Raw AI output:**

1. As a student, I want to create an account so that I can use the app.
2. As a student, I want to log in so that I can access my tasks.
3. As a student, I want to add tasks so that I can keep track of my coursework.
4. As a student, I want to see all my deadlines so that I don't miss anything.
5. As a student, I want to edit or delete tasks so that my list stays accurate.
6. As a student, I want to set study goals so that I stay motivated.
7. As a student, I want to track my progress so that I can see how I'm doing.
8. As a student, I want to receive reminders about upcoming deadlines so that I can submit work on time.
9. As an admin, I want to manage users so that the platform runs smoothly.
10. As an admin, I want to manage modules and content so that students have accurate information.

**Our evaluation:**

The draft followed the correct format and included both roles, but several stories were broad, overlapping or impossible to test. Stories 1 and 2 described the same access feature in two parts and neither mentioned logging out or seeing the screens for your role. Story 3 did not name any fields such as the title, module or due date, so there was no way to check it had been met. Story 4 said "see all my deadlines" but gave no order, while a student mostly needs the nearest deadline first. Stories 6 and 7 were vague since a study goal had no measure and "see how I'm doing" only repeated the action instead of giving a benefit. Story 9 had a benefit that said nothing ("runs smoothly") and story 10 never defined what "content" meant. The AI also missed the link between the admin's module list and the student choosing a module for a task and it did not give a non-functional requirement.

To fix this we merged stories 1 and 2 into one story that includes logging out and role based screens. We rewrote stories 3, 4, 6, 7 and 10 to be specific and testable, naming the task fields, sorting tasks by due date with overdue tasks highlighted, measuring the goal as tasks per week, tying progress to completed tasks and narrowing the admin's role to module categories. We removed story 8 because reminders, although a good mobile feature, could not be built and tested in our timeline and an unimplemented story would count against us. Story 9 was removed due to its vague benefit and the privacy questions that user management raises. Finally, we added a story for the student selecting from the admin's modules and a non-functional requirement for a cold start under 3 seconds.

The AI did get several things right. It used the "As a / I want / so that" format throughout, included both roles and covered the core task actions of adding, editing and deleting. It also suggested a genuinely mobile feature with deadline reminders, even though we decided not to build it.

**Final stories:** see the Component 1 PDF, section 1.1 (8 stories and the non-functional requirement).

## 2.2.2-UnitTests

**Task reference:** 2.2.2-UnitTests

**AI tool used:** Claude (claude.ai), a new chat with no project context

**Prompt submitted:**

The message contained the full contents of five files, each labelled with its path: lib/providers/category_provider.dart, the CategoryRepository interface from lib/repositories/category_repository.dart, lib/models/module_category.dart, lib/models/app_user.dart and test/fakes.dart. After the code came this prompt:

```
Write unit tests in Dart using flutter_test for the CategoryProvider class above. Also write a FakeCategoryRepository that implements CategoryRepository with an in-memory StreamController, so no Firebase is used. Every test must follow the Arrange-Act-Assert pattern with // Arrange, // Act, // Assert comments and a descriptive name. Cover: loading categories after setUser, clearing them on logout, the duplicate-name check including renaming, the error message when the stream fails, and add, rename and delete calling the repository.
```

**Raw AI output:**

The AI generated a FakeCategoryRepository and 18 tests in test/category_provider_test.dart. It could not run them itself. Its reply was:

I'll write the fake repository and the test file now.
I've written 18 tests in `category_provider_test.dart` and added `FakeCategoryRepository` to `fakes.dart`. I couldn't run them because Flutter isn't installed here, so please run `flutter test test/category_provider_test.dart` to check them.
What the tests cover:

* Loading: after `setUser`, the provider starts loading, subscribes, shows the categories it receives, notifies listeners once and blocks changes to the list from outside. Logging in as a guest doesn't subscribe, and logging in as the same user doesn't subscribe twice.
* Logout: `setUser(null)` clears the categories and the error, stops loading and stops listening. Categories that arrive after logout are ignored.
* Duplicate names: an exact match counts as a duplicate, and so does a match that only differs in letter case or spaces. A new name isn't a duplicate, and nothing is when no categories are loaded. For renaming, keeping a category's own name (`exceptId`) is allowed, but taking another category's name is blocked.
* Errors: a stream error sets `'Could not load modules.'`, stops loading and notifies listeners. Calling `setUser` again after an error tries to load again, as your code intends.
* Add, rename and delete: each one checks that the right values reach the repository.

About the fake: it uses a broadcast `StreamController` with `emit()` and `emitError()`. It counts how many times `watchCategories()` is called and records every add, rename and delete. It stores renames as `(id, name)` pairs, which needs Dart 3. If your SDK is older, change them to a small class.
Two problems in `CategoryProvider` you may want to fix:

* `setUser` never calls `notifyListeners()` when you log out or when loading starts. Your screens won't redraw until the next stream event, so a logged-out user may still see the old modules. The logout test only checks the values, not notifications, so it passes now. Once you add `notifyListeners()`, you can add a notification check to that test.
* `nameExists` trims the name you pass in but not the stored names. A stored `"Maths "` wouldn't match `"maths"`. This only matters if untrimmed names can reach Firestore.

<details>
<summary>Generated FakeCategoryRepository (unedited)</summary>

```dart
class FakeCategoryRepository implements CategoryRepository {
  final _controller = StreamController<List<ModuleCategory>>.broadcast();
  final List<String> added = [];
  final List<({String id, String name})> renamed = [];
  final List<String> deleted = [];
  int watchCount = 0; // How many times the provider subscribed

  // Pretend Firestore sent the category list.
  void emit(List<ModuleCategory> categories) => _controller.add(categories);

  // Pretend Firestore failed, e.g. permission denied.
  void emitError(Object error) => _controller.addError(error);

  bool get hasListener => _controller.hasListener;

  @override
  Stream<List<ModuleCategory>> watchCategories() {
    watchCount++;
    return _controller.stream;
  }

  @override
  Future<void> addCategory(String name) async => added.add(name);

  @override
  Future<void> renameCategory(String id, String name) async =>
      renamed.add((id: id, name: name));

  @override
  Future<void> deleteCategory(String id) async => deleted.add(id);
}
```

</details>

<details>
<summary>Generated test/category_provider_test.dart (unedited, 18 tests)</summary>

```dart
import 'package:flutter_test/flutter_test.dart';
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
      expect(provider.isLoading, isFalse);

      // Act
      provider.setUser(testStudent);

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

    test('setUser with no user (guest) does not subscribe', () {
      // Arrange
      // (fresh provider from setUp)

      // Act
      provider.setUser(null);

      // Assert
      expect(repository.watchCount, 0);
      expect(provider.isLoading, isFalse);
      expect(provider.categories, isEmpty);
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
```

</details>

**Our evaluation:**

Passing tests - all 18 generated tests passed on the first run, but a passing test is not necessarily a useful one. We reviewed each test manually against the code in category_provider.dart to check whether it actually tests the behaviour its name describes.

Incorrect test - the test "setUser with no user (guest) does not subscribe" passes for the wrong reason. On a fresh provider _userId is already null, so setUser(null) returns at the first line of the method and never reaches the guest branch it claims to test. The test would still pass even if the guest branch was broken, which makes it misleading. The logout test already covers this branch properly, so we removed it.

Broken pattern - the first test, "setUser with a logged-in user starts loading and subscribes", places an expect inside the Arrange section. This goes against the Arrange-Act-Assert pattern that our prompt asked for, since assertions should only appear in the Assert section. We moved the check so that the test follows the pattern correctly.

Trivial tests - the three tests in the "repository calls" group are close to trivial. The methods addCategory, renameCategory and deleteCategory only pass their values straight to the repository, so these tests mainly confirm that the fake records what it receives. They check that the provider is connected to the repository but they do not test any logic. We kept them as simple wiring checks but we do not count them as meaningful coverage.

Fake behaviour - the fake repository does not behave exactly like Firestore after an error. A real Firestore stream closes when it fails, while the fake keeps the same stream open. Because of that the retry test passes, but it tests a simpler situation than the one the real application faces.

Rejected advice - the AI suggested adding notifyListeners() to setUser so that screens redraw on logout. We rejected this because setUser is called from the update function of ChangeNotifierProxyProvider in main.dart, which runs while widgets are being built. Calling notifyListeners() at that point makes Flutter throw a "setState() or markNeedsBuild() called during build" error. It is also not needed, since on logout AuthGate replaces the whole admin screen with the login screen.

Partly valid advice - the AI also pointed out that nameExists trims the name it receives but not the stored names. This is technically correct, however FirestoreCategoryRepository already trims names when categories are added or renamed, so untrimmed names cannot reach Firestore through the application. We decided that no change was needed.

What the AI got right - the AI covered every area our prompt asked for and gave the tests clear, descriptive names. It handled the asynchronous stream correctly with its flush() helper, which waits for events before the assertions run. Additionally, it added useful cases we did not ask for, such as checking that the category list cannot be changed from outside, that updates after logout are ignored and that loading is retried after an error.

Missing cases - two important cases were missing. CategoryProvider must load categories for admins as well as students, since the admin screen depends on the list, while TaskProvider deliberately skips admins. No test covered this difference. The AI also did not test switching from one user to another, which should clear the old categories and subscribe again. We added tests for both cases.

Overall, the AI produced a strong first draft that saved time, but it still needed a careful manual review. One test was misleading, one broke the required pattern, three were trivial and one of its two suggestions about our code would have introduced an error if we had followed it.

**What we changed, with commits:**

- `1ed8abb` Add fake category repository for tests - the AI's fake was added to test/fakes.dart.
- `ca563f0` Add AI generated tests for CategoryProvider - all 18 tests committed as received after they passed on the first run.
- `7b09dfc` Fix weak AI generated category tests - moved the assertion out of the Arrange section and removed the misleading guest test.
- `97781d8` Add missing CategoryProvider tests - added the admin and the user switching tests.

The final file has 19 tests and the full suite has 47 tests, all passing locally and in GitHub Actions.

**Evidence:**

flutter test passing locally (19 CategoryProvider tests, 47 in total):

![flutter test passing](docs/evidence/2.2.2-flutter-test.jpg)

GitHub Actions run passing on the commit that added the missing tests:

![GitHub Actions passing](docs/evidence/2.2.2-github-actions.jpg)