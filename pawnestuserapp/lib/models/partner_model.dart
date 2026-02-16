import 'package:cloud_firestore/cloud_firestore.dart';

class PartnerModel {
  final String uid;
  final String businessName;
  final String profilePic;
  final double basePrice;
  final String address;
  final double avgRating;
  final bool isApproved;
  final List<String> pets; // Changed dynamic to String for safety
  final String description;
  final List<String> amenities;
  final GeoPoint? location;

  PartnerModel({
    required this.uid,
    required this.businessName,
    required this.profilePic,
    required this.basePrice,
    required this.address,
    required this.avgRating,
    required this.isApproved,
    required this.pets,
    required this.description,
    required this.amenities,
    this.location,
  });

  factory PartnerModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>? ?? {};

    return PartnerModel(
      uid: doc.id,
      businessName: data['businessName'] ?? 'Unnamed Hostel',
      profilePic: data['profilePic'] ?? '',
      basePrice: (data['basePrice'] as num? ?? 0).toDouble(),
      address: data['address'] ?? 'No address',
      avgRating: (data['avgRating'] as num? ?? 0.0).toDouble(),
      isApproved: data['isApproved'] ?? false,
      description: data['description'] ?? 'No description provided.',
      // Safer parsing for List<String>
      pets: (data['pets'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      amenities: _parseAmenities(data['amenities']),
      location: data['location'] as GeoPoint?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'businessName': businessName,
      'profilePic': profilePic,
      'basePrice': basePrice,
      'address': address,
      'avgRating': avgRating,
      'isApproved': isApproved,
      'description': description,
      'pets': pets,
      'amenities': amenities,
      'location': location,
    };
  }

  // ... copyWith and Getters stay the same ...

  static List<String> _parseAmenities(dynamic amenitiesData) {
    if (amenitiesData == null) return [];
    if (amenitiesData is Map) {
      return amenitiesData.entries
          .where((e) => e.value == true)
          .map((e) => e.key.toString())
          .toList();
    }
    if (amenitiesData is Iterable) {
      return amenitiesData.map((e) => e.toString()).toList();
    }
    return [];
  }
}