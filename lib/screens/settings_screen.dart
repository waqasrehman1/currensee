import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../utils/constants.dart';
import '../providers/theme_provider.dart';
import '../providers/currency_provider.dart';
import '../services/auth_service.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/database_service.dart';
import 'login_screen.dart';
import 'faq_screen.dart';
import 'feedback_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final AuthService _authService = AuthService();
  final DatabaseService _databaseService = DatabaseService();
  String? _defaultCurrency;
  bool _isLoadingDefault = true;

  @override
  void initState() {
    super.initState();
    _loadDefaultCurrency();
  }

  Future<void> _loadDefaultCurrency() async {
    final saved = await _databaseService.getDefaultCurrency();
    if (mounted) {
      setState(() {
        _defaultCurrency = saved;
        _isLoadingDefault = false;
      });
    }
  }

  void _logout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.borderRadius),
        ),
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppConstants.errorColor,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Logout'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _authService.signOut();
      if (mounted) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => const LoginScreen()),
          (route) => false,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final currencyProvider = Provider.of<CurrencyProvider>(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final user = _authService.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: AppConstants.primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppConstants.paddingMedium),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Profile Section
            _buildSectionCard(
              isDark: isDark,
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: AppConstants.primaryColor.withValues(alpha: 0.15),
                    child: Text(
                      (user?.displayName ?? user?.email ?? 'U')
                          .substring(0, 1)
                          .toUpperCase(),
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: AppConstants.primaryColor,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user?.displayName ?? 'User',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          user?.email ?? '',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[500],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Appearance Section
            _buildSectionTitle('Appearance'),
            const SizedBox(height: 8),
            _buildSectionCard(
              isDark: isDark,
              child: Column(
                children: [
                  // Theme Toggle
                  _buildSettingTile(
                    icon: isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                    iconColor: isDark ? Colors.amber : AppConstants.primaryColor,
                    title: 'Dark Mode',
                    subtitle: themeProvider.themeMode == ThemeMode.system
                        ? 'Following system'
                        : (isDark ? 'On' : 'Off'),
                    trailing: Switch(
                      value: themeProvider.isDarkMode,
                      onChanged: (_) => themeProvider.toggleTheme(),
                      activeThumbColor: AppConstants.primaryColor,
                    ),
                  ),
                  const Divider(height: 1),
                  // System theme option
                  _buildSettingTile(
                    icon: Icons.phone_android_rounded,
                    iconColor: Colors.grey,
                    title: 'Follow System Theme',
                    subtitle: 'Use device theme setting',
                    trailing: Switch(
                      value: themeProvider.themeMode == ThemeMode.system,
                      onChanged: (val) {
                        if (val) {
                          themeProvider.setThemeMode(ThemeMode.system);
                        } else {
                          themeProvider.setThemeMode(
                            isDark ? ThemeMode.dark : ThemeMode.light,
                          );
                        }
                      },
                      activeThumbColor: AppConstants.primaryColor,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Currency Preferences Section
            _buildSectionTitle('Currency Preferences'),
            const SizedBox(height: 8),
            _buildSectionCard(
              isDark: isDark,
              child: Column(
                children: [
                  // Default Currency
                  _buildSettingTile(
                    icon: Icons.monetization_on_rounded,
                    iconColor: AppConstants.secondaryColor,
                    title: 'Default Currency',
                    subtitle: _isLoadingDefault
                        ? 'Loading...'
                        : (_defaultCurrency ?? 'USD'),
                    trailing: _isLoadingDefault
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : DropdownButton<String>(
                            value: _defaultCurrency ??
                                currencyProvider.fromCurrency,
                            underline: const SizedBox(),
                            items: currencyProvider.currencies.keys
                                .map((code) => DropdownMenuItem(
                                      value: code,
                                      child: Text(
                                        code,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ))
                                .toList(),
                            onChanged: (val) async {
                              if (val != null) {
                                setState(() => _defaultCurrency = val);
                                await _databaseService
                                    .saveDefaultCurrency(val);
                                currencyProvider.setFromCurrency(val);
                                if (mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        'Default currency set to $val',
                                      ),
                                      backgroundColor:
                                          AppConstants.successColor,
                                    ),
                                  );
                                }
                              }
                            },
                          ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Support Section
            _buildSectionTitle('Help & Support'),
            const SizedBox(height: 8),
            _buildSectionCard(
              isDark: isDark,
              child: Column(
                children: [
                  InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const FAQScreen()),
                      );
                    },
                    child: _buildSettingTile(
                      icon: Icons.help_outline_rounded,
                      iconColor: Colors.blueAccent,
                      title: 'Help & FAQ',
                      subtitle: 'How to use CurrenSee',
                      trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16, color: Colors.grey),
                    ),
                  ),
                  const Divider(height: 1),
                  InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const FeedbackScreen()),
                      );
                    },
                    child: _buildSettingTile(
                      icon: Icons.feedback_outlined,
                      iconColor: Colors.green,
                      title: 'Submit Feedback',
                      subtitle: 'Rate the app and suggest features',
                      trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16, color: Colors.grey),
                    ),
                  ),
                  const Divider(height: 1),
                  InkWell(
                    onTap: () async {
                      final Uri emailUri = Uri(
                        scheme: 'mailto',
                        path: 'support@currensee.app',
                        query: 'subject=CurrenSee Support Request',
                      );
                      if (await canLaunchUrl(emailUri)) {
                        await launchUrl(emailUri);
                      } else {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Could not open email client')),
                          );
                        }
                      }
                    },
                    child: _buildSettingTile(
                      icon: Icons.mail_outline_rounded,
                      iconColor: Colors.deepOrange,
                      title: 'Contact Us',
                      subtitle: 'Email our support team',
                      trailing: const Icon(Icons.open_in_new_rounded, size: 16, color: Colors.grey),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // About Section
            _buildSectionTitle('About'),
            const SizedBox(height: 8),
            _buildSectionCard(
              isDark: isDark,
              child: Column(
                children: [
                  _buildSettingTile(
                    icon: Icons.info_outline_rounded,
                    iconColor: AppConstants.primaryColor,
                    title: 'App Version',
                    subtitle: '1.0.0',
                  ),
                  const Divider(height: 1),
                  _buildSettingTile(
                    icon: Icons.api_rounded,
                    iconColor: Colors.orange,
                    title: 'Exchange Rate API',
                    subtitle: 'fawazahmed0 Currency API',
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Logout Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _logout,
                icon: const Icon(Icons.logout_rounded),
                label: const Text(
                  'Logout',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppConstants.errorColor,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 52),
                  shape: RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(AppConstants.borderRadius),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: Colors.grey[500],
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildSectionCard({
    required bool isDark,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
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
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.paddingMedium),
        child: child,
      ),
    );
  }

  Widget _buildSettingTile({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    Widget? trailing,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: iconColor, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey[500],
                  ),
                ),
              ],
            ),
          ),
          if (trailing != null) trailing,
        ],
      ),
    );
  }
}
