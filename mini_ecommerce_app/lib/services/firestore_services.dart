// Service for Firestore operations (CRUD).
//-----------------------------------------------------------------------------
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:mini_ecommerce_app/model/product.dart';
import 'package:mini_ecommerce_app/model/user_profile.dart';


class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<List<Product>> getProducts() {
    return _db.collection('products').snapshots().map((snapshot) =>
      snapshot.docs.map((doc) => Product.fromJson(doc.data() as Map<String, dynamic>)).toList()
    );
  }

  Future<UserProfile?> getUserProfile(String uid) async {
    final doc = await _db.collection('users').doc(uid).get();
    if (doc.exists) {
      return UserProfile.fromJson(doc.data()!);
    }
    return null;
  }

  Future<void> setUserProfile(UserProfile profile) {
    return _db.collection('users').doc(profile.uid).set(profile.toJson());
  }

  Future<void> updateCart(String uid, List<Map<String, dynamic>> cartItems) {
    return _db.collection('users').doc(uid).update({'cart': cartItems});
  }
}