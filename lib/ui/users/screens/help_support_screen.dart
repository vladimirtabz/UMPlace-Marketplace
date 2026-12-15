import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/toast_utils.dart';
import '../widgets/umplace_app_bar.dart';

class HelpSupportScreen extends StatefulWidget {
  const HelpSupportScreen({super.key});

  @override
  State<HelpSupportScreen> createState() => _HelpSupportScreenState();
}

class _HelpSupportScreenState extends State<HelpSupportScreen> {
  String _selectedTopic = 'All';

  static const List<String> _topics = ['All', 'Escrow', 'Trust Score', 'Safety'];

  static const List<_FaqData> _faqs = [
    _FaqData(
      topic: 'Escrow',
      question: 'How does Escrow payment work?',
      answer:
          'When you buy an item through PayMongo (GCash or Maya), UMPlace holds your payment safely in escrow. After you meet the seller on campus and confirm you received the item in good condition, funds are released to the seller minus the 5% platform fee.',
    ),
    _FaqData(
      topic: 'Trust Score',
      question: 'What is the Trust Score system?',
      answer:
          'Every student starts with a Trust Score of 80. Verifying your Student ID adds +20 points. Scores of 90+ allow up to 3 active listings, 80–89 allow 2 listings, 60–79 allow 1 listing, and accounts below 60 are temporarily restricted from posting.',
    ),
    _FaqData(
      topic: 'Trust Score',
      question: 'How do I verify my UM Student ID?',
      answer:
          'Open Profile and tap "Upload Student ID". Submit a clear photo of your current UM Student ID. Once an admin approves it, you receive a Verified Student badge and a +20 Trust Score boost.',
    ),
    _FaqData(
      topic: 'Safety',
      question: 'Where should I meet buyers or sellers?',
      answer:
          'Always arrange meetups during daytime campus hours in busy public campus zones such as the main library lobby, canteen, or student center, and inspect the item before confirming receipt.',
    ),
    _FaqData(
      topic: 'Safety',
      question: 'What happens when I report a listing?',
      answer:
          'Tap the flag icon on any listing to submit a report. Our campus admin team reviews every report and can remove prohibited listings or escalate serious cases.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final visibleFaqs = _selectedTopic == 'All'
        ? _faqs
        : _faqs.where((f) => f.topic == _selectedTopic).toList();

    return Scaffold(
      appBar: const UMPlaceAppBar(
        title: 'Help & Support',
        showBackButton: true,
        showNotifications: false,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          const Text(
            'UMPlace Support Center',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Quick answers to common campus marketplace questions.',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
          ),
          const SizedBox(height: 16),

          // Topic Filter Chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _topics.map((topic) {
                final selected = _selectedTopic == topic;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(topic),
                    selected: selected,
                    onSelected: (_) => setState(() => _selectedTopic = topic),
                    selectedColor: AppColors.maroonTint,
                    checkmarkColor: AppColors.maroon,
                    labelStyle: TextStyle(
                      color: selected ? AppColors.maroon : AppColors.textPrimary,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    ),
                    side: BorderSide(
                      color: selected ? AppColors.maroon : AppColors.border,
                    ),
                    backgroundColor: Colors.white,
                  ),
                );
              }).toList(),
            ),
          ),

          const SizedBox(height: 16),

          ...visibleFaqs.map((faq) {
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              child: Theme(
                data: Theme.of(
                  context,
                ).copyWith(dividerColor: Colors.transparent),
                child: ExpansionTile(
                  iconColor: AppColors.maroon,
                  collapsedIconColor: AppColors.textSecondary,
                  title: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        faq.topic.toUpperCase(),
                        style: const TextStyle(
                          color: AppColors.maroon,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        faq.question,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14.5,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      child: Text(
                        faq.answer,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13.5,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),

          const SizedBox(height: 16),

          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: const BoxDecoration(
                    color: AppColors.maroonTint,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.mail_outline_rounded,
                    size: 28,
                    color: AppColors.maroon,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Still need help?',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Reach our campus support desk at support@umplace.edu.ph or visit the CCE 106 Laboratory.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Clipboard.setData(
                        const ClipboardData(text: 'support@umplace.edu.ph'),
                      );
                      ToastUtils.showTopRightToast(
                        context,
                        'Support email copied: support@umplace.edu.ph',
                      );
                    },
                    icon: const Icon(Icons.copy_rounded, size: 18),
                    label: const Text('Copy Support Email'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _FaqData {
  final String topic;
  final String question;
  final String answer;

  const _FaqData({
    required this.topic,
    required this.question,
    required this.answer,
  });
}
