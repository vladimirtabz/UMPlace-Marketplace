import 'package:flutter/material.dart';
import '../../../models/user_model.dart';
import '../../../services/auth_service.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/toast_utils.dart';
import '../screens/product_details_screen.dart';

class ProductCard extends StatelessWidget {
  final String category;
  final String title;
  final String price;
  final bool isNegotiable;
  final String sellerInitials;
  final String sellerName;
  final String rating;
  final String time;
  final Color imageFallbackColor;
  final String? listingId;
  final String? sellerId;
  final String? description;
  final String? condition;
  final List<String> images;

  const ProductCard({
    super.key,
    required this.category,
    required this.title,
    required this.price,
    required this.isNegotiable,
    required this.sellerInitials,
    required this.sellerName,
    required this.rating,
    required this.time,
    required this.imageFallbackColor,
    this.listingId,
    this.sellerId,
    this.description,
    this.condition,
    this.images = const [],
  });

  @override
  Widget build(BuildContext context) {
    final currentUid = AuthService().currentUserId;
    final canSave =
        (listingId != null && listingId!.isNotEmpty) && sellerId != currentUid;

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ProductDetailsScreen(
                title: title,
                price: price,
                category: category,
                description: description ?? 'No description available.',
                condition: condition ?? 'Good',
                sellerId: sellerId ?? '',
                sellerName: sellerName,
                sellerInitials: sellerInitials,
                isNegotiable: isNegotiable,
                images: images,
                listingId: listingId ?? '',
              ),
            ),
          );
        },
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image Area
              Expanded(
                flex: 5,
                child: Container(
                  width: double.infinity,
                  color: AppColors.background,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (images.isNotEmpty)
                        Image.network(
                          images[0],
                          fit: BoxFit.cover,
                          loadingBuilder: (context, child, progress) {
                            if (progress == null) return child;
                            return Container(
                              color: AppColors.background,
                              child: const Center(
                                child: SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                ),
                              ),
                            );
                          },
                          errorBuilder: (context, error, stackTrace) => Center(
                            child: Icon(
                              Icons.broken_image_outlined,
                              size: 36,
                              color: Colors.grey.shade400,
                            ),
                          ),
                        )
                      else
                        Container(
                          color: imageFallbackColor.withValues(alpha: 0.35),
                          child: Center(
                            child: Icon(
                              ListingCategories.iconFor(category),
                              size: 38,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      Positioned(
                        top: 8,
                        left: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.maroon.withValues(alpha: 0.92),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            ListingCategories.normalize(category),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      if (canSave)
                        Positioned(
                          top: 8,
                          right: 8,
                          child: StreamBuilder<UserModel?>(
                            stream: AuthService().userModelStream,
                            builder: (context, snapshot) {
                              final isSaved =
                                  snapshot.data?.savedItems.contains(
                                        listingId,
                                      ) ??
                                  false;
                              return GestureDetector(
                                onTap: () {
                                  AuthService().toggleSavedItem(listingId!);
                                  ToastUtils.showTopRightToast(
                                    context,
                                    isSaved
                                        ? 'Removed from saved items'
                                        : 'Saved to your bookmarks',
                                  );
                                },
                                child: Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.92),
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withValues(
                                          alpha: 0.1,
                                        ),
                                        blurRadius: 4,
                                      ),
                                    ],
                                  ),
                                  child: Icon(
                                    isSaved
                                        ? Icons.bookmark_rounded
                                        : Icons.bookmark_border_rounded,
                                    size: 16,
                                    color: isSaved
                                        ? AppColors.maroon
                                        : AppColors.textPrimary,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                    ],
                  ),
                ),
              ),

              // Content Area
              Expanded(
                flex: 5,
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                          color: AppColors.textPrimary,
                          height: 1.25,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Text(
                            price,
                            style: const TextStyle(
                              color: AppColors.maroon,
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                            ),
                          ),
                          const Spacer(),
                          if (condition != null && condition!.isNotEmpty)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.background,
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(color: AppColors.border),
                              ),
                              child: Text(
                                condition!,
                                style: const TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const Spacer(),
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 10,
                            backgroundColor: AppColors.maroonTint,
                            child: Text(
                              sellerInitials,
                              style: const TextStyle(
                                color: AppColors.maroon,
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              sellerName,
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.textSecondary,
                                fontWeight: FontWeight.w500,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Text(
                            time,
                            style: const TextStyle(
                              fontSize: 10,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
