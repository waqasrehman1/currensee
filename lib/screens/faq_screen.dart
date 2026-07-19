import 'package:flutter/material.dart';
import '../utils/constants.dart';

class FAQScreen extends StatelessWidget {
  const FAQScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final List<Map<String, String>> faqs = [
      {
        'question': 'How do I change the default currency?',
        'answer': 'Go to the Settings tab, under "Currency Preferences", select "Default Currency" and choose your preferred currency from the dropdown menu.',
      },
      {
        'question': 'How does offline mode work?',
        'answer': 'CurrenSee automatically caches the latest exchange rates when you are online. If you lose internet connection, the app will use the cached rates to perform conversions.',
      },
      {
        'question': 'How can I set a rate alert?',
        'answer': 'Navigate to the Alerts tab and tap the floating "+" button. Select your currency pair, set the target rate, and choose whether you want to be notified when the rate goes above or below your target.',
      },
      {
        'question': 'Are the exchange rates real-time?',
        'answer': 'We use the Frankfurter API which provides near real-time exchange rates updated regularly throughout the day based on European Central Bank data.',
      },
      {
        'question': 'Why am I not receiving notifications?',
        'answer': 'Please ensure you have granted CurrenSee permission to send notifications in your device settings. Also, note that background checks run every 15 minutes, so there might be a slight delay.',
      },
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Help & FAQ'),
        backgroundColor: AppConstants.primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(AppConstants.paddingMedium),
        itemCount: faqs.length,
        itemBuilder: (context, index) {
          final faq = faqs[index];
          return Card(
            elevation: 2,
            margin: const EdgeInsets.only(bottom: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppConstants.borderRadius),
            ),
            color: isDark ? const Color(0xff1E1E1E) : Colors.white,
            child: ExpansionTile(
              title: Text(
                faq['question']!,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                ),
              ),
              childrenPadding: const EdgeInsets.only(
                left: 16,
                right: 16,
                bottom: 16,
              ),
              iconColor: AppConstants.primaryColor,
              collapsedIconColor: Colors.grey,
              children: [
                Text(
                  faq['answer']!,
                  style: TextStyle(
                    color: isDark ? Colors.white70 : Colors.black87,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
