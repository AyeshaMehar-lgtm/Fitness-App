import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/user_model.dart';

class UserService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Get current user ID
  String? getCurrentUserId() {
    return _auth.currentUser?.uid;
  }

  // Create or update user profile
  Future<void> saveUserProfile(UserModel user) async {
    try {
      String userId = getCurrentUserId()!;
      await _firestore
          .collection('users')
          .doc(userId)
          .set(
            user.toMap(),
            SetOptions(merge: true), // Merge with existing data if any
          );
    } catch (e) {
      throw Exception('Failed to save user profile: $e');
    }
  }

  // Get user profile
  Future<UserModel?> getUserProfile() async {
    try {
      String userId = getCurrentUserId()!;
      DocumentSnapshot doc = await _firestore
          .collection('users')
          .doc(userId)
          .get();

      if (doc.exists) {
        return UserModel.fromMap(doc.id, doc.data() as Map<String, dynamic>);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get user profile: $e');
    }
  }

  // Update specific fields
  Future<void> updateUserProfile({
    String? name,
    String? gender,
    int? age,
    double? weight,
    String? profileImageUrl,
  }) async {
    try {
      String userId = getCurrentUserId()!;
      Map<String, dynamic> updateData = {};

      if (name != null) updateData['name'] = name;
      if (gender != null) updateData['gender'] = gender;
      if (age != null) updateData['age'] = age;
      if (weight != null) updateData['weight'] = weight;
      if (profileImageUrl != null)
        updateData['profileImageUrl'] = profileImageUrl;

      updateData['updatedAt'] = DateTime.now();

      await _firestore.collection('users').doc(userId).update(updateData);
    } catch (e) {
      throw Exception('Failed to update user profile: $e');
    }
  }

  // Delete user profile (use carefully)
  Future<void> deleteUserProfile() async {
    try {
      String userId = getCurrentUserId()!;
      await _firestore.collection('users').doc(userId).delete();
    } catch (e) {
      throw Exception('Failed to delete user profile: $e');
    }
  }

  // Check if profile exists
  Future<bool> profileExists() async {
    try {
      String userId = getCurrentUserId()!;
      DocumentSnapshot doc = await _firestore
          .collection('users')
          .doc(userId)
          .get();
      return doc.exists;
    } catch (e) {
      return false;
    }
  }
}
