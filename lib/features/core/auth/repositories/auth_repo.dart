import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:detox/services/fault/faults.dart';
import 'package:detox/services/firebase/collections.dart';
import 'package:detox/services/firebase/firebase_config.dart';
import 'package:detox/services/firebase/firestore_write_helper.dart';

part '_auth_provider.dart';

class AuthRepo {
  static AuthRepo _instance = AuthRepo._();
  AuthRepo._();
  factory AuthRepo() => _instance;

  @visibleForTesting
  AuthRepo.test();

  static AuthRepo get ins => _instance;

  @visibleForTesting
  static set ins(AuthRepo repo) => _instance = repo;

  final _provider = _AuthProvider();

  Stream<Map<String, dynamic>?> authStateChanges() =>
      _provider.authStateChanges();

  Map<String, dynamic>? get currentUser => _provider.currentUser;

  Future<Map<String, dynamic>> signInWithGoogle() =>
      _provider.signInWithGoogle();

  Future<void> ensureUserProfile(Map<String, dynamic> user) =>
      _provider.ensureUserProfile(user);

  Future<void> signOut() => _provider.signOut();
}
