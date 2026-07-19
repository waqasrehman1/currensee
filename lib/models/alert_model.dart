import 'package:cloud_firestore/cloud_firestore.dart';

class AlertModel {
  final String? id;
  final String fromCurrency;
  final String toCurrency;
  final double targetRate;
  final bool isGreater;
  final bool isActive;
  final DateTime createdAt;

  AlertModel({
    this.id,
    required this.fromCurrency,
    required this.toCurrency,
    required this.targetRate,
    required this.isGreater,
    this.isActive = true,
    required this.createdAt,
  });

  factory AlertModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return AlertModel(
      id: doc.id,
      fromCurrency: data['fromCurrency'] ?? '',
      toCurrency: data['toCurrency'] ?? '',
      targetRate: (data['targetRate'] as num?)?.toDouble() ?? 0.0,
      isGreater: data['isGreater'] ?? true,
      isActive: data['isActive'] ?? true,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'fromCurrency': fromCurrency,
      'toCurrency': toCurrency,
      'targetRate': targetRate,
      'isGreater': isGreater,
      'isActive': isActive,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  AlertModel copyWith({
    String? id,
    String? fromCurrency,
    String? toCurrency,
    double? targetRate,
    bool? isGreater,
    bool? isActive,
    DateTime? createdAt,
  }) {
    return AlertModel(
      id: id ?? this.id,
      fromCurrency: fromCurrency ?? this.fromCurrency,
      toCurrency: toCurrency ?? this.toCurrency,
      targetRate: targetRate ?? this.targetRate,
      isGreater: isGreater ?? this.isGreater,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
