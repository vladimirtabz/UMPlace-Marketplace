import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import '../../../bloc/users/create_listing_bloc.dart';
import '../../../models/listing.dart';
import '../../../services/auth_service.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/toast_utils.dart';

class CreateListingScreen extends StatelessWidget {
  final Listing? listing;

  const CreateListingScreen({super.key, this.listing});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => CreateListingBloc(),
      child: _CreateListingView(listing: listing),
    );
  }
}

class _CreateListingView extends StatefulWidget {
  final Listing? listing;

  const _CreateListingView({this.listing});

  @override
  State<_CreateListingView> createState() => _CreateListingViewState();
}

class _CreateListingViewState extends State<_CreateListingView> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _priceController = TextEditingController();

  String _selectedCategory = ListingCategories.createOptions.first;
  String _selectedCondition = 'New';
  final List<String> _existingImageUrls = [];
  final List<XFile> _selectedImages = [];
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    if (widget.listing != null) {
      _titleController.text = widget.listing!.title;
      _descController.text = widget.listing!.description;
      _priceController.text = widget.listing!.price.toStringAsFixed(0);
      _selectedCategory = ListingCategories.normalize(widget.listing!.category);
      _selectedCondition = widget.listing!.condition.isNotEmpty
          ? widget.listing!.condition
          : 'New';
      _existingImageUrls.addAll(widget.listing!.images);
    }
    _priceController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  int get _totalPhotoCount => _existingImageUrls.length + _selectedImages.length;

  Future<void> _pickImage() async {
    if (_totalPhotoCount >= 3) {
      ToastUtils.showTopRightToast(
        context,
        'Maximum of 3 photos allowed',
        isError: true,
      );
      return;
    }
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 40,
        maxWidth: 1080,
      );
      if (image != null) {
        setState(() => _selectedImages.add(image));
      }
    } catch (e) {
      if (mounted) {
        ToastUtils.showTopRightToast(
          context,
          'Error picking image: $e',
          isError: true,
        );
      }
    }
  }

  void _saveListing() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final title = _titleController.text.trim();
    final desc = _descController.text.trim();
    final price = double.parse(_priceController.text.trim());

    Listing? existingToPass;
    if (widget.listing != null) {
      final old = widget.listing!;
      existingToPass = Listing(
        id: old.id,
        title: old.title,
        price: old.price,
        category: old.category,
        description: old.description,
        sellerId: old.sellerId,
        sellerEmail: old.sellerEmail,
        sellerName: old.sellerName,
        condition: old.condition,
        images: List<String>.from(_existingImageUrls),
        createdAt: old.createdAt,
        status: old.status,
        views: old.views,
        likes: old.likes,
        offers: old.offers,
        rejectionReason: old.rejectionReason,
      );
    }

    context.read<CreateListingBloc>().add(
      CreateListingSubmitted(
        existingListing: existingToPass,
        title: title,
        description: desc,
        price: price,
        category: _selectedCategory,
        condition: _selectedCondition,
        images: _selectedImages,
      ),
    );
  }

  void _showPayoutSetupDialog() {
    final gcashCtrl = TextEditingController();
    final mayaCtrl = TextEditingController();
    bool saving = false;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text(
                'Set Up Payout Account',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Add at least one e-wallet so buyers\' escrow payments can be released to you after delivery.',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: gcashCtrl,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'GCash Number',
                      hintText: '0917 000 0000',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: mayaCtrl,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'Maya Number (optional)',
                      hintText: '0918 000 0000',
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: saving ? null : () => Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: saving
                      ? null
                      : () async {
                          if (gcashCtrl.text.trim().isEmpty &&
                              mayaCtrl.text.trim().isEmpty) {
                            ToastUtils.showTopRightToast(
                              context,
                              'Enter at least one e-wallet number',
                              isError: true,
                            );
                            return;
                          }
                          setDialogState(() => saving = true);
                          try {
                            await AuthService().updatePaymentMethods(
                              gcash: gcashCtrl.text,
                              maya: mayaCtrl.text,
                            );
                            if (dialogContext.mounted) {
                              Navigator.pop(dialogContext);
                            }
                            if (mounted) {
                              ToastUtils.showTopRightToast(
                                this.context,
                                'Payout method saved! Tap Post Listing again.',
                              );
                            }
                          } catch (e) {
                            setDialogState(() => saving = false);
                            if (mounted) {
                              ToastUtils.showTopRightToast(
                                this.context,
                                'Could not save: $e',
                                isError: true,
                              );
                            }
                          }
                        },
                  child: saving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final parsedPrice = double.tryParse(_priceController.text.trim());

    return BlocListener<CreateListingBloc, CreateListingState>(
      listener: (context, state) {
        if (state is CreateListingSuccess) {
          ToastUtils.showTopRightToast(context, state.message);
          Navigator.pop(context);
        } else if (state is CreateListingFailure) {
          if (state.error.toLowerCase().contains('payout')) {
            showDialog(
              context: context,
              builder: (ctx) => AlertDialog(
                title: const Text('Payout Method Needed'),
                content: Text(state.error),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: const Text('Later'),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.pop(ctx);
                      _showPayoutSetupDialog();
                    },
                    child: const Text('Set Up Now'),
                  ),
                ],
              ),
            );
          } else {
            ToastUtils.showTopRightToast(context, state.error, isError: true);
          }
        }
      },
      child: Scaffold(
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
          title: Text(
            widget.listing == null ? 'Create Listing' : 'Edit Listing',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: 18,
            ),
          ),
        ),
        body: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Photos Section
                _SectionCard(
                  title: 'Photos',
                  subtitle: '$_totalPhotoCount/3 photos • First photo is the cover',
                  child: SizedBox(
                    height: 102,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        if (_totalPhotoCount < 3)
                          GestureDetector(
                            onTap: _pickImage,
                            child: Container(
                              height: 100,
                              width: 100,
                              margin: const EdgeInsets.only(right: 10),
                              decoration: BoxDecoration(
                                color: AppColors.maroonTint,
                                border: Border.all(
                                  color: AppColors.maroon.withValues(alpha: 0.3),
                                ),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.add_a_photo_outlined,
                                    color: AppColors.maroon,
                                  ),
                                  SizedBox(height: 6),
                                  Text(
                                    'Add Photo',
                                    style: TextStyle(
                                      color: AppColors.maroon,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ...List.generate(_existingImageUrls.length, (index) {
                          return _PhotoThumb(
                            onRemove: () {
                              setState(() => _existingImageUrls.removeAt(index));
                            },
                            child: Image.network(
                              _existingImageUrls[index],
                              fit: BoxFit.cover,
                            ),
                          );
                        }),
                        ...List.generate(_selectedImages.length, (index) {
                          final file = _selectedImages[index];
                          return _PhotoThumb(
                            onRemove: () {
                              setState(() => _selectedImages.removeAt(index));
                            },
                            child: kIsWeb
                                ? Image.network(file.path, fit: BoxFit.cover)
                                : Image.file(
                                    File(file.path),
                                    fit: BoxFit.cover,
                                  ),
                          );
                        }),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // Item Details Section
                _SectionCard(
                  title: 'Item Details',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const _FieldLabel(text: 'Title', requiredField: true),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _titleController,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: const InputDecoration(
                          hintText: 'e.g. Engineering Math Textbook (4th Ed.)',
                        ),
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) {
                            return 'Please enter an item title';
                          }
                          if (val.trim().length < 3) {
                            return 'Title should be at least 3 characters';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      const _FieldLabel(text: 'Category', requiredField: true),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<String>(
                        initialValue:
                            ListingCategories.createOptions.contains(
                              _selectedCategory,
                            )
                            ? _selectedCategory
                            : ListingCategories.createOptions.first,
                        decoration: const InputDecoration(
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                        ),
                        onChanged: (String? newValue) {
                          if (newValue != null) {
                            setState(() => _selectedCategory = newValue);
                          }
                        },
                        items: ListingCategories.createOptions
                            .map<DropdownMenuItem<String>>((String value) {
                              return DropdownMenuItem<String>(
                                value: value,
                                child: Row(
                                  children: [
                                    Icon(
                                      ListingCategories.iconFor(value),
                                      size: 18,
                                      color: AppColors.maroon,
                                    ),
                                    const SizedBox(width: 10),
                                    Text(value),
                                  ],
                                ),
                              );
                            })
                            .toList(),
                      ),
                      const SizedBox(height: 16),

                      const _FieldLabel(text: 'Condition', requiredField: true),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(child: _buildConditionBtn('New')),
                          const SizedBox(width: 8),
                          Expanded(child: _buildConditionBtn('Like New')),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(child: _buildConditionBtn('Good')),
                          const SizedBox(width: 8),
                          Expanded(child: _buildConditionBtn('Fair')),
                        ],
                      ),
                      const SizedBox(height: 16),

                      const _FieldLabel(
                        text: 'Description',
                        requiredField: true,
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _descController,
                        maxLines: 4,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: const InputDecoration(
                          hintText:
                              'Mention item condition, included accessories, or preferred UM campus meetup spot...',
                        ),
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) {
                            return 'Please add a short description';
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Pricing Section
                _SectionCard(
                  title: 'Pricing',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const _FieldLabel(text: 'Price', requiredField: true),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _priceController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          prefixText: '₱ ',
                          prefixStyle: TextStyle(
                            color: AppColors.maroon,
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                          ),
                          hintText: '0.00',
                        ),
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) {
                            return 'Please enter a price';
                          }
                          final parsed = double.tryParse(val.trim());
                          if (parsed == null || parsed <= 0) {
                            return 'Enter a valid price greater than 0';
                          }
                          return null;
                        },
                      ),
                      if (parsedPrice != null && parsedPrice > 0) ...[
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.success.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.info_outline_rounded,
                                size: 16,
                                color: AppColors.success,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Estimated payout after 5% escrow fee: ₱${(parsedPrice * 0.95).toStringAsFixed(2)}',
                                  style: const TextStyle(
                                    color: AppColors.success,
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                SizedBox(
                  width: double.infinity,
                  child: BlocBuilder<CreateListingBloc, CreateListingState>(
                    builder: (context, state) {
                      final isLoading = state is CreateListingLoading;
                      return ElevatedButton(
                        onPressed: isLoading ? null : _saveListing,
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        child: isLoading
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : Text(
                                widget.listing == null
                                    ? 'Submit Listing for Review'
                                    : 'Save Changes',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 15,
                                ),
                              ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildConditionBtn(String label) {
    final isSelected = _selectedCondition == label;
    return Material(
      color: isSelected ? AppColors.maroon : Colors.white,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: () => setState(() => _selectedCondition = label),
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isSelected ? AppColors.maroon : AppColors.border,
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              color: isSelected ? Colors.white : AppColors.textPrimary,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              fontSize: 13.5,
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget child;

  const _SectionCard({
    required this.title,
    this.subtitle,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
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
            title,
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 16,
              color: AppColors.textPrimary,
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 2),
            Text(
              subtitle!,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
              ),
            ),
          ],
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String text;
  final bool requiredField;

  const _FieldLabel({required this.text, this.requiredField = false});

  @override
  Widget build(BuildContext context) {
    return RichText(
      text: TextSpan(
        text: text,
        style: const TextStyle(
          color: AppColors.textPrimary,
          fontSize: 13.5,
          fontWeight: FontWeight.w600,
        ),
        children: [
          if (requiredField)
            const TextSpan(
              text: ' *',
              style: TextStyle(color: AppColors.maroon),
            ),
        ],
      ),
    );
  }
}

class _PhotoThumb extends StatelessWidget {
  final Widget child;
  final VoidCallback onRemove;

  const _PhotoThumb({required this.child, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 100,
      width: 100,
      margin: const EdgeInsets.only(right: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          ClipRRect(borderRadius: BorderRadius.circular(11), child: child),
          Positioned(
            top: 4,
            right: 4,
            child: GestureDetector(
              onTap: onRemove,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: const BoxDecoration(
                  color: Colors.black54,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.close, color: Colors.white, size: 15),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
