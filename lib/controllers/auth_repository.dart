import '../exports/export.dart';

class AuthRepository {
  final FirebaseAuth auth = FirebaseAuth.instance;
  final FirebaseFirestore firestore = FirebaseFirestore.instance;
  final CloudinaryService cloudinaryService = CloudinaryService();

  // 🔹 Signup
  Future<String?> signup(String name, String email, String password) async {
    try {
      UserCredential result = await auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      UserModel user = UserModel(
        uid: result.user!.uid,
        name: name,
        email: email,
        profileUrl: '',
        isOnline: false,
      );

      await firestore.collection('users').doc(user.uid).set(user.toMap());

      return null;
    } on FirebaseAuthException catch (e) {
      return e.message;
    } on FirebaseException catch (e) {
      debugPrint('Firestore error: ${e.message}');
      return e.message;
    } catch (e) {
      return e.toString();
    }
  }

  // 🔹 Login
  Future<String?> login(String email, String password) async {
    try {
      await auth.signInWithEmailAndPassword(email: email, password: password);
      return null;
    } on FirebaseAuthException catch (e) {
      return e.message;
    } catch (e) {
      return e.toString();
    }
  }

  // 🔹 Logout
  Future<void> logout() async {
    await auth.signOut();
  }

  // 🔹 Auth state stream
  Stream<User?> get userChanges => auth.authStateChanges();

  // 🔹 Stream of all users except current logged-in user
  Stream<List<UserModel>> allUsersStream() {
    final currentUserId = auth.currentUser?.uid;

    return firestore.collection('users').snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => UserModel.fromMap(doc.data()))
          .where((user) => user.uid != currentUserId)
          .toList();
    });
  }

  // 🔹 New current logged-in user stream
  Stream<UserModel?> currentUserStream() {
    final uid = auth.currentUser?.uid;
    if (uid == null) return const Stream.empty();

    return firestore.collection('users').doc(uid).snapshots().map((doc) {
      if (!doc.exists) return null;
      return UserModel.fromMap(doc.data()!);
    });
  }

  // 🔹 Update online/offline status
  Future<void> updateOnlineStatus(bool isOnline) async {
    final uid = auth.currentUser?.uid;
    if (uid == null) return;

    await firestore.collection('users').doc(uid).update({'isOnline': isOnline});
  }

  // 🔹 Upload profile image to Cloudinary + update firestore
  Future<String?> uploadAndUpdateProfileImage(File imageFile) async {
    try {
      final currentUser = auth.currentUser;
      if (currentUser == null) return "User not logged in";

      // upload to cloudinary
      final imageUrl = await cloudinaryService.uploadImage(imageFile);

      if (imageUrl == null) return "Image upload failed";

      // update firestore
      await firestore.collection("users").doc(currentUser.uid).update({
        "profileUrl": imageUrl,
      });

      return null;
    } catch (e) {
      return e.toString();
    }
  }
}
