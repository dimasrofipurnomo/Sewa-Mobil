import 'package:modul6_api/models/booking_model.dart';

class PaymentModel {
  final String? id;
  final dynamic booking; // Can be String ID or BookingModel
  final double amount;
  final String paymentMethod;
  final String status; // pending, verified, refunded
  final String? transactionId;
  final DateTime? paymentDate;
  final String? proofOfPayment; // URL to image if any
  final String? bankName;
  final String? accountNumber;
  final String? accountName;

  PaymentModel({
    this.id,
    required this.booking,
    required this.amount,
    required this.paymentMethod,
    this.status = 'pending',
    this.transactionId,
    this.paymentDate,
    this.proofOfPayment,
    this.bankName,
    this.accountNumber,
    this.accountName,
  });

  BookingModel? get bookingDetails => booking is BookingModel ? booking as BookingModel : null;

  factory PaymentModel.fromJson(Map<String, dynamic> json) {
    try {
      return PaymentModel(
        id: json['_id']?.toString(),
        booking: json['booking'] is Map<String, dynamic>
            ? BookingModel.fromJson(json['booking'])
            : (json['booking'] ?? json['bookingId'])?.toString(),
        amount: (json['amount'] as num?)?.toDouble() ?? 0,
        paymentMethod: (json['method'] ?? json['paymentMethod'])?.toString() ?? 'transfer_bank',
        status: json['status']?.toString() ?? 'pending',
        transactionId: json['transactionId']?.toString(),
        paymentDate: json['paidAt'] != null
            ? DateTime.tryParse(json['paidAt'].toString())
            : (json['paymentDate'] != null ? DateTime.tryParse(json['paymentDate'].toString()) : null),
        proofOfPayment: json['proofOfPayment']?.toString(),
        bankName: json['bankName']?.toString(),
        accountNumber: json['accountNumber']?.toString(),
        accountName: json['accountName']?.toString(),
      );
    } catch (e) {
      print('ERROR parsing PaymentModel: $e');
      print('JSON data: $json');
      rethrow;
    }
  }

  Map<String, dynamic> toJson() {
    // Normalise method key for API validation
    String normalisedMethod = 'transfer_bank';
    final m = paymentMethod.toLowerCase();
    if (m.contains('transfer') || m.contains('bank')) {
      normalisedMethod = 'transfer_bank';
    } else if (m.contains('wallet') || m.contains('e-')) {
      normalisedMethod = 'e_wallet';
    } else if (m.contains('credit') || m.contains('kredit')) {
      normalisedMethod = 'kartu_kredit';
    } else if (m.contains('debit')) {
      normalisedMethod = 'kartu_debit';
    } else if (m.contains('tunai') || m.contains('cash')) {
      normalisedMethod = 'tunai';
    }

    final map = <String, dynamic>{
      'bookingId': booking is BookingModel ? (booking as BookingModel).id : booking,
      'amount': amount,
      'method': normalisedMethod,
    };
    if (transactionId != null && transactionId!.isNotEmpty) map['transactionId'] = transactionId;
    if (bankName != null && bankName!.isNotEmpty) map['bankName'] = bankName;
    if (accountNumber != null && accountNumber!.isNotEmpty) map['accountNumber'] = accountNumber;
    if (accountName != null && accountName!.isNotEmpty) map['accountName'] = accountName;
    return map;
  }
}
