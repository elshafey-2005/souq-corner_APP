import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../models/product.dart';

class ProductRepository {
  final Dio _dio = Dio();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<List<Product>> getApiProducts() async {
    try {
      final response = await _dio.get('https://dummyjson.com/products?limit=20');
      if (response.statusCode == 200) {
        final List data = response.data['products'] ?? [];
        return data.map((json) => Product.fromMap(json)).toList();
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  // جلب كل المنتجات من كل المستخدمين مع ترتيبها برمجياً لضمان العمل بدون Indexes
  Stream<List<Product>> allUserProductsStream() {
    return _firestore
        .collectionGroup('my_products')
        .snapshots()
        .map((snapshot) {
          final prods = snapshot.docs
              .map((doc) => Product.fromMap(doc.data(), docId: doc.id))
              .toList();
          // ترتيب من الأحدث للأقدم
          prods.sort((a, b) => (b.createdAt ?? DateTime(0)).compareTo(a.createdAt ?? DateTime(0)));
          return prods;
        });
  }

  // جلب المفضلات الخاصة بالمستخدم الحالي
  Stream<List<String>> favoritesStream(String userId) {
    return _firestore
        .collection('users')
        .doc(userId)
        .collection('favorites')
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => doc.id).toList());
  }

  // إضافة منتج في مجلد المستخدم الخاص
  Future<void> addProduct(Product product, String userId) async {
    await _firestore
        .collection('users')
        .doc(userId)
        .collection('my_products')
        .add(product.toMap());
  }

  Future<void> updateProduct(Product product, String userId) async {
    await _firestore
        .collection('users')
        .doc(userId)
        .collection('my_products')
        .doc(product.id)
        .update(product.toMap());
  }

  Future<void> deleteProduct(String productId, String userId) async {
    await _firestore
        .collection('users')
        .doc(userId)
        .collection('my_products')
        .doc(productId)
        .delete();
  }

  Future<void> toggleFavorite(String userId, String productId) async {
    final favRef = _firestore
        .collection('users')
        .doc(userId)
        .collection('favorites')
        .doc(productId);
    
    final doc = await favRef.get();
    if (doc.exists) {
      await favRef.delete();
    } else {
      await favRef.set({'addedAt': FieldValue.serverTimestamp()});
    }
  }
}
