part of 'auth_repo.dart';

class _AuthProvider {
  FirebaseAuth get _auth => FirebaseAuth.instance;
  FirebaseFirestore get _firestore => FirebaseFirestore.instance;
  static Future<void>? _googleInitFuture;

  Future<void> _ensureGoogleInitialized() {
    return _googleInitFuture ??= GoogleSignIn.instance.initialize();
  }

  Stream<Map<String, dynamic>?> authStateChanges() {
    return _auth.authStateChanges().map(_mapUser);
  }

  Map<String, dynamic>? get currentUser => _mapUser(_auth.currentUser);

  Future<Map<String, dynamic>> signInWithGoogle() async {
    try {
      await _ensureGoogleInitialized();
      final account = await GoogleSignIn.instance.authenticate();
      final idToken = account.authentication.idToken;
      if (idToken == null || idToken.isEmpty) {
        throw Exception('Google Sign-In did not return an ID token');
      }

      final authz = await account.authorizationClient.authorizationForScopes(
        const ['email', 'profile'],
      );

      final credential = GoogleAuthProvider.credential(
        idToken: idToken,
        accessToken: authz?.accessToken,
      );
      final userCredential = await _auth.signInWithCredential(credential);
      final user = userCredential.user;
      if (user == null) {
        throw Exception('Firebase authentication returned no user');
      }
      final mapped = _mapUser(user);
      if (mapped == null) {
        throw Exception('Failed to map user profile');
      }
      return mapped;
    } on GoogleSignInException catch (e, s) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        throw UnknownFault('Sign-in was cancelled.', s);
      }
      throw UnknownFault(e.description ?? 'Google sign-in failed.', s);
    } on FirebaseAuthException catch (e, s) {
      throw FirebaseAuthFault.fromFirebaseAuthException(e, s);
    } catch (e, s) {
      if (e is Fault) rethrow;
      throw Fault.fromObjectAndStackTrace(e, s);
    }
  }

  Future<void> ensureUserProfile(Map<String, dynamic> user) async {
    final uid = user['uid'] as String?;
    if (uid == null || uid.isEmpty) return;

    try {
      final docRef = _firestore.collection(Collections.users).doc(uid);
      final snapshot = await docRef.get().timeout(FirebaseConfig.queryTimeout);

      final profilePayload = <String, dynamic>{
        'uid': uid,
        'email': user['email'],
        'displayName': user['displayName'],
        'photoUrl': user['photoUrl'],
        'updatedAt': FieldValue.serverTimestamp(),
      };

      final existingData = snapshot.data();
      if (!snapshot.exists || existingData == null) {
        profilePayload.addAll({
          'dailyGoalMinutes': 60,
          'totalPoints': 0,
          'weeklyPoints': 0,
          'weeklyKey': null,
          'level': 1,
          'currentStreak': 0,
          'longestStreak': 0,
          'lastStudyDate': null,
          'totalSessionsCompleted': 0,
          'totalFocusedMinutes': 0,
          'unlockedBadges': const <String>[],
          'badgeUnlockedAt': const <String, dynamic>{},
          'communityId': null,
          'createdAt': FieldValue.serverTimestamp(),
        });
      } else {
        if (!existingData.containsKey('weeklyPoints')) {
          profilePayload['weeklyPoints'] = 0;
        }
        if (!existingData.containsKey('level')) {
          profilePayload['level'] = 1;
        }
        if (!existingData.containsKey('totalSessionsCompleted')) {
          profilePayload['totalSessionsCompleted'] = 0;
        }
        if (!existingData.containsKey('totalFocusedMinutes')) {
          profilePayload['totalFocusedMinutes'] = 0;
        }
        if (!existingData.containsKey('badgeUnlockedAt')) {
          profilePayload['badgeUnlockedAt'] = const <String, dynamic>{};
        }
      }

      await runOptimisticWrite(
        () => docRef.set(profilePayload, SetOptions(merge: true)),
        tag: 'AUTH_PROFILE',
      );
    } catch (e, s) {
      if (e is Fault) rethrow;
      throw Fault.fromObjectAndStackTrace(e, s);
    }
  }

  Future<void> signOut() async {
    try {
      await _ensureGoogleInitialized();
      await Future.wait([
        GoogleSignIn.instance.signOut(),
        _auth.signOut(),
      ]);
    } catch (e, s) {
      if (e is Fault) rethrow;
      throw Fault.fromObjectAndStackTrace(e, s);
    }
  }

  Map<String, dynamic>? _mapUser(User? user) {
    if (user == null) return null;
    return {
      'uid': user.uid,
      'email': user.email,
      'displayName': user.displayName,
      'photoUrl': user.photoURL,
    };
  }
}
