import 'package:flutter/material.dart';
import '../../../services/auth_service.dart';
import '../../../services/paymongo_service.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/toast_utils.dart';
import '../widgets/secure_payment_widgets.dart';

class SecurePaymentScreen extends StatelessWidget {
  final String itemTitle;
  final String price;
  final String sellerName;
  final String sellerId;
  final String listingId;
  final String category;

  const SecurePaymentScreen({
    super.key,
    required this.itemTitle,
    required this.price,
    required this.sellerName,
    required this.sellerId,
    required this.listingId,
    required this.category,
  });

  Future<void> _handlePayment(BuildContext context, String method) async {
    final numericPrice =
        double.tryParse(price.replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0.0;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    try {
      final transactionId = await PaymongoService.createEscrowTransaction(
        buyerId: AuthService().currentUserId!,
        sellerId: sellerId,
        listingId: listingId,
        listingTitle: itemTitle,
        category: category,
        amount: numericPrice,
        paymentMethod: method.toLowerCase(),
      );

      final source = await PaymongoService.createSource(
        numericPrice,
        method == 'GCash' ? 'gcash' : 'paymaya',
        'https://www.google.com',
        'https://www.google.com',
      );

      if (context.mounted) Navigator.pop(context);

      if (source != null) {
        final checkoutUrl = source['attributes']['redirect']['checkout_url'];

        if (context.mounted) {
          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (context) => PaymentSimulationDialog(
              method: method,
              url: checkoutUrl,
              transactionId: transactionId,
              onSuccess: () => _showSuccessScreen(context),
            ),
          );
        }
      } else {
        if (context.mounted) {
          ToastUtils.showTopRightToast(
            context,
            'Could not connect to PayMongo checkout. Please check your key or try again.',
            isError: true,
          );
        }
      }
    } catch (e) {
      if (context.mounted) {
        Navigator.pop(context);
        ToastUtils.showTopRightToast(context, 'Error: $e', isError: true);
      }
    }
  }

  void _showSuccessScreen(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => PaymentSuccessBottomSheet(price: price),
    );
  }

  @override
  Widget build(BuildContext context) {
    final numericPrice =
        double.tryParse(price.replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0.0;
    final commission = numericPrice * 0.05;
    final sellerReceives = (numericPrice - commission).clamp(0, double.infinity);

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
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Secure Payment',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 18,
              ),
            ),
            Text(
              'Step 2 of 2 • Escrow Protected',
              style: TextStyle(color: Colors.white70, fontSize: 12),
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              color: AppColors.goldSoft,
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.shield_outlined, color: AppColors.warning),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Your Payment is Protected',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'UMPlace holds your payment in escrow until you confirm receipt of the item.',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12.5,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Order Summary',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                  ),
                  const SizedBox(height: 12),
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
                        Text(
                          itemTitle,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Seller: $sellerName',
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 14),
                          child: Divider(height: 1),
                        ),
                        PaymentPriceRow(
                          label: 'Item Price',
                          value: '₱${numericPrice.toStringAsFixed(2)}',
                        ),
                        const SizedBox(height: 8),
                        PaymentPriceRow(
                          label: 'Escrow Fee (5% incl.)',
                          value: '₱${commission.toStringAsFixed(2)}',
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 14),
                          child: Divider(height: 1),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Total Payment',
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 16,
                              ),
                            ),
                            Text(
                              '₱${numericPrice.toStringAsFixed(2)}',
                              style: const TextStyle(
                                color: AppColors.maroon,
                                fontWeight: FontWeight.w800,
                                fontSize: 19,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.success.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.check_circle_outline,
                                color: AppColors.success,
                                size: 16,
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  'Seller receives ₱${sellerReceives.toStringAsFixed(2)} after 5% escrow commission',
                                  style: const TextStyle(
                                    color: AppColors.success,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),
                  const Text(
                    'Select Payment Method',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                  ),
                  const SizedBox(height: 12),

                  PaymentMethodTile(
                    title: 'GCash',
                    subtitle: 'Pay securely via GCash e-wallet',
                    color: Colors.blue.shade600,
                    initial: 'G',
                    onTap: () => _handlePayment(context, 'GCash'),
                  ),
                  const SizedBox(height: 12),
                  PaymentMethodTile(
                    title: 'Maya (PayMaya)',
                    subtitle: 'Pay securely via Maya e-wallet',
                    color: Colors.green.shade600,
                    initial: 'M',
                    onTap: () => _handlePayment(context, 'Maya'),
                  ),

                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: const Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.lock_outline,
                          color: AppColors.textSecondary,
                          size: 17,
                        ),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'All payments are protected in escrow. Funds are only released to the seller once you confirm receipt.',
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 12,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
