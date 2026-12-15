import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../../../models/transaction.dart';
import '../../../services/auth_service.dart';
import '../../../services/paymongo_service.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/toast_utils.dart';
import '../widgets/empty_state_widget.dart';
import '../widgets/review_widgets.dart';
import '../widgets/transactions_widgets.dart';

class TransactionsScreen extends StatelessWidget {
  const TransactionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final currentUserId = AuthService().currentUserId;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: AppColors.maroon,
          leading: IconButton(
            icon: const Icon(
              Icons.arrow_back_ios_new_rounded,
              color: Colors.white,
              size: 20,
            ),
            onPressed: () => Navigator.pop(context),
          ),
          title: const Text(
            'My Transactions',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
          ),
          bottom: const TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            indicatorColor: AppColors.gold,
            indicatorWeight: 3,
            labelStyle: TextStyle(fontWeight: FontWeight.w700),
            tabs: [
              Tab(text: 'Purchases'),
              Tab(text: 'Sales'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildTransactionList(context, currentUserId, isBuyer: true),
            _buildTransactionList(context, currentUserId, isBuyer: false),
          ],
        ),
      ),
    );
  }

  Widget _buildTransactionList(
    BuildContext context,
    String? userId, {
    required bool isBuyer,
  }) {
    if (userId == null) {
      return const EmptyStateWidget(
        icon: Icons.lock_outline,
        title: 'Sign in required',
        subtitle: 'Please sign in to view your transactions.',
      );
    }

    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('transactions')
          .where(isBuyer ? 'buyerId' : 'sellerId', isEqualTo: userId)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return EmptyStateWidget(
            icon: Icons.cloud_off_rounded,
            title: 'Could not load transactions',
            subtitle: '${snapshot.error}',
          );
        }
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final docs = snapshot.data?.docs ?? [];
        if (docs.isEmpty) {
          return EmptyStateWidget(
            icon: isBuyer
                ? Icons.shopping_bag_outlined
                : Icons.storefront_outlined,
            title: isBuyer ? 'No purchases yet' : 'No sales yet',
            subtitle: isBuyer
                ? 'Items you buy through UMPlace Escrow will appear here.'
                : 'Earnings from items you sell via Escrow will appear here.',
          );
        }

        final transactions = docs
            .map((doc) => TransactionModel.fromFirestore(doc))
            .toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: transactions.length,
          itemBuilder: (context, index) {
            final tx = transactions[index];
            return TransactionCard(
              tx: tx,
              isBuyer: isBuyer,
              onConfirmReceipt: () => _confirmReceipt(context, tx),
              onLeaveReview: (isBuyer && tx.status == 'released')
                  ? () => _openReviewModal(context, tx)
                  : null,
            );
          },
        );
      },
    );
  }

  void _openReviewModal(BuildContext context, TransactionModel tx) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => ReviewModal(tx: tx),
    );
  }

  void _confirmReceipt(BuildContext context, TransactionModel tx) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Receipt?'),
        content: const Text(
          'Only confirm once you have inspected the item in person. This will release the escrow funds to the seller and cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await PaymongoService.releaseFunds(tx.id);
              if (context.mounted) {
                ToastUtils.showTopRightToast(
                  context,
                  'Funds released to seller!',
                );
                showDialog(
                  context: context,
                  barrierDismissible: false,
                  builder: (context) => ReviewModal(tx: tx),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.success,
              foregroundColor: Colors.white,
            ),
            child: const Text('Confirm & Release'),
          ),
        ],
      ),
    );
  }
}
