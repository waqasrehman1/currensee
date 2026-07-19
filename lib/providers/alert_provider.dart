import 'dart:async';
import 'package:flutter/material.dart';
import '../models/alert_model.dart';
import '../services/database_service.dart';

class AlertProvider with ChangeNotifier {
  final DatabaseService _databaseService = DatabaseService();
  
  List<AlertModel> _alerts = [];
  bool _isLoading = false;
  String? _errorMessage;
  StreamSubscription<List<AlertModel>>? _alertsSubscription;

  List<AlertModel> get alerts => _alerts;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  AlertProvider() {
    _init();
  }

  void _init() {
    _isLoading = true;
    notifyListeners();

    _alertsSubscription = _databaseService.alertsStream().listen(
      (alertList) {
        _alerts = alertList;
        _isLoading = false;
        _errorMessage = null;
        notifyListeners();
      },
      onError: (error) {
        _errorMessage = error.toString();
        _isLoading = false;
        notifyListeners();
      },
    );
  }

  Future<void> addAlert(AlertModel alert) async {
    try {
      await _databaseService.saveAlert(alert);
    } catch (e) {
      _errorMessage = 'Failed to add alert: $e';
      notifyListeners();
      rethrow;
    }
  }

  Future<void> toggleAlert(String alertId, bool isActive) async {
    try {
      await _databaseService.toggleAlert(alertId, isActive);
    } catch (e) {
      _errorMessage = 'Failed to update alert: $e';
      notifyListeners();
      rethrow;
    }
  }

  Future<void> deleteAlert(String alertId) async {
    try {
      await _databaseService.deleteAlert(alertId);
    } catch (e) {
      _errorMessage = 'Failed to delete alert: $e';
      notifyListeners();
      rethrow;
    }
  }

  @override
  void dispose() {
    _alertsSubscription?.cancel();
    super.dispose();
  }
}
