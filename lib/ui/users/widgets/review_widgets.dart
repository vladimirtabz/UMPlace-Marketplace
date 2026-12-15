import 'package:flutter/material.dart';
import '../../../models/transaction.dart';
import '../../../models/review.dart';
import '../../../services/auth_service.dart';
import '../../../services/review_service.dart';

class ReviewModal extends StatefulWidget {
  final TransactionModel tx;

  const ReviewModal({super.key, required this.tx});

  @override
  State<ReviewModal> createState() => _ReviewModalState();
}

class _ReviewModalState extends State<ReviewModal> {
  double _selectedRating = 5;
  final TextEditingController _commentController = TextEditingController();
  bool _isSubmitting = false;
  bool _alreadyReviewed = false;
  bool _checkingReview = true;

  @override
  void initState() {
    super.initState();
    _checkIfAlreadyReviewed();
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _checkIfAlreadyReviewed() async {
    final user = await AuthService().getUserData();
    if (user == null) {
      setState(() => _checkingReview = false);
      return;
    }
    final already = await ReviewService.hasReviewed(
      reviewerId: user.uid,
      listingId: widget.tx.listingId,
    );
    if (mounted) setState(() { _alreadyReviewed = already; _checkingReview = false; });
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: _checkingReview
            ? const SizedBox(
                height: 120,
                child: Center(child: CircularProgressIndicator()),
              )
            : _alreadyReviewed
                ? _buildAlreadyReviewedContent()
                : _buildReviewForm(),
      ),
    );
  }

  Widget _buildAlreadyReviewedContent() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.check_circle, color: Colors.green, size: 48),
        const SizedBox(height: 12),
        const Text(
          'Already Reviewed',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        const SizedBox(height: 8),
        Text(
          'You have already submitted a review for this transaction.',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
        ),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFB11A23),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Close'),
          ),
        ),
      ],
    );
  }

  Widget _buildReviewForm() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header
        Row(
          children: [
            const Icon(Icons.star_rounded, color: Colors.amber, size: 28),
            const SizedBox(width: 8),
            const Text('Rate your experience', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            const Spacer(),
            IconButton(
              icon: const Icon(Icons.close, size: 20),
              onPressed: _isSubmitting ? null : () => Navigator.pop(context),
            ),
          ],
        ),
        const Divider(),
        const SizedBox(height: 8),
        Text(
          '"${widget.tx.listingTitle}"',
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 4),
        Text(
          'Sold by: ${widget.tx.sellerId.substring(0, 8)}...',
          style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
        ),
        const SizedBox(height: 16),

        // Star Rating
        const Text('Rating', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(5, (index) {
            return GestureDetector(
              onTap: _isSubmitting ? null : () => setState(() => _selectedRating = index + 1.0),
              child: AnimatedScale(
                scale: index < _selectedRating ? 1.15 : 1.0,
                duration: const Duration(milliseconds: 150),
                child: Icon(
                  index < _selectedRating ? Icons.star_rounded : Icons.star_outline_rounded,
                  color: Colors.amber,
                  size: 40,
                ),
              ),
            );
          }),
        ),
        Center(
          child: Text(
            _ratingLabel(_selectedRating),
            style: TextStyle(
              color: _selectedRating <= 1 ? Colors.red : (_selectedRating <= 3 ? Colors.orange : Colors.green),
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
        ),

        if (_selectedRating == 1) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.red.shade50,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.red.shade200),
            ),
            child: Row(
              children: [
                Icon(Icons.warning_amber_rounded, color: Colors.red.shade700, size: 16),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    '1-star reviews deduct 1 point from the seller\'s Trust Score.',
                    style: TextStyle(color: Colors.red.shade800, fontSize: 11),
                  ),
                ),
              ],
            ),
          ),
        ],

        const SizedBox(height: 16),
        const Text('Comment', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
        const SizedBox(height: 8),
        TextField(
          controller: _commentController,
          enabled: !_isSubmitting,
          decoration: InputDecoration(
            hintText: 'Share your experience with this seller...',
            hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 13),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Color(0xFFB11A23)),
            ),
            contentPadding: const EdgeInsets.all(12),
          ),
          maxLines: 3,
        ),
        const SizedBox(height: 20),

        // Actions
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: _isSubmitting ? null : () => Navigator.pop(context),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: const Text('Skip'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: ElevatedButton(
                onPressed: _isSubmitting ? null : _submitReview,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFB11A23),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: _isSubmitting
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : const Text('Submit Review', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ],
    );
  }

  String _ratingLabel(double rating) {
    if (rating == 1) return 'Poor';
    if (rating == 2) return 'Fair';
    if (rating == 3) return 'Good';
    if (rating == 4) return 'Great';
    return 'Excellent!';
  }

  Future<void> _submitReview() async {
    setState(() => _isSubmitting = true);
    try {
      final user = await AuthService().getUserData();
      if (user == null) return;

      final review = ReviewModel(
        id: '',
        reviewerId: user.uid,
        reviewerName: user.displayName,
        targetUserId: widget.tx.sellerId,
        listingId: widget.tx.listingId,
        listingTitle: widget.tx.listingTitle,
        rating: _selectedRating,
        comment: _commentController.text.trim(),
        createdAt: DateTime.now(),
      );

      await ReviewService.submitReview(review);
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Review submitted! Thank you.'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to submit review: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }
}
