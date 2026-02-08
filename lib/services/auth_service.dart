import '../models/user_model.dart';

// abstract auth service - swap between mock and firebase
// follows the dependency inversion principle so the UI code
// never knows (or cares) which implementation is running

abstract class AuthService {
  // current signed-in user, null if not signed in
  UserModel? get currentUser;

  // stream that emits whenever auth state changes (sign in/out)
  Stream<UserModel?> get authStateChanges;

  Future<UserModel> signIn({required String email, required String password});
  Future<UserModel> signUp({
    required String name,
    required String email,
    required String password,
  });
  Future<void> signOut();
  Future<void> resetPassword(String email);
  Future<void> updateProfile({String? name, String? photoUrl});
}
