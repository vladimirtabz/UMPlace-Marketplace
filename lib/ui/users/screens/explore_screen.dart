import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../../../models/listing.dart';
import '../../../theme/app_theme.dart';
import '../widgets/category_chip.dart';
import '../widgets/empty_state_widget.dart';
import '../widgets/product_card.dart';
import '../widgets/umplace_app_bar.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedCategory = 'All';
  String _selectedCondition = 'All';
  String _sortBy = 'newest'; // newest, price_low, price_high

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool get _hasActiveFilters =>
      _selectedCondition != 'All' || _sortBy != 'newest';

  String _timeAgo(DateTime date) {
    final diff = DateTime.now().difference(date);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return '${(diff.inDays / 7).floor()}w ago';
  }

  void _openFilterSheet() {
    String tempCondition = _selectedCondition;
    String tempSort = _sortBy;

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
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Filter & Sort',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            setModalState(() {
                              tempCondition = 'All';
                              tempSort = 'newest';
                            });
                          },
                          child: const Text('Reset'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Sort by',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _buildChoiceChip(
                          label: 'Newest First',
                          selected: tempSort == 'newest',
                          onTap: () => setModalState(() => tempSort = 'newest'),
                        ),
                        _buildChoiceChip(
                          label: 'Price: Low to High',
                          selected: tempSort == 'price_low',
                          onTap: () =>
                              setModalState(() => tempSort = 'price_low'),
                        ),
                        _buildChoiceChip(
                          label: 'Price: High to Low',
                          selected: tempSort == 'price_high',
                          onTap: () =>
                              setModalState(() => tempSort = 'price_high'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'Condition',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: ['All', 'New', 'Like New', 'Good', 'Fair'].map((
                        cond,
                      ) {
                        return _buildChoiceChip(
                          label: cond,
                          selected: tempCondition == cond,
                          onTap: () =>
                              setModalState(() => tempCondition = cond),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          setState(() {
                            _selectedCondition = tempCondition;
                            _sortBy = tempSort;
                          });
                          Navigator.pop(context);
                        },
                        child: const Text('Apply Filters'),
                      ),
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

  Widget _buildChoiceChip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      selectedColor: AppColors.maroonTint,
      checkmarkColor: AppColors.maroon,
      labelStyle: TextStyle(
        color: selected ? AppColors.maroon : AppColors.textPrimary,
        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
        fontSize: 13,
      ),
      side: BorderSide(color: selected ? AppColors.maroon : AppColors.border),
      backgroundColor: Colors.white,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: UMPlaceAppBar(
        title: 'Explore',
        extraActions: [
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.tune_rounded, color: Colors.white),
                tooltip: 'Filter & Sort',
                onPressed: _openFilterSheet,
              ),
              if (_hasActiveFilters)
                Positioned(
                  right: 10,
                  top: 10,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: AppColors.gold,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            child: TextField(
              controller: _searchController,
              onChanged: (value) => setState(() => _searchQuery = value),
              decoration: InputDecoration(
                hintText: 'Search all campus listings...',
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

          const SizedBox(height: 12),

          // Single StreamBuilder powering both results count and grid
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('listings')
                  .orderBy('createdAt', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return const EmptyStateWidget(
                    icon: Icons.cloud_off_rounded,
                    title: 'Could not load listings',
                    subtitle: 'Please check your connection and try again.',
                  );
                }

                final allDocs = snapshot.hasData ? snapshot.data!.docs : [];
                final query = _searchQuery.trim().toLowerCase();

                final listings = allDocs
                    .map((doc) => Listing.fromFirestore(doc))
                    .where((item) {
                      if (item.status != 'active') return false;

                      if (!ListingCategories.matches(
                        item.category,
                        _selectedCategory,
                      )) {
                        return false;
                      }

                      if (_selectedCondition != 'All' &&
                          item.condition != _selectedCondition) {
                        return false;
                      }

                      if (query.isNotEmpty) {
                        final matchesTitle = item.title.toLowerCase().contains(
                          query,
                        );
                        final matchesCat = item.category.toLowerCase().contains(
                          query,
                        );
                        final matchesDesc = item.description
                            .toLowerCase()
                            .contains(query);
                        final matchesSeller = item.sellerName
                            .toLowerCase()
                            .contains(query);
                        if (!matchesTitle &&
                            !matchesCat &&
                            !matchesDesc &&
                            !matchesSeller) {
                          return false;
                        }
                      }
                      return true;
                    })
                    .toList();

                if (_sortBy == 'price_low') {
                  listings.sort((a, b) => a.price.compareTo(b.price));
                } else if (_sortBy == 'price_high') {
                  listings.sort((a, b) => b.price.compareTo(a.price));
                }

                return Column(
                  children: [
                    // Results Bar
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Row(
                        children: [
                          Text(
                            '${listings.length} ${listings.length == 1 ? 'listing' : 'listings'} found',
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                          ),
                          const Spacer(),
                          if (_hasActiveFilters)
                            GestureDetector(
                              onTap: () {
                                setState(() {
                                  _selectedCondition = 'All';
                                  _sortBy = 'newest';
                                });
                              },
                              child: Container(
                                margin: const EdgeInsets.only(right: 8),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.maroonTint,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      'Clear Filters',
                                      style: TextStyle(
                                        color: AppColors.maroon,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    SizedBox(width: 4),
                                    Icon(
                                      Icons.close_rounded,
                                      size: 13,
                                      color: AppColors.maroon,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          const Row(
                            children: [
                              Icon(
                                Icons.location_on_outlined,
                                size: 15,
                                color: AppColors.maroon,
                              ),
                              SizedBox(width: 3),
                              Text(
                                'UM Campus',
                                style: TextStyle(
                                  color: AppColors.maroon,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12.5,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 12),

                    Expanded(
                      child: listings.isEmpty
                          ? EmptyStateWidget(
                              icon: Icons.search_off_rounded,
                              title: 'No matching listings',
                              subtitle:
                                  'Try clearing your search or adjusting your category & condition filters.',
                              actionLabel: 'Reset All',
                              onAction: () {
                                _searchController.clear();
                                setState(() {
                                  _searchQuery = '';
                                  _selectedCategory = 'All';
                                  _selectedCondition = 'All';
                                  _sortBy = 'newest';
                                });
                              },
                            )
                          : GridView.builder(
                              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 2,
                                    crossAxisSpacing: 12,
                                    mainAxisSpacing: 12,
                                    childAspectRatio: 0.67,
                                  ),
                              itemCount: listings.length,
                              itemBuilder: (context, index) {
                                final listing = listings[index];
                                final sellerDisplay =
                                    listing.sellerName.isNotEmpty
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
                            ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
