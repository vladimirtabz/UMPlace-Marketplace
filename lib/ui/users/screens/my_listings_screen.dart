import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../../models/listing.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/toast_utils.dart';
import '../widgets/empty_state_widget.dart';
import '../widgets/my_listings_widgets.dart';
import 'create_listing_screen.dart';
import 'product_details_screen.dart';

class MyListingsScreen extends StatefulWidget {
  const MyListingsScreen({super.key});

  @override
  State<MyListingsScreen> createState() => _MyListingsScreenState();
}

class _MyListingsScreenState extends State<MyListingsScreen> {
  final user = FirebaseAuth.instance.currentUser;
  String _selectedStatus = 'All';

  Future<void> _deleteListing(String id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Listing?'),
        content: const Text('This listing will be permanently removed.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await FirebaseFirestore.instance
            .collection('listings')
            .doc(id)
            .delete()
            .timeout(const Duration(seconds: 15));
        if (mounted) {
          ToastUtils.showTopRightToast(context, 'Listing deleted');
        }
      } catch (e) {
        if (mounted) {
          ToastUtils.showTopRightToast(context, 'Error: $e', isError: true);
        }
      }
    }
  }

  Future<void> _markAsSold(String id, String title) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Mark as Sold?'),
        content: Text(
          '"$title" will be marked as sold and removed from active browsing.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.success),
            child: const Text('Mark as Sold'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await FirebaseFirestore.instance
          .collection('listings')
          .doc(id)
          .update({'status': 'sold'})
          .timeout(const Duration(seconds: 15));
      if (mounted) {
        ToastUtils.showTopRightToast(context, 'Listing marked as sold!');
      }
    } catch (e) {
      if (mounted) {
        ToastUtils.showTopRightToast(context, 'Error: $e', isError: true);
      }
    }
  }

  void _viewListing(Listing listing) {
    final sellerDisplay = listing.sellerName.isNotEmpty
        ? listing.sellerName
        : 'You';
    final sellerInitial = sellerDisplay.isNotEmpty
        ? sellerDisplay[0].toUpperCase()
        : 'U';

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProductDetailsScreen(
          title: listing.title,
          price: '₱${listing.price.toStringAsFixed(0)}',
          category: listing.category,
          description: listing.description,
          condition: listing.condition,
          sellerId: listing.sellerId,
          sellerName: sellerDisplay,
          sellerInitials: sellerInitial,
          isNegotiable: false,
          images: listing.images,
          listingId: listing.id,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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
          'My Listings',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const CreateListingScreen(),
                  ),
                );
              },
              icon: const Icon(Icons.add, color: AppColors.textPrimary, size: 18),
              label: const Text(
                'New',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.gold,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 12),
              ),
            ),
          ),
        ],
      ),
      body: user == null
          ? const EmptyStateWidget(
              icon: Icons.lock_outline,
              title: 'Sign in required',
              subtitle: 'Please sign in to manage your listings.',
            )
          : StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('listings')
                  .where('sellerId', isEqualTo: user!.uid)
                  .snapshots(),
              builder: (context, snapshot) {
                final allDocs = snapshot.hasData ? snapshot.data!.docs : [];
                int countStatus(String s) => allDocs
                    .where((d) => (d.data() as Map<String, dynamic>)['status'] == s)
                    .length;

                final activeCount = countStatus('active');
                final pendingCount = countStatus('pending');
                final rejectedCount = countStatus('rejected');
                final soldCount = countStatus('sold');

                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Row(
                        children: [
                          Expanded(
                            child: ListingStatBox(
                              icon: Icons.inventory_2_outlined,
                              label: 'Active',
                              value: '$activeCount',
                              bgColor: Colors.white,
                              isValueGreen: true,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: ListingStatBox(
                              icon: Icons.pending_outlined,
                              label: 'Pending',
                              value: '$pendingCount',
                              bgColor: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: ListingStatBox(
                              icon: Icons.sell_outlined,
                              label: 'Sold',
                              value: '$soldCount',
                              bgColor: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Scrollable Filter Tabs
                    Container(
                      width: double.infinity,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        border: Border(
                          top: BorderSide(color: AppColors.border),
                          bottom: BorderSide(color: AppColors.border),
                        ),
                      ),
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Row(
                          children: [
                            _buildFilterTab('All', allDocs.length),
                            _buildFilterTab('Pending', pendingCount),
                            _buildFilterTab('Active', activeCount),
                            _buildFilterTab('Sold', soldCount),
                            _buildFilterTab('Rejected', rejectedCount),
                          ],
                        ),
                      ),
                    ),

                    Expanded(
                      child: Builder(
                        builder: (context) {
                          if (snapshot.connectionState ==
                              ConnectionState.waiting) {
                            return const Center(
                              child: CircularProgressIndicator(),
                            );
                          }

                          final filteredDocs = _selectedStatus == 'All'
                              ? allDocs
                              : allDocs
                                    .where(
                                      (d) =>
                                          (d.data()
                                              as Map<
                                                String,
                                                dynamic
                                              >)['status'] ==
                                          _selectedStatus.toLowerCase(),
                                    )
                                    .toList();

                          if (snapshot.hasError) {
                            return const EmptyStateWidget(
                              icon: Icons.cloud_off_rounded,
                              title: 'Could not load listings',
                              subtitle: 'Please try again in a moment.',
                            );
                          }

                          if (filteredDocs.isEmpty) {
                            return EmptyStateWidget(
                              icon: Icons.inventory_2_outlined,
                              title: _selectedStatus == 'All'
                                  ? 'No listings yet'
                                  : 'No $_selectedStatus listings',
                              subtitle: _selectedStatus == 'All'
                                  ? 'Tap "+ New" to post your first campus item!'
                                  : 'Items with $_selectedStatus status will appear here.',
                              actionLabel: _selectedStatus == 'All'
                                  ? 'Create Listing'
                                  : null,
                              onAction: _selectedStatus == 'All'
                                  ? () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) =>
                                              const CreateListingScreen(),
                                        ),
                                      );
                                    }
                                  : null,
                            );
                          }

                          return ListView.separated(
                            padding: const EdgeInsets.all(16),
                            itemCount: filteredDocs.length,
                            separatorBuilder: (context, index) =>
                                const SizedBox(height: 12),
                            itemBuilder: (context, index) {
                              final listing = Listing.fromFirestore(
                                filteredDocs[index],
                              );

                              return ListingCard(
                                title: listing.title,
                                price: '₱${listing.price.toStringAsFixed(0)}',
                                views: listing.views.toString(),
                                likes: listing.likes.toString(),
                                offers: '${listing.offers} offers',
                                status: listing.status,
                                rejectionReason: listing.rejectionReason,
                                imageUrl: listing.images.isNotEmpty
                                    ? listing.images[0]
                                    : null,
                                onView: () => _viewListing(listing),
                                onMarkAsSold: listing.status == 'active'
                                    ? () => _markAsSold(listing.id, listing.title)
                                    : null,
                                onEdit: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          CreateListingScreen(listing: listing),
                                    ),
                                  );
                                },
                                onDelete: () => _deleteListing(listing.id),
                              );
                            },
                          );
                        },
                      ),
                    ),
                  ],
                );
              },
            ),
    );
  }

  Widget _buildFilterTab(String status, int count) {
    final isSelected = _selectedStatus == status;
    return GestureDetector(
      onTap: () => setState(() => _selectedStatus = status),
      child: ListingTab(label: '$status ($count)', isSelected: isSelected),
    );
  }
}
