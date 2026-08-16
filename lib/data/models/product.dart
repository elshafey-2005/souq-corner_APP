import 'package:cloud_firestore/cloud_firestore.dart';
import 'category.dart';

mixin Sellable {
  String? get sellerId;
  String? get sellerName;
  DateTime? get createdAt;
  bool get isUserListing => sellerId != null;
}

class Product with Sellable {
  final String id;
  final String title;
  final double price;
  final String description;
  final String image;
  final Category category;
  @override
  final String? sellerId;
  @override
  final String? sellerName;
  @override
  final DateTime? createdAt;
  final bool isFavorite;

  Product({
    required this.id,
    required this.title,
    required this.price,
    required this.description,
    required this.image,
    required this.category,
    this.sellerId,
    this.sellerName,
    this.createdAt,
    this.isFavorite = false,
  });

  factory Product.fromMap(Map<String, dynamic> map, {String? docId}) {
    String imageUrl = map['image'] ?? map['thumbnail'] ?? '';
    if (imageUrl.isEmpty && map['images'] != null && (map['images'] as List).isNotEmpty) {
      imageUrl = map['images'][0];
    }

    DateTime? dt;
    if (map['createdAt'] is Timestamp) {
      dt = (map['createdAt'] as Timestamp).toDate();
    } else if (map['createdAt'] is String) {
      dt = DateTime.tryParse(map['createdAt']);
    }

    return Product(
      id: docId ?? map['id']?.toString() ?? '',
      title: map['title'] ?? '',
      price: (map['price'] as num?)?.toDouble() ?? 0.0,
      description: map['description'] ?? '',
      image: imageUrl,
      category: Category.fromString(map['category'] ?? 'Other'),
      sellerId: map['sellerId'],
      sellerName: map['sellerName'],
      createdAt: dt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'price': price,
      'description': description,
      'image': image,
      'category': category.label,
      'sellerId': sellerId,
      'sellerName': sellerName,
      'createdAt': createdAt != null ? Timestamp.fromDate(createdAt!) : FieldValue.serverTimestamp(),
    };
  }
}
