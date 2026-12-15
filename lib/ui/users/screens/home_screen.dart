import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../../models/listing.dart';
import '../../../theme/app_theme.dart';
import '../widgets/category_chip.dart';
import '../widgets/empty_state_widget.dart';
import '../widgets/product_card.dart';
import '../widgets/umplace_app_bar.dart';
import 'create_listing_screen.dart';

class HomeScreen extends StatefulWidget {
  final VoidCallback? onExploreTap;

  const HomeScreen({super.key, this.onExploreTap});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedCategory = 'All';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _timeAgo(DateTime date) {
    final diff = DateTime.now().difference(date);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return '${(diff.inDays / 7).floor()}w ago';
  }

  String _firstNameGreeting() {
    final user = FirebaseAuth.instance.currentUser;
    final display = user?.displayName?.trim() ?? '';
    if (display.isNotEmpty) {
      return display.split(' ').first;
    }
    final email = user?.email ?? '';
    if (email.isNotEmpty) {
      return email.split('@').first;
    }
    return 'Ga';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const UMPlaceAppBar(title: 'UMPlace'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 92),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Friendly Campus Welcome Banner
            Container(
              margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.maroon, AppColors.maroonDark],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Hi, ${_firstNameGreeting()}! 👋',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Find textbooks, tech & campus essentials from fellow UM students.',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.88),
                            fontSize: 12.5,
                            height: 1.35,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.gold.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: AppColors.gold.withValues(alpha: 0.45),
                            ),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.shield_outlined,
                                color: AppColors.gold,
                                size: 13,
                              ),
                              SizedBox(width: 5),
                              Text(
                                'Escrow Protected Trades',
                                style: TextStyle(
                                  color: AppColors.gold,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Search Bar
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
              child: TextField(
                controller: _searchController,
                onChanged: (value) => setState(() => _searchQuery = value),
                decoration: InputDecoration(
                  hintText: 'Search books, gadgets, uniforms...',
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    color: AppColors.textSecondary,
                  ),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(
                            Icons.close_rounded,
                            size: 18,
                            color: AppColors.textSecondary,
                          ),
                          tooltip: 'Clear search',
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _searchQuery = '');
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(26),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(26),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(26),
                    borderSide: const BorderSide(
                      color: AppColors.maroon,
                      width: 1.5,
                    ),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                ),
              ),
            ),

            // Categories
            SizedBox(
              height: 42,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: ListingCategories.filterOptions.length,
                itemBuilder: (context, index) {
                  final cat = ListingCategories.filterOptions[index];
                  return GestureDetector(
                    onTap: () => setState(() => _selectedCategory = cat),
                    child: CategoryChip(
                      label: cat,
                      icon: cat == 'All'
                          ? Icons.apps_rounded
                          : ListingCategories.iconFor(cat),
                      isSelected: _selectedCategory == cat,
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 20),

            // New Listings Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Fresh on Campus',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  if (widget.onExploreTap != null)
                    InkWell(
                      onTap: widget.onExploreTap,
                      borderRadius: BorderRadius.circular(8),
                      child: const Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 4,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'See all',
                              style: TextStyle(
                                color: AppColors.maroon,
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            SizedBox(width: 2),
                            Icon(
                              Icons.arrow_forward_ios_rounded,
                              size: 12,
                              color: AppColors.maroon,
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // New Listings Grid
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('listings')
                    .orderBy('createdAt', descending: true)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(40.0),
                        child: CircularProgressIndicator(),
                      ),
                    );
                  }

                  if (snapshot.hasError) {
                    return const EmptyStateWidget(
                      icon: Icons.cloud_off_rounded,
                      title: 'Unable to load listings',
                      subtitle:
                          'Please check your internet connection and try again.',
                    );
                  }

                  final allDocs = snapshot.hasData ? snapshot.data!.docs : [];
                  final query = _searchQuery.trim().toLowerCase();
                  final docs = allDocs.where((doc) {
                    final data = doc.data() as Map<String, dynamic>;
                    if (data['status'] != 'active') return false;

                    final category = (data['category'] as String?) ?? '';
                    if (!ListingCategories.matches(
                      category,
                      _selectedCategory,
                    )) {
                      return false;
                    }

                    if (query.isNotEmpty) {
                      final title =
                          (data['title'] as String?)?.toLowerCase() ?? '';
                      final desc =
                          (data['description'] as String?)?.toLowerCase() ?? '';
                      final seller =
                          (data['sellerName'] as String?)?.toLowerCase() ?? '';

                      if (!title.contains(query) &&
                          !category.toLowerCase().contains(query) &&
                          !desc.contains(query) &&
                          !seller.contains(query)) {
                        return false;
                      }
                    }
                    return true;
                  }).toList();

                  if (docs.isEmpty) {
                    final isFiltered =
                        _searchQuery.isNotEmpty || _selectedCategory != 'All';
                    return EmptyStateWidget(
                      icon: isFiltered
                          ? Icons.search_off_rounded
                          : Icons.inventory_2_outlined,
                      title: isFiltered
                          ? 'No matching listings'
                          : 'No active listings yet',
                      subtitle: isFiltered
                          ? 'Try a different keyword or switch back to All categories.'
                          : 'Be the first UM student to post an item for sale!',
                      actionLabel: isFiltered ? 'Clear Filters' : 'Sell an Item',
                      onAction: () {
                        if (isFiltered) {
                          _searchController.clear();
                          setState(() {
                            _searchQuery = '';
                            _selectedCategory = 'All';
                          });
                        } else {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const CreateListingScreen(),
                            ),
                          );
                        }
                      },
                    );
                  }

                  return GridView.builder(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 0.67,
                        ),
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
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
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const CreateListingScreen(),
            ),
          );
        },
        backgroundColor: AppColors.gold,
        foregroundColor: AppColors.textPrimary,
        elevation: 3,
        icon: const Icon(Icons.add_rounded),
        label: const Text(
          'Sell Item',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}
