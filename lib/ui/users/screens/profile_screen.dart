import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../../models/user_model.dart';
import '../../../services/auth_service.dart';
import '../../../services/cloudinary_service.dart';
import '../../../services/paymongo_service.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/toast_utils.dart';
import '../../screens/auth_gate.dart';
import '../widgets/profile_widgets.dart';
import '../widgets/umplace_app_bar.dart';
import 'edit_profile_screen.dart';
import 'my_listings_screen.dart';
import 'reviews_screen.dart';
import 'saved_items_screen.dart';
import 'settings_screen.dart';
import 'transactions_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _isUploading = false;

  Future<void> _handleIdVerification() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    if (image == null) return;

    setState(() => _isUploading = true);
    try {
      final String imageUrl = await CloudinaryService.uploadImage(image);
      await AuthService().verifyId(imageUrl);
      if (mounted) {
        ToastUtils.showTopRightToast(
          context,
          'Student ID submitted for review!',
        );
      }
    } catch (e) {
      if (mounted) {
        ToastUtils.showTopRightToast(
          context,
          'Verification failed: $e',
          isError: true,
        );
      }
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }

  void _openPayoutSheet(UserModel userData) {
    final gcashController = TextEditingController(
      text: userData.paymentMethods?['gcash'] ?? '',
    );
    final mayaController = TextEditingController(
      text: userData.paymentMethods?['maya'] ?? '',
    );
    bool isSaving = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                14,
                20,
                MediaQuery.of(context).viewInsets.bottom + 24,
              ),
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
                    'Escrow Payout Methods',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Enter where you want to receive earnings after buyers confirm receipt.',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: gcashController,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'GCash Mobile Number',
                      hintText: '0917 000 0000',
                      prefixIcon: Icon(Icons.phone_android),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: mayaController,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'Maya Mobile Number',
                      hintText: '0918 000 0000',
                      prefixIcon: Icon(Icons.account_balance_wallet_outlined),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      onPressed: isSaving
                          ? null
                          : () async {
                              await PaymongoService.generateTestPaymentMethods(
                                userData.uid,
                              );
                              if (sheetContext.mounted) {
                                Navigator.pop(sheetContext);
                              }
                              if (mounted) {
                                ToastUtils.showTopRightToast(
                                  this.context,
                                  'Demo payout accounts added',
                                );
                              }
                            },
                      icon: const Icon(Icons.auto_awesome, size: 16),
                      label: const Text('Use Demo Numbers'),
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: isSaving
                          ? null
                          : () async {
                              if (gcashController.text.trim().isEmpty &&
                                  mayaController.text.trim().isEmpty) {
                                ToastUtils.showTopRightToast(
                                  context,
                                  'Enter at least one payout number',
                                  isError: true,
                                );
                                return;
                              }
                              setModalState(() => isSaving = true);
                              try {
                                await AuthService().updatePaymentMethods(
                                  gcash: gcashController.text,
                                  maya: mayaController.text,
                                );
                                if (sheetContext.mounted) {
                                  Navigator.pop(sheetContext);
                                }
                                if (mounted) {
                                  ToastUtils.showTopRightToast(
                                    this.context,
                                    'Payout methods updated',
                                  );
                                }
                              } catch (e) {
                                setModalState(() => isSaving = false);
                                if (mounted) {
                                  ToastUtils.showTopRightToast(
                                    this.context,
                                    'Error: $e',
                                    isError: true,
                                  );
                                }
                              }
                            },
                      child: isSaving
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text('Save Payout Details'),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _confirmLogout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Log out?'),
        content: const Text('Are you sure you want to sign out of UMPlace?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.maroon),
            child: const Text('Log out'),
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
    return StreamBuilder<UserModel?>(
      stream: AuthService().userModelStream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final userData = snapshot.data;
        if (userData == null) {
          return const Scaffold(body: Center(child: Text('User not found')));
        }

        final initial = userData.displayName.isNotEmpty
            ? userData.displayName[0].toUpperCase()
            : 'U';

        return Scaffold(
          appBar: const UMPlaceAppBar(title: 'Profile'),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Profile Header Card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    children: [
                      Stack(
                        alignment: Alignment.bottomRight,
                        children: [
                          CircleAvatar(
                            radius: 42,
                            backgroundColor: AppColors.maroon,
                            backgroundImage: userData.profileImageUrl != null
                                ? NetworkImage(userData.profileImageUrl!)
                                : null,
                            child: userData.profileImageUrl == null
                                ? Text(
                                    initial,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 30,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  )
                                : null,
                          ),
                          GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      EditProfileScreen(user: userData),
                                ),
                              );
                            },
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: AppColors.gold,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white,
                                  width: 2,
                                ),
                              ),
                              child: const Icon(
                                Icons.edit_rounded,
                                size: 14,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Text(
                        userData.displayName,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 3),
                      Text(
                        userData.email,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        alignment: WrapAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.gold,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.shield_rounded,
                                  size: 15,
                                  color: AppColors.textPrimary,
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  'Trust Score: ${userData.trustScore}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 12.5,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (userData.isVerified)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.success,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.verified_rounded,
                                    size: 15,
                                    color: Colors.white,
                                  ),
                                  SizedBox(width: 4),
                                  Text(
                                    'Verified Student',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      const Divider(height: 1),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          ProfileStatColumn(
                            value: userData.listingLimit.toString(),
                            label: 'Listing Limit',
                          ),
                          ProfileStatColumn(
                            value: '${userData.trustScore}/100',
                            label: 'Trust Score',
                          ),
                          ProfileStatColumn(
                            value: userData.isVerified ? 'Verified' : 'Basic',
                            label: 'ID Status',
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      TrustProgress(
                        label: 'Account Standing',
                        percentage: '${userData.trustScore}%',
                        value: (userData.trustScore / 100).clamp(0.0, 1.0),
                      ),
                    ],
                  ),
                ),

                // Student ID Verification Banner
                if (userData.verificationStatus == 'none' ||
                    userData.verificationStatus == 'rejected') ...[
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: userData.verificationStatus == 'rejected'
                          ? Colors.red.shade50
                          : Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: userData.verificationStatus == 'rejected'
                            ? Colors.red.shade200
                            : Colors.blue.shade200,
                      ),
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Icon(
                              userData.verificationStatus == 'rejected'
                                  ? Icons.error_outline
                                  : Icons.badge_outlined,
                              color: userData.verificationStatus == 'rejected'
                                  ? AppColors.error
                                  : Colors.blue.shade700,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                userData.verificationStatus == 'rejected'
                                    ? 'Your previous Student ID was rejected. Please upload a clear photo of your latest UM ID.'
                                    : 'Verify your UM Student ID to get a Verified badge and +20 Trust Score!',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13,
                                  color:
                                      userData.verificationStatus == 'rejected'
                                      ? Colors.red.shade900
                                      : Colors.blue.shade900,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: _isUploading
                                ? null
                                : _handleIdVerification,
                            icon: _isUploading
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Icon(Icons.upload_file_rounded),
                            label: Text(
                              _isUploading
                                  ? 'Uploading ID...'
                                  : 'Upload Student ID',
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor:
                                  userData.verificationStatus == 'rejected'
                                  ? AppColors.error
                                  : Colors.blue.shade700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                if (userData.verificationStatus == 'pending') ...[
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.goldSoft,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: Colors.amber.withValues(alpha: 0.4),
                      ),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.hourglass_top_rounded, color: AppColors.warning),
                        SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Student ID verification is pending admin review.',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: 16),

                // Quick Grid Menu
                GridView.count(
                  crossAxisCount: 3,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 1.15,
                  children: [
                    ProfileMenuCard(
                      icon: Icons.edit_outlined,
                      label: 'Edit Profile',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                EditProfileScreen(user: userData),
                          ),
                        );
                      },
                    ),
                    ProfileMenuCard(
                      icon: Icons.inventory_2_outlined,
                      label: 'My Listings',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const MyListingsScreen(),
                          ),
                        );
                      },
                    ),
                    ProfileMenuCard(
                      icon: Icons.receipt_long_outlined,
                      label: 'Transactions',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const TransactionsScreen(),
                          ),
                        );
                      },
                    ),
                    ProfileMenuCard(
                      icon: Icons.bookmark_border_rounded,
                      label: 'Saved Items',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const SavedItemsScreen(),
                          ),
                        );
                      },
                    ),
                    ProfileMenuCard(
                      icon: Icons.star_outline_rounded,
                      label: 'Reviews',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const ReviewsScreen(),
                          ),
                        );
                      },
                    ),
                    ProfileMenuCard(
                      icon: Icons.settings_outlined,
                      label: 'Settings',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const SettingsScreen(),
                          ),
                        );
                      },
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // Payout Methods Section
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.account_balance_wallet_outlined,
                            size: 20,
                            color: AppColors.maroon,
                          ),
                          const SizedBox(width: 8),
                          const Expanded(
                            child: Text(
                              'Escrow Payout Methods',
                              style: TextStyle(
                                fontSize: 15.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: () => _openPayoutSheet(userData),
                            child: Text(
                              (userData.paymentMethods == null ||
                                      userData.paymentMethods!.isEmpty)
                                  ? 'Set Up'
                                  : 'Edit',
                              style: const TextStyle(
                                color: AppColors.maroon,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const Text(
                        'Where your earnings are sent when buyers confirm receipt',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 14),
                      if (userData.paymentMethods == null ||
                          userData.paymentMethods!.isEmpty)
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: () => _openPayoutSheet(userData),
                            icon: const Icon(Icons.add_rounded, size: 18),
                            label: const Text('Link GCash or Maya Account'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.maroon,
                              side: const BorderSide(color: AppColors.maroon),
                            ),
                          ),
                        )
                      else ...[
                        if (userData.paymentMethods!['gcash'] != null)
                          _buildPaymentMethodItem(
                            'GCash',
                            userData.paymentMethods!['gcash']!,
                            Colors.blue.shade600,
                          ),
                        if (userData.paymentMethods!['gcash'] != null &&
                            userData.paymentMethods!['maya'] != null)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 10.0),
                            child: Divider(height: 1),
                          ),
                        if (userData.paymentMethods!['maya'] != null)
                          _buildPaymentMethodItem(
                            'Maya',
                            userData.paymentMethods!['maya']!,
                            Colors.green.shade600,
                          ),
                      ],
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Trust Score Tier Info
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Trust Score Tiers',
                        style: TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _buildGuideline('Starting Score', '80 points'),
                      _buildGuideline('Student ID Verified', '+20 points'),
                      _buildGuideline('Score 90+', 'Up to 3 active listings'),
                      _buildGuideline('Score 80–89', 'Up to 2 active listings'),
                      _buildGuideline('Score 60–79', '1 active listing'),
                      _buildGuideline('Below 60', 'Posting restricted'),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Logout
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _confirmLogout,
                    icon: const Icon(Icons.logout_rounded, size: 18),
                    label: const Text('Log out'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.error,
                      backgroundColor: Colors.red.shade50,
                      side: BorderSide(color: Colors.red.shade100),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildPaymentMethodItem(String label, String value, Color color) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(Icons.phone_android, color: color, size: 20),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
            ),
            Text(
              value,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
              ),
            ),
          ],
        ),
        const Spacer(),
        const Icon(Icons.check_circle, color: AppColors.success, size: 18),
      ],
    );
  }

  Widget _buildGuideline(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 13,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
