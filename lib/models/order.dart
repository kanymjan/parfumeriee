import 'package:cloud_firestore/cloud_firestore.dart';

class OrderItem {
  final String productId;
  final String productName;
  final String productImage;
  final int quantity;
  final double price;
  final String size;

  OrderItem({
    required this.productId,
    required this.productName,
    required this.productImage,
    required this.quantity,
    required this.price,
    required this.size,
  });

  Map<String, dynamic> toMap() => {
    'productId': productId,
    'productName': productName,
    'productImage': productImage,
    'quantity': quantity,
    'price': price,
    'size': size,
  };

  factory OrderItem.fromMap(Map<String, dynamic> m) => OrderItem(
    productId: m['productId'] ?? '',
    productName: m['productName'] ?? '',
    productImage: m['productImage'] ?? '',
    quantity: m['quantity'] ?? 1,
    price: (m['price'] ?? 0).toDouble(),
    size: m['size'] ?? '',
  );
}

class AppOrder {
  final String id;
  final String userId;
  final List<OrderItem> items;
  final double total;
  final String status;
  final String address;
  final String customerName;
  final String phone;
  final DateTime createdAt;
  final DateTime? estimatedDelivery;

  AppOrder({
    required this.id,
    required this.userId,
    required this.items,
    required this.total,
    required this.status,
    required this.address,
    this.customerName = '',
    this.phone = '',
    required this.createdAt,
    this.estimatedDelivery,
  });

  factory AppOrder.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return AppOrder(
      id: doc.id,
      userId: data['userId'] ?? '',
      items: (data['items'] as List? ?? [])
          .map((i) => OrderItem.fromMap(i as Map<String, dynamic>))
          .toList(),
      total: (data['total'] ?? 0).toDouble(),
      status: data['status'] ?? 'Обрабатывается',
      address: data['address'] ?? '',
      customerName: data['customerName'] ?? '',
      phone: data['phone'] ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      estimatedDelivery: (data['estimatedDelivery'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() => {
    'userId': userId,
    'items': items.map((i) => i.toMap()).toList(),
    'total': total,
    'status': status,
    'address': address,
    'customerName': customerName,
    'phone': phone,
    'createdAt': Timestamp.fromDate(createdAt),
    if (estimatedDelivery != null)
      'estimatedDelivery': Timestamp.fromDate(estimatedDelivery!),
  };
}
