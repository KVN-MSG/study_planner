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

## 2.2.1-CodeReview

**Task reference:** 2.2.1-CodeReview

**AI tool used:** Claude (claude.ai). Claude read the code directly from the public repository (KVN-MSG/study_planner, branch `claude/full-app`), so I did not paste the file into the chat.

**Exact code submitted:** `lib/providers/task_provider.dart` as it was at commit `e7bf42b` (95 lines). Permalink: https://github.com/KVN-MSG/study_planner/blob/e7bf42b/lib/providers/task_provider.dart

<details>
<summary>task_provider.dart at e7bf42b</summary>

```dart
import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/app_user.dart';
import '../models/module_category.dart';
import '../models/study_task.dart';
import '../repositories/task_repository.dart';
import '../utils/task_utils.dart';

// Keeps the logged-in student's tasks and works out their progress.
class TaskProvider extends ChangeNotifier {
  TaskProvider(this._repository);

  final TaskRepository _repository;
  StreamSubscription<List<StudyTask>>? _subscription;

  String? _ownerId;
  List<StudyTask> _tasks = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<StudyTask> get tasks => sortByDueDate(_tasks);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  int get completedThisWeek => countCompletedThisWeek(_tasks, DateTime.now());
  int get overdueCount => _tasks.where((t) => isOverdue(t, DateTime.now())).length;
  int get openCount => _tasks.where((t) => !t.isCompleted).length;

  // Called by ChangeNotifierProxyProvider when the logged-in user changes.
  void setUser(AppUser? user) {
    final newOwnerId = (user == null || user.isAdmin) ? null : user.uid;
    if (newOwnerId == _ownerId && _errorMessage == null) return; // Same user, nothing to do
    _ownerId = newOwnerId;
    _subscription?.cancel();
    _tasks = [];
    _errorMessage = null;
    if (newOwnerId == null) {
      _isLoading = false;
      return;
    }
    _isLoading = true;
    _subscription = _repository.watchTasks(newOwnerId).listen(
      (tasks) {
        _tasks = tasks;
        _isLoading = false;
        notifyListeners();
      },
      onError: (Object error) {
        _isLoading = false;
        _errorMessage = 'Could not load your tasks.';
        notifyListeners();
      },
    );
  }

  Future<void> addTask({
    required String title,
    required ModuleCategory category,
    required DateTime dueDate,
  }) {
    final ownerId = _ownerId;
    if (ownerId == null) return Future.value();
    final task = StudyTask(
      id: '', // Firestore makes the id
      ownerId: ownerId,
      title: title.trim(),
      categoryId: category.id,
      categoryName: category.name,
      dueDate: dateOnly(dueDate),
    );
    return _repository.addTask(task);
  }

  Future<void> updateTask(StudyTask task) => _repository.updateTask(task);

  Future<void> toggleComplete(StudyTask task) {
    final nowDone = !task.isCompleted;
    final updated = task.copyWith(
      isCompleted: nowDone,
      completedAt: nowDone ? DateTime.now() : null,
      clearCompletedAt: !nowDone, // Undo clears the date
    );
    return _repository.updateTask(updated);
  }

  Future<void> deleteTask(String taskId) => _repository.deleteTask(taskId);

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
```

</details>

**Prompt submitted:**

```
I am part of a group building a Flutter app called Study Planner that uses Firebase Authentication and Cloud Firestore, the provider package for state management, and the Repository pattern. For assessment task 2.2.1 I need to ask an AI to review one meaningful file of my code for quality issues, and then implement the suggestions I accept as my own commits. I have chosen lib/providers/task_provider.dart in the claude/full-app branch of my repository, KVN-MSG/study_planner. Please review that file and help me choose three improvements that I can implement. Ensure that these improvements fit my user stories and the assessment brief.
```

**Raw AI output:**

The review, before I changed anything:

> Here's a review of `lib/providers/task_provider.dart` as it is on `claude/full-app`.
>
> **Findings**
> 1. **Hidden clock dependency.** `completedThisWeek` and `overdueCount` call `DateTime.now()` directly. The tests can't control the date, so week-boundary behaviour is hard to test. Accept an optional clock function in the constructor, defaulting to `DateTime.now`. Add one test that fixes the date.
> 2. **Repeated sorting.** The `tasks` getter re-sorts the list on every access, including each widget rebuild. Sort once when the stream emits and store the result. Keep the getter cheap, and make sure the existing sorted-by-due-date test still passes.
> 3. **No ownership guard.** `updateTask` and `deleteTask` act on any task passed in, and only `firestore.rules` stops edits to another user's task. Add a check that the task belongs to the current `_ownerId`, and decide whether to ignore the call or throw. Add a test for it.
> 4. **Silent write failures.** `addTask`, `updateTask`, `toggleComplete` and `deleteTask` have no error handling, and `errorMessage` is only set when the load stream fails. This is the same area as task 3 (the offline hang), so leave it to whoever owns that.
> 5. **Silent no-op in `addTask`.** It returns without any signal when no student is logged in. This is minor, so I wouldn't spend a commit on it.
>
> **Suggested three commits:** findings 1, 2 and 3, in that order.

After my reply, Claude gave me the exact code edits and three tests for findings 1 to 3, with the terminal commands to apply them. I made the edits in `task_provider.dart` and `test/task_provider_test.dart` myself and committed them.

**My evaluation:**

Accepted - I accepted findings 1, 2 and 3 and made one commit for each. My test for accepting a suggestion was that it had to fit my user stories and the brief. All three are small changes that touch only `task_provider.dart` and its tests:

- `1c78e56` Make TaskProvider time-testable with an injectable clock. This supports story 6 (weekly progress), because the week-boundary logic can now be tested with a fixed date.
- `a05e2ea` Cache sorted task list instead of sorting on every read. This supports story 3 (tasks sorted by due date), because the list is sorted once when new data arrives instead of on every rebuild.
- `9eb2665` Reject updates and deletes for tasks the user does not own. This supports story 4 (edit and delete tasks).

Rejected - I did not act on finding 4 (error handling for failed writes). It overlaps with the offline-hang fix that a teammate owns, and it would have been a bigger change than the brief needs. I also did not act on finding 5, because the effect is minor and a commit on it would not have added much.

Where the AI fell short - the review treated the ownership problem as one issue for both `updateTask` and `deleteTask`, but `deleteTask` only receives an id, so the same check does not work there. The guard for delete had to look the id up in the list of tasks already loaded for the logged-in student. The guard also ignores a bad call silently, so the caller gets no signal that nothing happened. I left `toggleComplete` unguarded because it writes straight to the repository and two existing tests call it without logging in, and changing that would have been outside the scope I set. The guard sits on top of `firestore.rules`, which remains the real security boundary.

What the AI got right - all three accepted suggestions were genuine weaknesses in the code, they were small enough to commit separately, and each came with a test that follows the Arrange-Act-Assert pattern. The full test suite and `flutter analyze` passed in GitHub Actions on my branch and on `main` after the pull request was merged (PR #2).

How the code was produced - the review findings and the code for the three changes were produced by Claude. I applied the changes in `task_provider.dart` and `test/task_provider_test.dart`, ran `flutter test` and made the commits myself. [WRITE HERE: who on the module allowed AI-written code, when and how, for example the lecturer's name and whether it was said in a lecture or sent by email.]

**Commits:**

- `1c78e56` Make TaskProvider time-testable with an injectable clock
- `a05e2ea` Cache sorted task list instead of sorting on every read
- `9eb2665` Reject updates and deletes for tasks the user does not own

**Evidence:** GitHub Actions run passing on `main` after the pull request that contained these three commits was merged (PR #2).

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