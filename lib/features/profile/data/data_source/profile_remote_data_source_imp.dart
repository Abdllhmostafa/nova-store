import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:injectable/injectable.dart';
import 'package:nova_store/core/error/failure.dart';
import 'package:nova_store/features/auth/domain/entity/user_entity.dart';
import 'package:nova_store/features/profile/data/data_source/profile_remote_data_source.dart';

@LazySingleton(as: ProfileRemoteDataSource)
class ProfileRemoteDataSourceImpl implements ProfileRemoteDataSource {
  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  ProfileRemoteDataSourceImpl(this._auth, this._firestore);

  DocumentReference<Map<String, dynamic>> _userDoc(String uid) =>
      _firestore.collection('users').doc(uid);

  @override
  Future<UserEntity?> getProfile() async {
    final user = _auth.currentUser;
    if (user == null) return null;

    final doc = await _userDoc(user.uid).get();
    final data = doc.data() ?? const <String, dynamic>{};

    return UserEntity(
      uid: user.uid,
      name: (data['name'] as String?) ?? user.displayName ?? '',
      email: (data['email'] as String?) ?? user.email ?? '',
      phone: (data['phone'] as String?) ?? '',
      role: (data['role'] as String?) ?? 'user',
    );
  }

  @override
  Future<UserEntity> updateProfile({
    required String name,
    String? email,
    String? phone,
  }) async {
    final user = _auth.currentUser;
    if (user == null) throw UnauthorizedFailure();

    final updates = <String, dynamic>{
      'name': name,
      'updatedAt': FieldValue.serverTimestamp(),
    };
    if (phone != null) {
      updates['phone'] = phone;
    }

    await _userDoc(user.uid).set(updates, SetOptions(merge: true));
    await user.updateDisplayName(name);

    // Firebase requires email verification before changing the Auth email.
    if (email != null && email.isNotEmpty && email != user.email) {
      await user.verifyBeforeUpdateEmail(email);
    }

    final refreshed = await _userDoc(user.uid).get();
    final data = refreshed.data() ?? const <String, dynamic>{};

    return UserEntity(
      uid: user.uid,
      name: (data['name'] as String?) ?? name,
      email: user.email ?? (data['email'] as String?) ?? '',
      phone: (data['phone'] as String?) ?? phone ?? '',
      role: (data['role'] as String?) ?? 'user',
    );
  }

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final user = _auth.currentUser;
    if (user == null || user.email == null) throw UnauthorizedFailure();

    final credential = EmailAuthProvider.credential(
      email: user.email!,
      password: currentPassword,
    );
    await user.reauthenticateWithCredential(credential);
    await user.updatePassword(newPassword);
  }
}
