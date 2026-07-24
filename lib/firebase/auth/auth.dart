// lib/firebase/auth/auth.dart
import 'dart:developer';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class Authentication {
  static final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static Future<UserCredential?> signUpWithEmailAndPasswordAndRole(
    String email,
    String password,
    String role,
  ) async {
    try {
      UserCredential userCredential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (role == 'admin') {
        await _firestore.collection('admin').doc(userCredential.user!.uid).set({
          'uid': userCredential.user!.uid,
          'email': email,
          'role': 'admin',
          'createdAt': FieldValue.serverTimestamp(),
        });
      } else {
        final adminsSnapshot = await _firestore.collection('admin').limit(1).get();
        String adminId;

        if (adminsSnapshot.docs.isNotEmpty) {
          adminId = adminsSnapshot.docs.first.id;
        } else {
          adminId = 'default_admin';
          await _firestore.collection('admin').doc(adminId).set({
            'uid': adminId,
            'email': 'admin@example.com',
            'role': 'admin',
            'createdAt': FieldValue.serverTimestamp(),
          });
        }

        await _firestore.collection('admin').doc(adminId).collection('users').doc(userCredential.user!.uid).set({
          'uid': userCredential.user!.uid,
          'email': email,
          'role': 'user',
          'createdAt': FieldValue.serverTimestamp(),
        });
      }

      return userCredential;
    } on FirebaseAuthException catch (e) {
      log('Firebase Auth Error: ${e.code} - ${e.message}');
      return null;
    } catch (e) {
      log('Error during sign up: $e');
      return null;
    }
  }

  static Future<UserCredential?> signInWithEmailAndPassword(String email, String password) async {
    try {
      return await _firebaseAuth.signInWithEmailAndPassword(email: email, password: password);
    } on FirebaseAuthException {
      rethrow;
    } catch (e) {
      log('Error during sign in: $e');
      rethrow;
    }
  }

  static Future<void> signOut() async {
    try {
      await _firebaseAuth.signOut();
    } catch (e) {
      log('Error during sign out: $e');
    }
  }

  static User? getCurrentUser() => _firebaseAuth.currentUser;

  static bool isUserSignedIn() => _firebaseAuth.currentUser != null;
}