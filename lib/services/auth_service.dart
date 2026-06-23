import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<User?> get userStream => _auth.authStateChanges();
  User? get currentUser => _auth.currentUser;

  Future<UserCredential> register({
    required String email,
    required String password,
    required String name,
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    await cred.user!.updateDisplayName(name);
    await cred.user!.reload();
    try {
      await _db.collection('users').doc(cred.user!.uid).set({
        'name': name,
        'email': email,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (_) {}
    return cred;
  }

  Future<UserCredential> login({
    required String email,
    required String password,
  }) async {
    return await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  Future<void> logout() async {
    await _auth.signOut();
  }

  static String errorMessage(Object e) {
    if (e is FirebaseAuthException) {
      switch (e.code) {
        case 'email-already-in-use':
          return 'Этот email уже зарегистрирован';
        case 'invalid-email':
          return 'Неверный формат email';
        case 'weak-password':
          return 'Пароль слишком слабый (мин. 6 символов)';
        case 'user-not-found':
          return 'Пользователь не найден';
        case 'wrong-password':
          return 'Неверный пароль';
        case 'invalid-credential':
          return 'Неверный email или пароль';
        case 'network-request-failed':
          return 'Нет подключения к интернету';
        case 'too-many-requests':
          return 'Слишком много попыток. Попробуйте позже';
        case 'operation-not-allowed':
          return 'Регистрация через email не включена в Firebase';
        default:
          return 'Ошибка: ${e.message}';
      }
    }
    return 'Что-то пошло не так. Попробуйте снова';
  }
}
