import '../exports/export.dart';

final authControllerProvider = Provider<AuthController>((ref) {
  return AuthController();
});

class AuthController {
  final AuthRepository repo = AuthRepository();

  Future<String?> signup(String name, String email, String password) {
    return repo.signup(name, email, password);
  }

  Future<String?> login(String email, String password) {
    return repo.login(email, password);
  }

  Future<void> logout() {
    return repo.logout();
  }

  Stream<User?> get userChanges => repo.userChanges;

  Stream<List<UserModel>> get allUsersStream => repo.allUsersStream();

  Stream<UserModel?> get currentUserStream => repo.currentUserStream();

  Future<String?> uploadAndUpdateProfileImage(File imageFile) {
    return repo.uploadAndUpdateProfileImage(imageFile);
  }

  void setOnline() {
    repo.updateOnlineStatus(true);
  }

  void setOffline() {
    repo.updateOnlineStatus(false);
  }
}
