import 'package:modul6_api/models/car_model.dart';
import 'package:modul6_api/models/user_model.dart';

class BookingModel {
  final String? id;
  final dynamic user; // Can be String ID or UserModel
  final dynamic car;  // Can be String ID or CarModel
  final DateTime startDate;
  final DateTime endDate;
  final String pickupLocation;
  final String returnLocation;
  final String? notes;
  final int? totalDays;
  final double? totalPrice;
  final String status; // pending, confirmed, cancelled, completed
  final String paymentStatus; // pending, partial, paid, refunded
  final DateTime? createdAt;

  BookingModel({
    this.id,
    required this.user,
    required this.car,
    required this.startDate,
    required this.endDate,
    required this.pickupLocation,
    required this.returnLocation,
    this.notes,
    this.totalDays,
    this.totalPrice,
    this.status = 'pending',
    this.paymentStatus = 'pending',
    this.createdAt,
  });

  CarModel? get carDetails => car is CarModel ? car as CarModel : null;
  UserModel? get userDetails => user is UserModel ? user as UserModel : null;

  factory BookingModel.fromJson(Map<String, dynamic> json) {
    try {
      return BookingModel(
        id: json['_id'] as String?,
        user: (json['userId'] ?? json['user']) is Map<String, dynamic>
            ? UserModel.fromJson(json['userId'] ?? json['user'])
            : (json['userId'] ?? json['user'])?.toString(),
        car: (json['carId'] ?? json['car']) is Map<String, dynamic>
            ? CarModel.fromJson(json['carId'] ?? json['car'])
            : (json['carId'] ?? json['car'])?.toString(),
        startDate: json['startDate'] != null 
            ? DateTime.tryParse(json['startDate'].toString()) ?? DateTime.now() 
            : DateTime.now(),
        endDate: json['endDate'] != null 
            ? DateTime.tryParse(json['endDate'].toString()) ?? DateTime.now() 
            : DateTime.now(),
        pickupLocation: json['pickupLocation']?.toString() ?? '',
        returnLocation: json['returnLocation']?.toString() ?? '',
        notes: json['notes']?.toString(),
        totalDays: json['totalDays'] is int ? json['totalDays'] as int : int.tryParse(json['totalDays']?.toString() ?? ''),
        totalPrice: (json['totalPrice'] as num?)?.toDouble() ?? 0.0,
        status: json['status']?.toString() ?? 'pending',
        paymentStatus: json['paymentStatus']?.toString() ?? 'pending',
        createdAt: json['createdAt'] != null
            ? DateTime.tryParse(json['createdAt'].toString())
            : null,
      );
    } catch (e) {
      print('ERROR parsing BookingModel: $e');
      print('JSON data: $json');
      rethrow;
    }
  }

  Map<String, dynamic> toJson() {
    final carId = car is CarModel ? (car as CarModel).id : car;
    String formatDate(DateTime date) => 
        "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";

    return {
      'car': carId,
      'startDate': formatDate(startDate),
      'endDate': formatDate(endDate),
      'pickupLocation': pickupLocation,
      'returnLocation': returnLocation,
      if (notes != null) 'notes': notes,
    };
  }
}
