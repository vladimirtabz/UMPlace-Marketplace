import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../../models/user_model.dart';
import '../../../services/auth_service.dart';
import '../../../theme/app_theme.dart';
import '../../screens/auth_gate.dart';
import '../widgets/settings_widgets.dart';
import 'edit_profile_screen.dart';
import 'help_support_screen.dart';
import 'my_listings_screen.dart';
import 'reviews_screen.dart';
import 'saved_items_screen.dart';
import 'transactions_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _chatAlerts = true;
  bool _orderAlerts = true;

  void _showNotificationsSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Notification Preferences',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      activeThumbColor: AppColors.maroon,
                      title: const Text('Chat Messages'),
                      subtitle: const Text('Alerts when buyers or sellers reply'),
                      value: _chatAlerts,
                      onChanged: (v) {
                        setModalState(() => _chatAlerts = v);
                        setState(() => _chatAlerts = v);
                      },
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      activeThumbColor: AppColors.maroon,
                      title: const Text('Order & Listing Updates'),
                      subtitle: const Text(
                        'Approvals, escrow payments & receipts',
                      ),
                      value: _orderAlerts,
                      onChanged: (v) {
                        setModalState(() => _orderAlerts = v);
                        setState(() => _orderAlerts = v);
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showInfoDialog(String title, String content) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
        content: Text(
          content,
          style: const TextStyle(
            color: AppColors.textSecondary,
            height: 1.5,
            fontSize: 13.5,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmLogout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout?'),
        content: const Text('Are you sure you want to sign out of UMPlace?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.maroon),
            child: const Text('Logout'),
          ),
        ],
      ),
    );

    if (confirm != true) return;
    await AuthService().signOut();
    if (mounted) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const AuthGate()),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final email = user?.email ?? '';
    final uid = user?.uid ?? '';
    String name = 'User';
    String initial = 'U';

    if (email.isNotEmpty) {
      final parts = email.split('@');
      if (parts.isNotEmpty) {
        name = parts[0].replaceAll(RegExp(r'\.[0-9]+$'), '');
        if (name.isNotEmpty) initial = name[0].toUpperCase();
      }
    }

    if (user?.displayName != null && user!.displayName!.isNotEmpty) {
      name = user.displayName!;
      initial = name[0].toUpperCase();
    }

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.maroon,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Colors.white,
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Settings',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
        ),
      ),
      body: StreamBuilder<UserModel?>(
        stream: AuthService().userModelStream,
        builder: (context, userSnapshot) {
          final userData = userSnapshot.data;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // User Summary Card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundColor: AppColors.maroon,
                      backgroundImage: userData?.profileImageUrl != null
                          ? NetworkImage(userData!.profileImageUrl!)
                          : (user?.photoURL != null
                                ? NetworkImage(user!.photoURL!)
                                : null),
                      child:
                          (userData?.profileImageUrl == null &&
                              user?.photoURL == null)
                          ? Text(
                              initial,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            )
                          : null,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            userData?.displayName ?? name,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 17,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            email,
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 12,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              const Icon(
                                Icons.shield_rounded,
                                color: AppColors.warning,
                                size: 14,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${userData?.trustScore ?? 80} Trust Score',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 12,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              // Real Firestore Stats Row
              Row(
                children: [
                  Expanded(
                    child: StreamBuilder<QuerySnapshot>(
                      stream: FirebaseFirestore.instance
                          .collection('transactions')
                          .where('sellerId', isEqualTo: uid)
                          .where('status', isEqualTo: 'released')
                          .snapshots(),
                      builder: (context, snapshot) {
                        final count = snapshot.hasData
                            ? snapshot.data!.docs.length
                            : 0;
                        return SettingsStatBox(
                          value: '$count',
                          label: 'Sold',
                          bgColor: Colors.blue.shade50,
                          textColor: Colors.blue.shade700,
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: StreamBuilder<QuerySnapshot>(
                      stream: FirebaseFirestore.instance
                          .collection('transactions')
                          .where('buyerId', isEqualTo: uid)
                          .where('status', isEqualTo: 'released')
                          .snapshots(),
                      builder: (context, snapshot) {
                        final count = snapshot.hasData
                            ? snapshot.data!.docs.length
                            : 0;
                        return SettingsStatBox(
                          value: '$count',
                          label: 'Bought',
                          bgColor: Colors.green.shade50,
                          textColor: Colors.green.shade700,
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: StreamBuilder<QuerySnapshot>(
                      stream: FirebaseFirestore.instance
                          .collection('reviews')
                          .where('targetUserId', isEqualTo: uid)
                          .snapshots(),
                      builder: (context, snapshot) {
                        final count = snapshot.hasData
                            ? snapshot.data!.docs.length
                            : 0;
                        return SettingsStatBox(
                          value: '$count',
                          label: 'Reviews',
                          bgColor: AppColors.goldSoft,
                          textColor: Colors.orange.shade700,
                        );
                      },
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              SettingsMenuTile(
                icon: Icons.edit_outlined,
                label: 'Edit Profile',
                iconBgColor: AppColors.maroonTint,
                iconColor: AppColors.maroon,
                onTap: () async {
                  final fetchedUser = await AuthService().getUserData();
                  if (fetchedUser != null && context.mounted) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            EditProfileScreen(user: fetchedUser),
                      ),
                    );
                  }
                },
              ),
              const SizedBox(height: 10),
              SettingsMenuTile(
                icon: Icons.inventory_2_outlined,
                label: 'My Listings',
                iconBgColor: Colors.blue.shade50,
                iconColor: Colors.blue.shade700,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const MyListingsScreen(),
                    ),
                  );
                },
              ),
              const SizedBox(height: 10),
              SettingsMenuTile(
                icon: Icons.history_outlined,
                label: 'Transactions',
                iconBgColor: Colors.orange.shade50,
                iconColor: Colors.orange.shade700,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const TransactionsScreen(),
                    ),
                  );
                },
              ),
              const SizedBox(height: 10),
              SettingsMenuTile(
                icon: Icons.bookmark_border_rounded,
                label: 'Saved Items',
                iconBgColor: Colors.green.shade50,
                iconColor: Colors.green.shade700,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const SavedItemsScreen(),
                    ),
                  );
                },
              ),
              const SizedBox(height: 10),
              SettingsMenuTile(
                icon: Icons.star_outline_rounded,
                label: 'Reviews',
                iconBgColor: AppColors.goldSoft,
                iconColor: Colors.orange.shade700,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const ReviewsScreen(),
                    ),
                  );
                },
              ),

              const SizedBox(height: 22),
              const Text(
                'Account & Safety',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15.5),
              ),
              const SizedBox(height: 12),
              SettingsAccountTile(
                icon: Icons.notifications_none_rounded,
                label: 'Notifications',
                onTap: _showNotificationsSheet,
              ),
              const SizedBox(height: 8),
              SettingsAccountTile(
                icon: Icons.lock_outline_rounded,
                label: 'Privacy & Security',
                onTap: () => _showInfoDialog(
                  'Privacy & Security',
                  'Only verified @umindanao.edu.ph accounts can sign in. Your email and Student ID uploads are kept strictly private for campus verification and safety review.',
                ),
              ),
              const SizedBox(height: 8),
              SettingsAccountTile(
                icon: Icons.shield_outlined,
                label: 'Campus Trust & Safety',
                onTap: () => _showInfoDialog(
                  'Campus Trust & Safety',
                  '• Meet in public UM campus spaces during school hours.\n'
                      '• Never send direct payments outside UMPlace Escrow.\n'
                      '• Always inspect the item thoroughly before tapping "Confirm Receipt".\n'
                      '• Report suspicious listings immediately.',
                ),
              ),
              const SizedBox(height: 8),
              SettingsAccountTile(
                icon: Icons.help_outline_rounded,
                label: 'Help & Support',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const HelpSupportScreen(),
                    ),
                  );
                },
              ),

              const SizedBox(height: 22),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _confirmLogout,
                  icon: const Icon(Icons.logout_rounded, color: AppColors.error),
                  label: const Text(
                    'Logout',
                    style: TextStyle(
                      color: AppColors.error,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red.shade50,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 28),
            ],
          );
        },
      ),
    );
  }
}
