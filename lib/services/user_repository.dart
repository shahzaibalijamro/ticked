import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;

import 'package:ticked/constants/defaults.dart';
import 'package:ticked/constants/firestore_paths.dart';
import 'package:ticked/models/user_model.dart';

class UserRepository {
  FirebaseFirestore get _firestore => FirebaseFirestore.instance;

  DocumentReference<Map<String, dynamic>> _userDocument(String uid) =>
      _firestore.collection(AppFirestorePaths.users).doc(uid);

  Future<User> syncUser(fb.User firebaseUser) async {
    final String uid = firebaseUser.uid;
    final String fallbackName = _displayNameFor(firebaseUser);
    final String fallbackEmail = firebaseUser.email ?? '';
    try {
      final DocumentSnapshot<Map<String, dynamic>> snapshot =
          await _userDocument(uid).get();
      if (!snapshot.exists) {
        await createUser(
          uid: uid,
          name: fallbackName,
          email: fallbackEmail,
        );
        return User(uid: uid, name: fallbackName, email: fallbackEmail);
      }

      final Map<String, dynamic> data = snapshot.data()!;
      final String storedName = (data['name'] as String?)?.trim().isNotEmpty ==
              true
          ? (data['name'] as String).trim()
          : fallbackName;
      final String currentEmail =
          firebaseUser.email ?? (data['email'] as String? ?? '');
      final String storedEmail = data['email'] as String? ?? '';
      if (currentEmail.isNotEmpty && currentEmail != storedEmail) {
        await updateEmail(uid: uid, email: currentEmail);
      }
      return User(uid: uid, name: storedName, email: currentEmail);
    } catch (_) {
      return User(uid: uid, name: fallbackName, email: fallbackEmail);
    }
  }

  Future<void> createUser({
    required String uid,
    required String name,
    required String email,
  }) async {
    await _userDocument(uid).set({
      'name': name,
      'email': email,
      'remindersEnabled': true,
      'defaultReminderHour': AppDefaults.reminderHour,
      'defaultReminderMinute': AppDefaults.reminderMinute,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateName({
    required String uid,
    required String name,
  }) async {
    await _userDocument(uid).set({
      'name': name,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> updateEmail({
    required String uid,
    required String email,
  }) async {
    await _userDocument(uid).set({
      'email': email,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Stream<Map<String, dynamic>?> watchSettings(String uid) {
    return _userDocument(uid).snapshots().map(
      (DocumentSnapshot<Map<String, dynamic>> snapshot) => snapshot.data(),
    );
  }

  Future<void> updateSettings({
    required String uid,
    bool? remindersEnabled,
    int? defaultReminderHour,
    int? defaultReminderMinute,
  }) async {
    final Map<String, dynamic> data = {
      'updatedAt': FieldValue.serverTimestamp(),
    };
    if (remindersEnabled != null) {
      data['remindersEnabled'] = remindersEnabled;
    }
    if (defaultReminderHour != null) {
      data['defaultReminderHour'] = defaultReminderHour;
    }
    if (defaultReminderMinute != null) {
      data['defaultReminderMinute'] = defaultReminderMinute;
    }
    await _userDocument(uid).set(data, SetOptions(merge: true));
  }

  String _displayNameFor(fb.User firebaseUser) {
    final String? displayName = firebaseUser.displayName?.trim();
    if (displayName != null && displayName.isNotEmpty) {
      return displayName;
    }
    final String email = firebaseUser.email ?? '';
    final int atIndex = email.indexOf('@');
    return atIndex > 0 ? email.substring(0, atIndex) : 'Guest';
  }
}
