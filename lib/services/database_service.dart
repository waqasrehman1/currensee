import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/conversion_model.dart';
import '../models/alert_model.dart';

class DatabaseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Get the current user's UID
  String? get _uid => _auth.currentUser?.uid;

  /// Reference to user's conversions subcollection
  CollectionReference get _conversionsRef {
    if (_uid == null) throw Exception('User not logged in');
    return _firestore
        .collection('users')
        .doc(_uid)
        .collection('conversions');
  }

  /// Save a conversion to Firestore
  Future<void> saveConversion(ConversionModel conversion) async {
    if (_uid == null) return;
    await _conversionsRef.add(conversion.toFirestore());
  }

  /// Get all conversions for current user, ordered by timestamp (newest first)
  Future<List<ConversionModel>> getConversions({int limit = 50}) async {
    if (_uid == null) return [];
    
    final snapshot = await _conversionsRef
        .orderBy('timestamp', descending: true)
        .limit(limit)
        .get();

    return snapshot.docs
        .map((doc) => ConversionModel.fromFirestore(doc))
        .toList();
  }

  /// Stream of conversions (real-time updates)
  Stream<List<ConversionModel>> conversionsStream({int limit = 50}) {
    if (_uid == null) return Stream.value([]);
    
    return _conversionsRef
        .orderBy('timestamp', descending: true)
        .limit(limit)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ConversionModel.fromFirestore(doc))
            .toList());
  }

  /// Delete a specific conversion
  Future<void> deleteConversion(String conversionId) async {
    if (_uid == null) return;
    await _conversionsRef.doc(conversionId).delete();
  }

  /// Clear all conversion history for user
  Future<void> clearHistory() async {
    if (_uid == null) return;
    final snapshot = await _conversionsRef.get();
    final batch = _firestore.batch();
    for (var doc in snapshot.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }

  /// Save user default currency preference to Firestore
  Future<void> saveDefaultCurrency(String currencyCode) async {
    if (_uid == null) return;
    await _firestore.collection('users').doc(_uid).update({
      'defaultCurrency': currencyCode,
    });
  }

  /// Get user's default currency from Firestore
  Future<String?> getDefaultCurrency() async {
    if (_uid == null) return null;
    final doc = await _firestore.collection('users').doc(_uid).get();
    final data = doc.data();
    return data?['defaultCurrency'] as String?;
  }

  /// Reference to user's alerts subcollection
  CollectionReference get _alertsRef {
    if (_uid == null) throw Exception('User not logged in');
    return _firestore.collection('users').doc(_uid).collection('alerts');
  }

  /// Save an alert to Firestore
  Future<void> saveAlert(AlertModel alert) async {
    if (_uid == null) return;
    if (alert.id == null) {
      await _alertsRef.add(alert.toFirestore());
    } else {
      await _alertsRef.doc(alert.id).update(alert.toFirestore());
    }
  }

  /// Stream of alerts (real-time updates)
  Stream<List<AlertModel>> alertsStream() {
    if (_uid == null) return Stream.value([]);
    
    return _alertsRef
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => AlertModel.fromFirestore(doc))
            .toList());
  }

  /// Toggle an alert's active status
  Future<void> toggleAlert(String alertId, bool isActive) async {
    if (_uid == null) return;
    await _alertsRef.doc(alertId).update({'isActive': isActive});
  }

  /// Delete an alert
  Future<void> deleteAlert(String alertId) async {
    if (_uid == null) return;
    await _alertsRef.doc(alertId).delete();
  }

  /// Get all active alerts for current user
  Future<List<AlertModel>> getActiveAlerts() async {
    if (_uid == null) return [];
    
    final snapshot = await _alertsRef
        .where('isActive', isEqualTo: true)
        .get();

    return snapshot.docs
        .map((doc) => AlertModel.fromFirestore(doc))
        .toList();
  }

  /// Submit user feedback
  Future<void> submitFeedback(int rating, String message) async {
    if (_uid == null) throw Exception('User not logged in');
    
    await _firestore.collection('feedback').add({
      'uid': _uid,
      'rating': rating,
      'message': message,
      'timestamp': FieldValue.serverTimestamp(),
    });
  }
}
