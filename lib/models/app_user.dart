class AppUser {
  const AppUser({
    required this.uid,
    required this.name,
    required this.email,
    required this.role,
    required this.weeklyGoal,
  });

  static const String studentRole = 'student';
  static const String adminRole = 'admin';
  static const int defaultWeeklyGoal = 5;

  final String uid;
  final String name;
  final String email;
  final String role;
  final int weeklyGoal; // Number of tasks the student wants to finish each week

  bool get isAdmin => role == adminRole;

  factory AppUser.fromMap(String uid, Map<String, dynamic> data) {
    return AppUser(
      uid: uid,
      name: data['name'] as String? ?? '',
      email: data['email'] as String? ?? '',
      role: data['role'] as String? ?? studentRole,
      weeklyGoal: (data['weeklyGoal'] as num?)?.toInt() ?? defaultWeeklyGoal,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'role': role,
      'weeklyGoal': weeklyGoal,
    };
  }
}
