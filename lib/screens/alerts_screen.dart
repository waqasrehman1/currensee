import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/alert_model.dart';
import '../providers/alert_provider.dart';
import '../providers/currency_provider.dart';
import '../utils/constants.dart';
import '../widgets/custom_button.dart';

class AlertsScreen extends StatelessWidget {
  const AlertsScreen({super.key});

  void _showAddAlertDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: const _AddAlertSheet(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final alertProvider = Provider.of<AlertProvider>(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Rate Alerts'),
        backgroundColor: AppConstants.primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddAlertDialog(context),
        backgroundColor: AppConstants.secondaryColor,
        child: const Icon(Icons.add_alert_rounded, color: Colors.white),
      ),
      body: alertProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : alertProvider.alerts.isEmpty
              ? _buildEmptyState(context)
              : ListView.builder(
                  padding: const EdgeInsets.all(AppConstants.paddingMedium),
                  itemCount: alertProvider.alerts.length,
                  itemBuilder: (context, index) {
                    final alert = alertProvider.alerts[index];
                    return _buildAlertCard(context, alert, isDark, alertProvider);
                  },
                ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.notifications_off_outlined,
            size: 80,
            color: Colors.grey.withValues(alpha: 0.4),
          ),
          const SizedBox(height: 16),
          Text(
            'No alerts yet',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: Colors.grey,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            'Create an alert to get notified when\na currency reaches your target rate.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }

  Widget _buildAlertCard(
    BuildContext context,
    AlertModel alert,
    bool isDark,
    AlertProvider provider,
  ) {
    final iconColor = alert.isGreater ? AppConstants.successColor : AppConstants.errorColor;
    final icon = alert.isGreater ? Icons.trending_up_rounded : Icons.trending_down_rounded;

    return Dismissible(
      key: Key(alert.id ?? alert.createdAt.toString()),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: AppConstants.errorColor,
          borderRadius: BorderRadius.circular(AppConstants.borderRadius),
        ),
        child: const Icon(Icons.delete_forever, color: Colors.white, size: 28),
      ),
      onDismissed: (_) {
        if (alert.id != null) {
          provider.deleteAlert(alert.id!);
        }
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xff1E1E1E) : Colors.white,
          borderRadius: BorderRadius.circular(AppConstants.borderRadius),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
          border: Border.all(
            color: alert.isActive
                ? AppConstants.primaryColor.withValues(alpha: 0.3)
                : Colors.transparent,
            width: 1,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: alert.isActive
                      ? iconColor.withValues(alpha: 0.15)
                      : Colors.grey.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  color: alert.isActive ? iconColor : Colors.grey,
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          '${alert.fromCurrency} → ${alert.toCurrency}',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: alert.isActive ? null : Colors.grey,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Target: ${alert.targetRate.toStringAsFixed(4)}',
                      style: TextStyle(
                        fontSize: 14,
                        color: alert.isActive
                            ? (isDark ? Colors.white70 : Colors.black87)
                            : Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
              Switch(
                value: alert.isActive,
                activeThumbColor: AppConstants.primaryColor,
                onChanged: (val) {
                  if (alert.id != null) {
                    provider.toggleAlert(alert.id!, val);
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AddAlertSheet extends StatefulWidget {
  const _AddAlertSheet();

  @override
  State<_AddAlertSheet> createState() => _AddAlertSheetState();
}

class _AddAlertSheetState extends State<_AddAlertSheet> {
  String? _fromCurrency;
  String? _toCurrency;
  final _rateController = TextEditingController();
  bool _isGreater = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _rateController.dispose();
    super.dispose();
  }

  void _saveAlert() async {
    if (_fromCurrency == null || _toCurrency == null || _rateController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all fields')),
      );
      return;
    }

    final targetRate = double.tryParse(_rateController.text);
    if (targetRate == null || targetRate <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Invalid target rate')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final alertProvider = Provider.of<AlertProvider>(context, listen: false);
      final newAlert = AlertModel(
        fromCurrency: _fromCurrency!,
        toCurrency: _toCurrency!,
        targetRate: targetRate,
        isGreater: _isGreater,
        createdAt: DateTime.now(),
      );

      await alertProvider.addAlert(newAlert);

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Alert created successfully!'),
            backgroundColor: AppConstants.successColor,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: AppConstants.errorColor,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final currencyProvider = Provider.of<CurrencyProvider>(context, listen: false);
    final currencies = currencyProvider.currencies.keys.toList();

    _fromCurrency ??= currencyProvider.fromCurrency;
    _toCurrency ??= currencyProvider.toCurrency;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xff1E1E1E) : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.all(AppConstants.paddingLarge),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Create Alert',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Currency selectors
          Row(
            children: [
              Expanded(
                child: _buildDropdown(
                  'From',
                  _fromCurrency!,
                  currencies,
                  (val) => setState(() => _fromCurrency = val),
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Icon(Icons.arrow_forward_rounded, color: Colors.grey),
              ),
              Expanded(
                child: _buildDropdown(
                  'To',
                  _toCurrency!,
                  currencies,
                  (val) => setState(() => _toCurrency = val),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Condition Switch
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.grey.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppConstants.borderRadius),
            ),
            child: Row(
              children: [
                const Text(
                  'Alert me when rate goes:',
                  style: TextStyle(fontSize: 14),
                ),
                const Spacer(),
                DropdownButtonHideUnderline(
                  child: DropdownButton<bool>(
                    value: _isGreater,
                    items: const [
                      DropdownMenuItem(
                        value: true,
                        child: Text('Above ⬆', style: TextStyle(color: AppConstants.successColor, fontWeight: FontWeight.bold)),
                      ),
                      DropdownMenuItem(
                        value: false,
                        child: Text('Below ⬇', style: TextStyle(color: AppConstants.errorColor, fontWeight: FontWeight.bold)),
                      ),
                    ],
                    onChanged: (val) {
                      if (val != null) setState(() => _isGreater = val);
                    },
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Target Rate Input
          const Text(
            'Target Rate',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _rateController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
            decoration: InputDecoration(
              hintText: '0.00',
              prefixText: '1 $_fromCurrency = ',
              prefixStyle: const TextStyle(
                fontSize: 18,
                color: Colors.grey,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppConstants.borderRadius),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppConstants.paddingMedium,
                vertical: AppConstants.paddingMedium,
              ),
            ),
          ),
          const SizedBox(height: 32),

          // Save Button
          CustomButton(
            text: 'Save Alert',
            onPressed: _saveAlert,
            isLoading: _isLoading,
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildDropdown(
    String label,
    String value,
    List<String> items,
    void Function(String?) onChanged,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade300),
            borderRadius: BorderRadius.circular(AppConstants.borderRadius),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              isExpanded: true,
              value: items.contains(value) ? value : null,
              items: items.map((String currency) {
                return DropdownMenuItem<String>(
                  value: currency,
                  child: Text(
                    currency,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                );
              }).toList(),
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }
}
