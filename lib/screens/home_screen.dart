import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../utils/constants.dart';
import '../providers/currency_provider.dart';
import '../models/conversion_model.dart';
import '../services/database_service.dart';
import '../widgets/historical_chart.dart';
import 'history_screen.dart';
import 'alerts_screen.dart';
import 'news_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = const [
    _ConverterTab(),
    AlertsScreen(),
    HistoryScreen(),
    NewsScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.1),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) => setState(() => _currentIndex = index),
          type: BottomNavigationBarType.fixed,
          selectedItemColor: AppConstants.primaryColor,
          unselectedItemColor: Colors.grey,
          selectedFontSize: 10,
          unselectedFontSize: 10,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.currency_exchange_rounded),
              activeIcon: Icon(Icons.currency_exchange_rounded),
              label: 'Convert',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.notifications_active_rounded),
              activeIcon: Icon(Icons.notifications_active_rounded),
              label: 'Alerts',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.history_rounded),
              activeIcon: Icon(Icons.history_rounded),
              label: 'History',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.article_rounded),
              activeIcon: Icon(Icons.article_rounded),
              label: 'News',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.settings_rounded),
              activeIcon: Icon(Icons.settings_rounded),
              label: 'Settings',
            ),
          ],
        ),
      ),
    );
  }
}

/// The converter tab - extracted from old HomeScreen
class _ConverterTab extends StatefulWidget {
  const _ConverterTab();

  @override
  State<_ConverterTab> createState() => _ConverterTabState();
}

class _ConverterTabState extends State<_ConverterTab>
    with SingleTickerProviderStateMixin {
  final TextEditingController _amountController =
      TextEditingController(text: '1.0');
  final DatabaseService _databaseService = DatabaseService();
  bool _isSaving = false;
  late AnimationController _saveAnimController;

  @override
  void initState() {
    super.initState();
    _saveAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
  }

  @override
  void dispose() {
    _amountController.dispose();
    _saveAnimController.dispose();
    super.dispose();
  }

  /// Save current conversion to Firestore history
  Future<void> _saveConversion(CurrencyProvider provider) async {
    if (provider.convertedAmount == 0 || provider.isLoading) return;

    setState(() => _isSaving = true);
    _saveAnimController.forward();

    try {
      final rate = provider.amount == 0
          ? 0.0
          : provider.convertedAmount / provider.amount;

      final conversion = ConversionModel(
        fromCurrency: provider.fromCurrency,
        toCurrency: provider.toCurrency,
        amount: provider.amount,
        result: provider.convertedAmount,
        rate: rate,
        timestamp: DateTime.now(),
      );

      await _databaseService.saveConversion(conversion);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.check_circle, color: Colors.white, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Saved: ${conversion.displayString}',
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            backgroundColor: AppConstants.successColor,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to save: $e'),
            backgroundColor: AppConstants.errorColor,
          ),
        );
      }
    } finally {
      _saveAnimController.reverse();
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<CurrencyProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('CurrenSee'),
        backgroundColor: AppConstants.primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SafeArea(
        child: provider.currencies.isEmpty && provider.isLoading
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                padding: const EdgeInsets.all(AppConstants.paddingLarge),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (provider.errorMessage != null)
                      Container(
                        padding: const EdgeInsets.all(12),
                        margin: const EdgeInsets.only(bottom: 20),
                        decoration: BoxDecoration(
                          color:
                              AppConstants.errorColor.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(
                              AppConstants.borderRadius),
                          border:
                              Border.all(color: AppConstants.errorColor),
                        ),
                        child: Text(
                          provider.errorMessage!,
                          style: const TextStyle(
                              color: AppConstants.errorColor),
                        ),
                      ),

                    // Amount Input
                    Container(
                      padding:
                          const EdgeInsets.all(AppConstants.paddingLarge),
                      decoration: BoxDecoration(
                        color: Theme.of(context).cardColor,
                        borderRadius: BorderRadius.circular(
                            AppConstants.borderRadius),
                        boxShadow: [
                          BoxShadow(
                            color:
                                Colors.black.withValues(alpha: 0.05),
                            blurRadius: 10,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Amount',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Colors.grey,
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextField(
                            controller: _amountController,
                            keyboardType:
                                const TextInputType.numberWithOptions(
                                    decimal: true),
                            style: const TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                            ),
                            decoration: const InputDecoration(
                              border: InputBorder.none,
                              prefixIcon:
                                  Icon(Icons.attach_money, size: 32),
                            ),
                            onChanged: (value) {
                              final double? amount =
                                  double.tryParse(value);
                              if (amount != null) {
                                provider.setAmount(amount);
                              }
                            },
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Currencies Selection
                    Row(
                      children: [
                        Expanded(
                          child: _buildCurrencyDropdown(
                            label: 'From',
                            value: provider.fromCurrency,
                            items:
                                provider.currencies.keys.toList(),
                            onChanged: (val) {
                              if (val != null) {
                                provider.setFromCurrency(val);
                              }
                            },
                          ),
                        ),

                        // Swap Button
                        Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16),
                          child: CircleAvatar(
                            backgroundColor: AppConstants.primaryColor
                                .withValues(alpha: 0.1),
                            child: IconButton(
                              icon: const Icon(Icons.swap_horiz,
                                  color: AppConstants.primaryColor),
                              onPressed: provider.swapCurrencies,
                            ),
                          ),
                        ),

                        Expanded(
                          child: _buildCurrencyDropdown(
                            label: 'To',
                            value: provider.toCurrency,
                            items:
                                provider.currencies.keys.toList(),
                            onChanged: (val) {
                              if (val != null) {
                                provider.setToCurrency(val);
                              }
                            },
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 32),

                    // Result Display
                    Container(
                      padding:
                          const EdgeInsets.all(AppConstants.paddingLarge),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [
                            AppConstants.primaryColor,
                            AppConstants.secondaryColor
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(
                            AppConstants.borderRadius),
                      ),
                      child: Column(
                        children: [
                          const Text(
                            'Converted Amount',
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.white70,
                            ),
                          ),
                          const SizedBox(height: 12),
                          provider.isLoading
                              ? const CircularProgressIndicator(
                                  color: Colors.white)
                              : Text(
                                  '${provider.convertedAmount.toStringAsFixed(2)} ${provider.toCurrency}',
                                  style: const TextStyle(
                                    fontSize: 36,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                          const SizedBox(height: 8),
                          Text(
                            '1 ${provider.fromCurrency} = ${(provider.convertedAmount / (provider.amount == 0 ? 1 : provider.amount)).toStringAsFixed(4)} ${provider.toCurrency}',
                            style: const TextStyle(
                              fontSize: 14,
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    const SizedBox(height: 24),
                    
                    // Historical Chart
                    if (provider.fromCurrency.isNotEmpty && provider.toCurrency.isNotEmpty)
                      HistoricalChart(
                        fromCurrency: provider.fromCurrency,
                        toCurrency: provider.toCurrency,
                        days: 7,
                      ),
                    
                    const SizedBox(height: 24),
                    
                    // Save Button
                    // Save Conversion Button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _isSaving || provider.isLoading
                            ? null
                            : () => _saveConversion(provider),
                        icon: _isSaving
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.save_rounded),
                        label: Text(
                          _isSaving
                              ? 'Saving...'
                              : 'Save to History',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppConstants.secondaryColor,
                          foregroundColor: Colors.white,
                          minimumSize: const Size(double.infinity, 52),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                                AppConstants.borderRadius),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildCurrencyDropdown({
    required String label,
    required String value,
    required List<String> items,
    required void Function(String?) onChanged,
  }) {
    // Make sure current value is in items, else select first item
    String safeValue = items.contains(value)
        ? value
        : (items.isNotEmpty ? items.first : '');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade300),
            borderRadius:
                BorderRadius.circular(AppConstants.borderRadius),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              isExpanded: true,
              value: safeValue.isNotEmpty ? safeValue : null,
              items: items.map((String currency) {
                return DropdownMenuItem<String>(
                  value: currency,
                  child: Text(
                    currency,
                    style:
                        const TextStyle(fontWeight: FontWeight.bold),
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
