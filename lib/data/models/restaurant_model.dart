import 'package:cloud_firestore/cloud_firestore.dart';

class RestaurantModel {
  final String restaurantId;
  final String name;
  final String ownerName;
  final String phone;
  final String email;
  final String address;
  final String gstNumber;
  final double gstPercentage;
  final String logoUrl;
  final int totalTables;
  final bool invoiceWithGst;
  final String ownerPassword;
  final String subscriptionPlan;
  final DateTime subscriptionExpiry;
  final DateTime createdAt;

  RestaurantModel({
    required this.restaurantId,
    required this.name,
    required this.ownerName,
    required this.phone,
    required this.email,
    required this.address,
    required this.gstNumber,
    required this.gstPercentage,
    required this.logoUrl,
    required this.totalTables,
    required this.invoiceWithGst,
    required this.ownerPassword,
    required this.subscriptionPlan,
    required this.subscriptionExpiry,
    required this.createdAt,
  });

  factory RestaurantModel.fromMap(Map<String, dynamic> map, String id) {
    return RestaurantModel(
      restaurantId: id,
      name: map['name'] ?? '',
      ownerName: map['owner_name'] ?? '',
      phone: map['phone'] ?? '',
      email: map['email'] ?? '',
      address: map['address'] ?? '',
      gstNumber: map['gst_number'] ?? '',
      gstPercentage: (map['gst_percentage'] ?? 0).toDouble(),
      logoUrl: map['logo_url'] ?? '',
      totalTables: map['total_tables'] ?? 0,
      invoiceWithGst: map['invoice_with_gst'] ?? false,
      ownerPassword: map['owner_password'] ?? '',
      subscriptionPlan: map['subscription_plan'] ?? 'free',
      subscriptionExpiry: (map['subscription_expiry'] as Timestamp).toDate(),
      createdAt: (map['created_at'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'owner_name': ownerName,
      'phone': phone,
      'email': email,
      'address': address,
      'gst_number': gstNumber,
      'gst_percentage': gstPercentage,
      'logo_url': logoUrl,
      'total_tables': totalTables,
      'invoice_with_gst': invoiceWithGst,
      'owner_password': ownerPassword,
      'subscription_plan': subscriptionPlan,
      'subscription_expiry': Timestamp.fromDate(subscriptionExpiry),
      'created_at': Timestamp.fromDate(createdAt),
    };
  }

  RestaurantModel copyWith({
    String? name,
    String? ownerName,
    String? phone,
    String? email,
    String? address,
    String? gstNumber,
    double? gstPercentage,
    String? logoUrl,
    int? totalTables,
    bool? invoiceWithGst,
    String? ownerPassword,
    String? subscriptionPlan,
    DateTime? subscriptionExpiry,
  }) {
    return RestaurantModel(
      restaurantId: restaurantId,
      name: name ?? this.name,
      ownerName: ownerName ?? this.ownerName,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      address: address ?? this.address,
      gstNumber: gstNumber ?? this.gstNumber,
      gstPercentage: gstPercentage ?? this.gstPercentage,
      logoUrl: logoUrl ?? this.logoUrl,
      totalTables: totalTables ?? this.totalTables,
      invoiceWithGst: invoiceWithGst ?? this.invoiceWithGst,
      ownerPassword: ownerPassword ?? this.ownerPassword,
      subscriptionPlan: subscriptionPlan ?? this.subscriptionPlan,
      subscriptionExpiry: subscriptionExpiry ?? this.subscriptionExpiry,
      createdAt: createdAt,
    );
  }
}