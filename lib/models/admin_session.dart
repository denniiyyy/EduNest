import 'admin_model.dart';

// Remembers who is logged in and how many logins have failed.
// It only lives in memory, so closing the app logs the admin out.
class AdminSession {
  static const int maxAttempts = 3;
  static const Duration lockDuration = Duration(seconds: 15);

  AdminModel? admin;
  int failedAttempts = 0;
  DateTime? lockUntil;

  bool get isLoggedIn => admin != null;

  bool get isLocked =>
      lockUntil != null && DateTime.now().isBefore(lockUntil!);

  int get lockSecondsLeft =>
      isLocked ? lockUntil!.difference(DateTime.now()).inSeconds + 1 : 0;

  int get attemptsLeft => maxAttempts - failedAttempts;

  void logIn(AdminModel loggedInAdmin) {
    admin = loggedInAdmin;
    failedAttempts = 0;
    lockUntil = null;
  }

  void logOut() {
    admin = null;
  }

  // Basic brute-force protection: lock for 15 seconds after 3 failed attempts
  void recordFailedAttempt() {
    failedAttempts++;
    if (failedAttempts >= maxAttempts) {
      lockUntil = DateTime.now().add(lockDuration);
      failedAttempts = 0;
    }
  }
}
