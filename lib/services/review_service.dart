import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/review.dart';

class ReviewService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Submits a review, updates seller average rating, and deducts trust score for 1-star reviews.
  static Future<void> submitReview(ReviewModel review) async {
    // 1. Save the review document
    await _firestore.collection('reviews').add(review.toMap());

    // 2. Update seller's average rating AND trust score in a single transaction
    final targetUserRef = _firestore.collection('users').doc(review.targetUserId);

    await _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(targetUserRef);
      if (!snapshot.exists) return;

      final data = snapshot.data() as Map<String, dynamic>;
      final double currentRating = (data['averageRating'] ?? 5.0).toDouble();
      final int totalReviews = data['totalReviews'] ?? 0;
      final int currentTrustScore = (data['trustScore'] ?? 80);

      // Recalculate average rating
      final double newRating =
          ((currentRating * totalReviews) + review.rating) / (totalReviews + 1);

      // Deduct 0.25 trust score for every 1-star review
      final int newTrustScore = review.rating == 1.0
          ? (currentTrustScore - 1).clamp(0, 100)
          : currentTrustScore;

      transaction.update(targetUserRef, {
        'averageRating': newRating,
        'totalReviews': totalReviews + 1,
        'trustScore': newTrustScore,
      });
    });
  }

  /// Returns stream of reviews where this user is the TARGET (reviews about this seller).
  static Stream<List<ReviewModel>> getUserReviews(String userId) {
    return _firestore
        .collection('reviews')
        .where('targetUserId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => ReviewModel.fromFirestore(doc)).toList()
              ..sort((a, b) => b.createdAt.compareTo(a.createdAt)));
  }

  /// Returns stream of reviews written BY this user (as reviewer).
  static Stream<List<ReviewModel>> getReviewsWrittenBy(String userId) {
    return _firestore
        .collection('reviews')
        .where('reviewerId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => ReviewModel.fromFirestore(doc)).toList()
              ..sort((a, b) => b.createdAt.compareTo(a.createdAt)));
  }

  /// Checks if a user has already reviewed a specific transaction/listing.
  static Future<bool> hasReviewed(
      {required String reviewerId, required String listingId}) async {
    final snapshot = await _firestore
        .collection('reviews')
        .where('reviewerId', isEqualTo: reviewerId)
        .where('listingId', isEqualTo: listingId)
        .limit(1)
        .get();
    return snapshot.docs.isNotEmpty;
  }
}
