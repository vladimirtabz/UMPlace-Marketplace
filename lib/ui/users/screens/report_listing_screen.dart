import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/toast_utils.dart';
import '../widgets/report_listing_widgets.dart';

class ReportListingScreen extends StatefulWidget {
  final String listingId;
  final String title;
  final String sellerName;
  final String price;
  final String? imageUrl;

  const ReportListingScreen({
    super.key,
    required this.listingId,
    required this.title,
    required this.sellerName,
    required this.price,
    this.imageUrl,
  });

  @override
  State<ReportListingScreen> createState() => _ReportListingScreenState();
}

class _ReportListingScreenState extends State<ReportListingScreen> {
  String? _selectedReason;
  final TextEditingController _descriptionController = TextEditingController();
  bool _isSubmitting = false;

  final List<Map<String, dynamic>> _reasons = [
    {
      'icon': Icons.search,
      'title': 'Selling Lost & Found Items',
      'color': Colors.grey.shade700,
    },
    {
      'icon': Icons.local_police_outlined,
      'title': 'Suspected Stolen Item',
      'color': Colors.red,
    },
    {
      'icon': Icons.warning_amber_rounded,
      'title': 'Fraudulent Listing',
      'color': Colors.amber.shade700,
    },
    {
      'icon': Icons.block,
      'title': 'Inappropriate Content',
      'color': Colors.red.shade700,
    },
    {
      'icon': Icons.content_copy_outlined,
      'title': 'Spam or Duplicate',
      'color': Colors.blue.shade600,
    },
  ];

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  String _determineSeverity(String reason) {
    if (reason == 'Suspected Stolen Item' ||
        reason == 'Inappropriate Content') {
      return 'CRITICAL';
    }
    if (reason == 'Fraudulent Listing') {
      return 'HIGH';
    }
    if (reason == 'Selling Lost & Found Items') {
      return 'MEDIUM';
    }
    return 'LOW';
  }

  Future<void> _submitReport() async {
    if (_selectedReason == null) return;

    setState(() => _isSubmitting = true);

    try {
      final user = FirebaseAuth.instance.currentUser;
      final reporterId = user?.uid ?? 'anonymous';
      String reporterName = 'Anonymous';
      if (user != null) {
        if (user.displayName != null && user.displayName!.isNotEmpty) {
          reporterName = user.displayName!;
        } else if (user.email != null) {
          reporterName = user.email!.split('@')[0];
        }
      }

      final reportData = {
        'listingId': widget.listingId,
        'title': widget.title,
        'sellerName': widget.sellerName,
        'reporterId': reporterId,
        'reporterName': reporterName,
        'category': _selectedReason,
        'description': _descriptionController.text.trim().isNotEmpty
            ? _descriptionController.text.trim()
            : 'Reported for: $_selectedReason',
        'status': 'pending',
        'severity': _determineSeverity(_selectedReason!),
        'createdAt': FieldValue.serverTimestamp(),
      };

      await FirebaseFirestore.instance.collection('reports').add(reportData);

      if (mounted) {
        ToastUtils.showTopRightToast(
          context,
          'Report submitted. Thank you for keeping UMPlace safe!',
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ToastUtils.showTopRightToast(
          context,
          'Failed to submit report: $e',
          isError: true,
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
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
          'Report Listing',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.red.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.red.shade100),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.warning_amber_rounded,
                  color: Colors.red.shade700,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: RichText(
                    text: TextSpan(
                      style: TextStyle(
                        color: Colors.red.shade900,
                        fontSize: 12.5,
                        height: 1.4,
                      ),
                      children: const [
                        TextSpan(
                          text: 'Important: ',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        TextSpan(
                          text:
                              'Only report genuine concerns. False reports may result in account restrictions.',
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // Listing Preview
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: widget.imageUrl != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.network(
                            widget.imageUrl!,
                            fit: BoxFit.cover,
                            errorBuilder: (c, e, s) =>
                                const Icon(Icons.broken_image, color: Colors.grey),
                          ),
                        )
                      : const Icon(Icons.inventory_2_outlined, color: Colors.grey),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.title,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'Seller: ${widget.sellerName}',
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        widget.price,
                        style: const TextStyle(
                          color: AppColors.maroon,
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),
          const Text(
            'Why are you reporting this listing?',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15.5),
          ),
          const SizedBox(height: 12),

          ..._reasons.map((reason) {
            return ReasonOption(
              reason: reason,
              isSelected: _selectedReason == reason['title'],
              onTap: () => setState(() => _selectedReason = reason['title']),
            );
          }),

          const SizedBox(height: 14),
          const Text(
            'Additional Details (Optional)',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _descriptionController,
            maxLines: 4,
            decoration: const InputDecoration(
              hintText:
                  'Share any helpful details so our admin team can review quickly...',
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _selectedReason != null && !_isSubmitting
                      ? _submitReport
                      : null,
                  child: _isSubmitting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Text('Submit Report'),
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Your identity will be kept confidential',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 11.5),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
