import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../../../models/listing.dart';
import '../../../models/user_model.dart';
import '../../../services/auth_service.dart';
import '../widgets/empty_state_widget.dart';
import '../widgets/product_card.dart';
import '../widgets/umplace_app_bar.dart';

class SavedItemsScreen extends StatelessWidget {
  const SavedItemsScreen({super.key});

  String _timeAgo(DateTime date) {
    final diff = DateTime.now().difference(date);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return '${(diff.inDays / 7).floor()}w ago';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const UMPlaceAppBar(
        title: 'Saved Items',
        showBackButton: true,
        showNotifications: false,
      ),
      body: StreamBuilder<UserModel?>(
        stream: AuthService().userModelStream,
        builder: (context, userSnapshot) {
          if (userSnapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final user = userSnapshot.data;
          if (user == null || user.savedItems.isEmpty) {
            return const EmptyStateWidget(
              icon: Icons.bookmark_border_rounded,
              title: 'No saved items yet',
              subtitle:
                  'Tap the bookmark icon on any listing to save it here for later.',
            );
          }

          return StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('listings')
                .where(
                  FieldPath.documentId,
                  whereIn: user.savedItems.take(10).toList(),
                )
                .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              final docs = snapshot.hasData ? snapshot.data!.docs : [];
              if (snapshot.hasError) {
                return const EmptyStateWidget(
                  icon: Icons.cloud_off_rounded,
                  title: 'Could not load saved items',
                  subtitle: 'Please try again in a moment.',
                );
              }
              if (docs.isEmpty) {
                return const EmptyStateWidget(
                  icon: Icons.bookmark_remove_outlined,
                  title: 'Saved items unavailable',
                  subtitle:
                      'Items you bookmarked may have been sold or removed.',
                );
              }

              return GridView.builder(
                padding: const EdgeInsets.all(16),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 0.67,
                ),
                itemCount: docs.length,
                itemBuilder: (context, index) {
                  final listing = Listing.fromFirestore(docs[index]);
                  final sellerDisplay = listing.sellerName.isNotEmpty
                      ? listing.sellerName
                      : 'UM Student';
                  final sellerInitial = sellerDisplay.isNotEmpty
                      ? sellerDisplay[0].toUpperCase()
                      : '?';

                  return ProductCard(
                    category: listing.category,
                    title: listing.title,
                    price: '₱${listing.price.toStringAsFixed(0)}',
                    isNegotiable: false,
                    sellerInitials: sellerInitial,
                    sellerName: sellerDisplay,
                    rating: '5.0',
                    time: _timeAgo(listing.createdAt),
                    imageFallbackColor: Colors.grey.shade200,
                    images: listing.images,
                    listingId: listing.id,
                    sellerId: listing.sellerId,
                    description: listing.description,
                    condition: listing.condition,
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
