import 'package:cloud_firestore/cloud_firestore.dart';

class ConversionModel {
  final String? id;
  final String fromCurrency;
  final String toCurrency;
  final double amount;
  final double result;
  final double rate;
  final DateTime timestamp;

  ConversionModel({
    this.id,
    required this.fromCurrency,
    required this.toCurrency,
    required this.amount,
    required this.result,
    required this.rate,
    required this.timestamp,
  });

  /// Create from Firestore document snapshot
  factory ConversionModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ConversionModel(
      id: doc.id,
      fromCurrency: data['fromCurrency'] ?? '',
      toCurrency: data['toCurrency'] ?? '',
      amount: (data['amount'] as num?)?.toDouble() ?? 0.0,
      result: (data['result'] as num?)?.toDouble() ?? 0.0,
      rate: (data['rate'] as num?)?.toDouble() ?? 0.0,
      timestamp: (data['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  /// Convert to Firestore-compatible map
  Map<String, dynamic> toFirestore() {
    return {
      'fromCurrency': fromCurrency,
      'toCurrency': toCurrency,
      'amount': amount,
      'result': result,
      'rate': rate,
      'timestamp': Timestamp.fromDate(timestamp),
    };
  }

  /// Formatted display string for the conversion
  String get displayString =>
      '${amount.toStringAsFixed(2)} $fromCurrency → ${result.toStringAsFixed(2)} $toCurrency';

  /// Formatted rate string
  String get rateString => '1 $fromCurrency = ${rate.toStringAsFixed(4)} $toCurrency';
}
