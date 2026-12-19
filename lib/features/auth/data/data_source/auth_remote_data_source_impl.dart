import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:injectable/injectable.dart';
import 'package:nova_store/core/error/failure.dart';
import 'package:nova_store/features/auth/data/data_source/auth_remote_data_source.dart';
import 'package:nova_store/features/auth/domain/entity/register_request_entity.dart';
import 'package:nova_store/features/auth/domain/entity/user_entity.dart';

@LazySingleton(as: AuthRemoteDataSource)
class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  AuthRemoteDataSourceImpl(this._auth, this._firestore);

  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection('users');

  @override
  UserEntity? get currentUser {
    final user = _auth.currentUser;
    if (user == null) return null;
    return UserEntity(
      uid: user.uid,
      name: user.displayName,
      email: user.email,
    );
  }

  @override
  Stream<UserEntity?> get authStateChanges => _auth.authStateChanges().map(
    (user) => user == null
        ? null
        : UserEntity(uid: user.uid, name: user.displayName, email: user.email),
  );

  @override
  Future<UserEntity> login({
    required String email,
    required String password,
  }) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    final user = credential.user;
    if (user == null) {
      throw ServerFailure('Login failed, please try again');
    }

    final doc = await _users.doc(user.uid).get();
    if (!doc.exists) {
      final profile = <String, dynamic>{
        'name': user.displayName ?? '',
        'email': user.email ?? email,
        'phone': '',
        'role': 'user',
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      };
      await _users.doc(user.uid).set(profile, SetOptions(merge: true));
      return UserEntity(
        uid: user.uid,
        name: user.displayName ?? '',
        email: user.email ?? email,
        phone: '',
        role: 'user',
      );
    }

    final data = doc.data() ?? const <String, dynamic>{};
    return UserEntity(
      uid: user.uid,
      name: (data['name'] as String?) ?? user.displayName ?? '',
      email: (data['email'] as String?) ?? user.email ?? email,
      phone: (data['phone'] as String?) ?? '',
      role: (data['role'] as String?) ?? 'user',
    );
  }

  @override
  Future<UserEntity> register(RegisterRequestEntity request) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: request.email,
      password: request.password,
    );
    final user = credential.user;
    if (user == null) {
      throw ServerFailure('Registration failed, please try again');
    }

    await user.updateDisplayName(request.name);

    await _users.doc(user.uid).set({
      'name': request.name,
      'email': request.email,
      'phone': request.phone,
      'role': 'user',
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });

    return UserEntity(
      uid: user.uid,
      name: request.name,
      email: user.email ?? request.email,
      phone: request.phone,
      role: 'user',
    );
  }

  @override
  Future<void> logout() => _auth.signOut();

  @override
  Future<void> sendPasswordResetEmail(String email) =>
      _auth.sendPasswordResetEmail(email: email);
}
