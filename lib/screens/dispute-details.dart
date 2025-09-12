import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/bloc/user/user_bloc.dart';
import 'package:leaf_em/bloc/user/user_state.dart';
import 'package:leaf_em/services/dispute_service.dart';
import 'package:leaf_em/utils/global_variables.dart';
import 'package:leaf_em/widgets/image_gallery_modal.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

class DisputeDetails extends StatefulWidget {
  final String disputeId;
  final bool autoRespond;

  const DisputeDetails({
    super.key,
    required this.disputeId,
    this.autoRespond = false,
  });

  @override
  State<DisputeDetails> createState() => _DisputeDetailsState();
}

class _DisputeDetailsState extends State<DisputeDetails> {
  bool isResponding = false;
  bool isLoading = true;
  bool _isSubmittingResponse = false;
  String? errorMessage;
  Map<String, dynamic>? dispute;
  final DisputeService _disputeService = DisputeService();
  final TextEditingController _responseController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final ScrollController _scrollController = ScrollController();
  final GlobalKey _responseFormKey = GlobalKey();
  final FocusNode _responseFocusNode = FocusNode();
  final ImagePicker _imagePicker = ImagePicker();
  List<XFile> _selectedImages = [];

  @override
  void initState() {
    super.initState();
    _fetchDisputeDetails();
  }

  @override
  void dispose() {
    _responseController.dispose();
    _scrollController.dispose();
    _responseFocusNode.dispose();
    super.dispose();
  }

  // Helper methods to get user info from bloc
  String get userId {
    final userState = context.read<UserBloc>().state;
    if (userState is UserLoaded) {
      return userState.user.id;
    }
    return '';
  }

  String get userType {
    final userState = context.read<UserBloc>().state;
    if (userState is UserLoaded) {
      return userState.user.role;
    }
    return '';
  }

  Future<void> _fetchDisputeDetails() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final result = await _disputeService.fetchDisputeById(widget.disputeId);

      if (result['success'] == true) {
        print(result['data']);
        setState(() {
          dispute = result['data'] as Map<String, dynamic>;
          isLoading = false;
        });

        // Auto-trigger response form if autoRespond is true
        if (widget.autoRespond && mounted) {
          _autoTriggerResponse();
        }
      } else {
        setState(() {
          isLoading = false;
          errorMessage = result['message'] ?? 'Failed to fetch dispute details';
        });
      }
    } catch (e) {
      setState(() {
        isLoading = false;
        errorMessage = 'An error occurred: $e';
      });
    }
  }

  // Helper method to get dispute field with API field mapping
  String _getDisputeField(String field, [String defaultValue = '']) {
    if (dispute == null) return defaultValue;

    switch (field) {
      case 'disputeId':
        final id = dispute!['id']?.toString();
        if (id != null && id.length > 6) {
          return '#${id.substring(id.length - 6)}';
        }
        return id != null ? '#$id' : defaultValue;
      case 'appointmentNo':
        final appointment = dispute!['appointment'];
        print(appointment);
        if (appointment is Map) {
          final appointmentId = appointment['appointmentNo']?.toString();
          if (appointmentId != null && appointmentId.length > 6) {
            return '#${appointmentId.substring(appointmentId.length - 6)}';
          }
          return appointmentId != null ? '#$appointmentId' : '#N/A';
        }
        return defaultValue;
      case 'title':
        return dispute!['title']?.toString() ?? defaultValue;
      case 'reason':
        return dispute!['description']?.toString() ?? defaultValue;
      case 'status':
        return dispute!['status']?.toString() ?? defaultValue;
      case 'submittedDate':
        final createdAt = dispute!['createdAt']?.toString();
        if (createdAt != null) {
          try {
            final dateTime = DateTime.parse(createdAt).toLocal();
            return '${dateTime.day.toString().padLeft(2, '0')}/${dateTime.month.toString().padLeft(2, '0')}/${dateTime.year} ${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}:${dateTime.second.toString().padLeft(2, '0')}';
          } catch (e) {
            return createdAt;
          }
        }
        return defaultValue;
      case 'responseDate':
        final respondedAt = dispute!['respondedAt']?.toString();
        if (respondedAt != null) {
          try {
            final dateTime = DateTime.parse(respondedAt).toLocal();
            return '${dateTime.day.toString().padLeft(2, '0')}/${dateTime.month.toString().padLeft(2, '0')}/${dateTime.year} ${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}:${dateTime.second.toString().padLeft(2, '0')}';
          } catch (e) {
            return respondedAt;
          }
        }
        return defaultValue;
      case 'resolvedDate':
        final resolvedAt = dispute!['resolvedAt']?.toString();
        if (resolvedAt != null) {
          try {
            final dateTime = DateTime.parse(resolvedAt).toLocal();
            return '${dateTime.day.toString().padLeft(2, '0')}/${dateTime.month.toString().padLeft(2, '0')}/${dateTime.year} ${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}:${dateTime.second.toString().padLeft(2, '0')}';
          } catch (e) {
            return resolvedAt;
          }
        }
        return defaultValue;
      case 'sitterName':
        final against = dispute!['against'];
        if (against is Map) {
          return against['fullName']?.toString() ??
              '${against['firstName'] ?? ''} ${against['lastName'] ?? ''}'
                  .trim();
        }
        return defaultValue;
      case 'parentName':
        final raisedBy = dispute!['raisedBy'];
        if (raisedBy is Map) {
          return raisedBy['fullName']?.toString() ??
              '${raisedBy['firstName'] ?? ''} ${raisedBy['lastName'] ?? ''}'
                  .trim();
        }
        return defaultValue;
      case 'resolvedBy':
        final resolvedBy = dispute!['resolvedBy'];
        if (resolvedBy is Map) {
          return resolvedBy['fullName']?.toString() ??
              '${resolvedBy['firstName'] ?? ''} ${resolvedBy['lastName'] ?? ''}'
                  .trim();
        }
        return defaultValue;
      case 'response':
        return dispute!['response']?.toString() ?? '';
      case 'resolutionNote':
        return dispute!['resolutionNotes']?.toString() ??
            dispute!['resolutionNote']?.toString() ??
            dispute!['resolution']?.toString() ??
            '';
      default:
        return dispute![field]?.toString() ?? defaultValue;
    }
  }

  // Helper method to check if user has already responded
  bool _hasUserResponded() {
    final response = _getDisputeField('response');
    return response.isNotEmpty;
  }

  // Helper method to get proof images (uploaded by the person who filed the dispute)
  List<Map<String, dynamic>> _getProofImages() {
    if (dispute == null) return [];
    final images = dispute!['images'] ?? [];
    if (images is! List) return [];

    final raisedById = dispute!['raisedBy']?['id']?.toString();
    if (raisedById == null) return [];

    return List<Map<String, dynamic>>.from(images).where((image) {
      final uploadedById =
          image['uploaded_by']?['id']?.toString() ??
          image['uploaded_by']?['_id']?.toString();
      return uploadedById == raisedById;
    }).toList();
  }

  // Helper method to get response images (uploaded by the person responding to the dispute)
  List<Map<String, dynamic>> _getResponseImages() {
    if (dispute == null) return [];
    final images = dispute!['images'] ?? [];
    if (images is! List) return [];

    final againstId = dispute!['against']?['id']?.toString();
    if (againstId == null) return [];

    return List<Map<String, dynamic>>.from(images).where((image) {
      final uploadedById =
          image['uploaded_by']?['id']?.toString() ??
          image['uploaded_by']?['_id']?.toString();
      return uploadedById == againstId;
    }).toList();
  }

  int _getProofImagesCount() {
    return _getProofImages().length;
  }

  int _getResponseImagesCount() {
    return _getResponseImages().length;
  }

  List<Map<String, dynamic>> _formatImagesForGallery(
    List<Map<String, dynamic>> images,
  ) {
    return images.map((attachment) {
      final imageId = attachment['image_id'];
      if (imageId is Map) {
        return {
          'image_details': {
            'link': imageId['link']?.toString() ?? '',
            'name': imageId['name']?.toString() ?? 'Image',
          },
        };
      }
      return {
        'image_details': {'link': '', 'name': 'Image'},
      };
    }).toList();
  }

  void _showAttachmentsModal(BuildContext context, String imageType) {
    final attachments =
        imageType == 'proof' ? _getProofImages() : _getResponseImages();
    final formattedImages = _formatImagesForGallery(attachments);

    for (int i = 0; i < attachments.length; i++) {
      final imageId = attachments[i]['image_id'];
      if (imageId is Map) {
        final link = imageId['link']?.toString();
        final baseUrl = apiBaseUrl.replaceAll('/api', '');
      }
    }

    if (formattedImages.isNotEmpty) {
      _showAttachmentsGridModal(context, formattedImages);
    } else {
      // Show a simple dialog if no images
      showDialog(
        context: context,
        builder:
            (context) => AlertDialog(
              title: Text(
                'No Attachments',
                style: TextStyle(
                  fontFamily: 'Outfit-Bold',
                  color: AppColors.darkGreen,
                ),
              ),
              content: Text(
                'No attachments were found for this ${imageType == 'proof' ? 'dispute' : 'response'}.',
                style: TextStyle(fontFamily: 'Outfit', color: Colors.grey[700]),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(
                    'OK',
                    style: TextStyle(
                      fontFamily: 'Outfit-Bold',
                      color: AppColors.primaryButton,
                    ),
                  ),
                ),
              ],
            ),
      );
    }
  }

  void _showAttachmentsGridModal(
    BuildContext context,
    List<Map<String, dynamic>> formattedImages,
  ) {
    final baseUrl = apiBaseUrl.replaceAll('/api', '');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder:
          (context) => DraggableScrollableSheet(
            initialChildSize: 0.7,
            minChildSize: 0.5,
            maxChildSize: 0.9,
            builder:
                (context, scrollController) => Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(20),
                      topRight: Radius.circular(20),
                    ),
                  ),
                  child: Column(
                    children: [
                      // Handle bar
                      Container(
                        margin: EdgeInsets.only(top: 12, bottom: 8),
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.grey[300],
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),

                      // Header
                      Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 16,
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.attach_file_rounded,
                              color: AppColors.primaryButton,
                              size: 24,
                            ),
                            SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'Dispute Attachments',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontFamily: 'Outfit-Bold',
                                  color: AppColors.darkGreen,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.primaryButton.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                '${formattedImages.length} ${formattedImages.length == 1 ? 'image' : 'images'}',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontFamily: 'Outfit-Medium',
                                  color: AppColors.primaryButton,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      Divider(height: 1, color: Colors.grey[200]),

                      // Images grid
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.all(20),
                          child: GridView.builder(
                            controller: scrollController,
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  crossAxisSpacing: 16,
                                  mainAxisSpacing: 16,
                                  childAspectRatio: 1.0,
                                ),
                            itemCount: formattedImages.length,
                            itemBuilder: (context, index) {
                              final image = formattedImages[index];
                              final imageLink =
                                  image['image_details']['link']?.toString() ??
                                  '';
                              final imageName =
                                  image['image_details']['name']?.toString() ??
                                  'Image ${index + 1}';
                              final fullImageUrl = '$baseUrl$imageLink';

                              return GestureDetector(
                                onTap: () {
                                  // Close the grid modal first
                                  // Navigator.pop(context);

                                  // Then open the full gallery starting from the selected image
                                  showImageGallery(
                                    context: context,
                                    images: formattedImages,
                                    baseUrl: baseUrl,
                                    initialIndex: index,
                                  );
                                },
                                child: Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: Colors.grey[200]!,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.05),
                                        blurRadius: 8,
                                        offset: Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: Stack(
                                      children: [
                                        // Image
                                        Container(
                                          width: double.infinity,
                                          height: double.infinity,
                                          child:
                                              imageLink.isNotEmpty
                                                  ? Image.network(
                                                    fullImageUrl,
                                                    fit: BoxFit.cover,
                                                    loadingBuilder: (
                                                      context,
                                                      child,
                                                      loadingProgress,
                                                    ) {
                                                      if (loadingProgress ==
                                                          null)
                                                        return child;
                                                      return Container(
                                                        color: Colors.grey[100],
                                                        child: Center(
                                                          child: CircularProgressIndicator(
                                                            valueColor:
                                                                AlwaysStoppedAnimation<
                                                                  Color
                                                                >(
                                                                  AppColors
                                                                      .primaryButton,
                                                                ),
                                                            strokeWidth: 2,
                                                          ),
                                                        ),
                                                      );
                                                    },
                                                    errorBuilder: (
                                                      context,
                                                      error,
                                                      stackTrace,
                                                    ) {
                                                      return Container(
                                                        color: Colors.grey[100],
                                                        child: Column(
                                                          mainAxisAlignment:
                                                              MainAxisAlignment
                                                                  .center,
                                                          children: [
                                                            Icon(
                                                              Icons
                                                                  .broken_image_outlined,
                                                              color:
                                                                  Colors
                                                                      .grey[400],
                                                              size: 32,
                                                            ),
                                                            SizedBox(height: 8),
                                                            Text(
                                                              'Failed to load',
                                                              style: TextStyle(
                                                                fontSize: 12,
                                                                fontFamily:
                                                                    'Outfit',
                                                                color:
                                                                    Colors
                                                                        .grey[500],
                                                              ),
                                                              textAlign:
                                                                  TextAlign
                                                                      .center,
                                                            ),
                                                          ],
                                                        ),
                                                      );
                                                    },
                                                  )
                                                  : Container(
                                                    color: Colors.grey[100],
                                                    child: Column(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .center,
                                                      children: [
                                                        Icon(
                                                          Icons.image_outlined,
                                                          color:
                                                              Colors.grey[400],
                                                          size: 32,
                                                        ),
                                                        SizedBox(height: 8),
                                                        Text(
                                                          'No image',
                                                          style: TextStyle(
                                                            fontSize: 12,
                                                            fontFamily:
                                                                'Outfit',
                                                            color:
                                                                Colors
                                                                    .grey[500],
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                        ),

                                        // Overlay with image name and tap indicator
                                        Positioned(
                                          bottom: 0,
                                          left: 0,
                                          right: 0,
                                          child: Container(
                                            padding: EdgeInsets.all(8),
                                            decoration: BoxDecoration(
                                              gradient: LinearGradient(
                                                begin: Alignment.topCenter,
                                                end: Alignment.bottomCenter,
                                                colors: [
                                                  Colors.transparent,
                                                  Colors.black.withOpacity(0.7),
                                                ],
                                              ),
                                            ),
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Text(
                                                  imageName,
                                                  style: TextStyle(
                                                    fontSize: 12,
                                                    fontFamily: 'Outfit-Medium',
                                                    color: Colors.white,
                                                  ),
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                                SizedBox(height: 4),
                                                Row(
                                                  children: [
                                                    Icon(
                                                      Icons.zoom_in_rounded,
                                                      color: Colors.white,
                                                      size: 14,
                                                    ),
                                                    SizedBox(width: 4),
                                                    Text(
                                                      'Tap to view',
                                                      style: TextStyle(
                                                        fontSize: 10,
                                                        fontFamily: 'Outfit',
                                                        color: Colors.white70,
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
                            },
                          ),
                        ),
                      ),

                      // Footer with instruction
                      Container(
                        padding: EdgeInsets.only(
                          left: 20,
                          right: 20,
                          bottom: 40,
                          top: 20,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.cream,
                          borderRadius: BorderRadius.only(
                            bottomLeft: Radius.circular(20),
                            bottomRight: Radius.circular(20),
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.info_outline_rounded,
                              color: AppColors.primaryButton,
                              size: 16,
                            ),
                            SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Tap on any image to view it in full screen with zoom capabilities',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontFamily: 'Outfit',
                                  color: Colors.grey[600],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
          ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return AppColors.coral;
      case 'resolved':
        return AppColors.darkGreen;
      case 'rejected':
        return AppColors.primaryButton;
      default:
        return Colors.grey;
    }
  }

  String _getStatusText(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return 'PENDING';
      case 'resolved':
        return 'RESOLVED';
      case 'rejected':
        return 'REJECTED';
      default:
        return 'UNKNOWN';
    }
  }

  void _scrollToResponseForm() async {
    setState(() {
      isResponding = true;
    });

    // Wait for the widget to be built
    await Future.delayed(Duration(milliseconds: 100));

    // Find the render object of the response form
    final context = _responseFormKey.currentContext;
    if (context != null) {
      // Get the render object
      final RenderBox renderBox = context.findRenderObject() as RenderBox;
      final position = renderBox.localToGlobal(Offset.zero);

      // Calculate the scroll position (subtract some padding to show the form title)
      final scrollPosition = _scrollController.offset + position.dy - 100;

      // Animate to the position
      await _scrollController.animateTo(
        scrollPosition,
        duration: Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );

      // Focus the text field after scrolling
      await Future.delayed(Duration(milliseconds: 100));
      _responseFocusNode.requestFocus();
    }
  }

  void _autoTriggerResponse() async {
    // Check if the user can respond (is the dispute filed against them and pending)
    final bool isFiledAgainstMe = dispute?['against']?['id'] == userId;
    final String status = _getDisputeField('status');

    if (isFiledAgainstMe && status == 'pending' && !_hasUserResponded()) {
      // Wait a bit for the UI to settle, then trigger the response form
      await Future.delayed(Duration(milliseconds: 500));
      if (mounted) {
        _scrollToResponseForm();
      }
    }
  }

  Future<void> _pickImages() async {
    try {
      final List<XFile> images = await _imagePicker.pickMultiImage(
        imageQuality: 80,
        maxWidth: 1200,
        maxHeight: 1200,
        limit: 5,
      );

      setState(() {
        // Limit to 5 images total
        if (_selectedImages.length + images.length <= 5) {
          _selectedImages.addAll(images);
        } else {
          int remaining = 5 - _selectedImages.length;
          if (remaining > 0) {
            _selectedImages.addAll(images.take(remaining));
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'Maximum 5 images allowed. Only first $remaining images were added.',
                  style: TextStyle(fontFamily: 'Outfit-Medium'),
                ),
                backgroundColor: AppColors.coral,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            );
          }
        }
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Failed to pick images: $e',
            style: TextStyle(fontFamily: 'Outfit-Medium'),
          ),
          backgroundColor: AppColors.coral,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
    }
  }

  void _removeImage(int index) {
    setState(() {
      _selectedImages.removeAt(index);
    });
  }

  Future<void> _submitResponse() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isSubmittingResponse = true;
    });

    try {
      // Get image paths from selected images
      final imagePaths = _selectedImages.map((image) => image.path).toList();

      // Submit response using the dispute service
      final result = await _disputeService.submitDisputeResponse(
        disputeId: widget.disputeId,
        response: _responseController.text.trim(),
        imagePaths: imagePaths,
      );

      if (result['success'] == true) {
        // Store attachment count before clearing
        final attachmentCount = _selectedImages.length;

        // Success - clear form and show success message
        setState(() {
          isResponding = false;
          _isSubmittingResponse = false;
        });

        _responseController.clear();
        _selectedImages.clear();

        // Refresh dispute details to show the new response
        await _fetchDisputeDetails();

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Icon(Icons.check_circle_outline, color: Colors.white, size: 20),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Your response${attachmentCount > 0 ? ' with $attachmentCount attachment(s)' : ''} has been submitted successfully',
                    style: TextStyle(fontFamily: 'Outfit-Medium'),
                  ),
                ),
              ],
            ),
            backgroundColor: AppColors.darkGreen,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            duration: Duration(seconds: 3),
          ),
        );
      } else {
        // Error - show error message
        setState(() {
          _isSubmittingResponse = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Icon(Icons.error_outline, color: Colors.white, size: 20),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    result['message'] ?? 'Failed to submit response',
                    style: TextStyle(fontFamily: 'Outfit-Medium'),
                  ),
                ),
              ],
            ),
            backgroundColor: AppColors.coral,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            duration: Duration(seconds: 4),
          ),
        );
      }
    } catch (e) {
      setState(() {
        _isSubmittingResponse = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(Icons.error_outline, color: Colors.white, size: 20),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'An unexpected error occurred. Please try again.',
                  style: TextStyle(fontFamily: 'Outfit-Medium'),
                ),
              ),
            ],
          ),
          backgroundColor: AppColors.coral,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          duration: Duration(seconds: 4),
        ),
      );
    }
  }

  Widget _buildStatusTimeline() {
    final bool isSitter = userType.toLowerCase().contains('sitter');

    return Container(
      margin: EdgeInsets.symmetric(vertical: 20),
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.mediumGreen.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.timeline_rounded,
                  color: AppColors.mediumGreen,
                  size: 20,
                ),
              ),
              SizedBox(width: 12),
              Text(
                'Timeline',
                style: TextStyle(
                  fontSize: 18,
                  fontFamily: 'Outfit-Bold',
                  color: AppColors.darkGreen,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          SizedBox(height: 20),

          // Timeline items
          _buildTimelineItem(
            icon: Icons.flag_rounded,
            title: 'Dispute Filed',
            subtitle:
                isSitter
                    ? 'Filed by ${_getDisputeField('parentName')}'
                    : 'You filed this dispute',
            time: _getDisputeField('submittedDate'),
            isActive: true,
            color: AppColors.coral,
          ),

          if (_getDisputeField('response').isNotEmpty)
            _buildTimelineItem(
              icon: Icons.reply_rounded,
              title: 'Response Submitted',
              subtitle:
                  isSitter
                      ? 'You responded to this dispute'
                      : 'Sitter provided a response',
              time: _getDisputeField('responseDate', 'N/A'),
              isActive: true,
              color: AppColors.lightGreen,
            ),

          if (_getDisputeField('status') == 'resolved')
            _buildTimelineItem(
              icon: Icons.check_circle_rounded,
              title: 'Dispute Resolved',
              subtitle:
                  _getDisputeField('resolvedBy').isNotEmpty
                      ? 'Resolved by ${_getDisputeField('resolvedBy')}'
                      : 'Case has been closed',
              time: _getDisputeField('resolvedDate', 'N/A'),
              isActive: true,
              color: AppColors.darkGreen,
              isLast: true,
            )
          else
            _buildTimelineItem(
              icon: Icons.pending_rounded,
              title: 'Under Review',
              subtitle: 'Our team is reviewing this case',
              time: 'In progress',
              isActive: false,
              color: Colors.grey,
              isLast: true,
            ),
        ],
      ),
    );
  }

  Widget _buildTimelineItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required String time,
    required bool isActive,
    required Color color,
    bool isLast = false,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: isActive ? color : Colors.grey[300],
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: Colors.white, size: 20),
            ),
            if (!isLast)
              Container(
                width: 2,
                height: 40,
                color: Colors.grey[300],
                margin: EdgeInsets.symmetric(vertical: 8),
              ),
          ],
        ),
        SizedBox(width: 16),
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(bottom: isLast ? 0 : 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontFamily: 'Outfit-Bold',
                    color: isActive ? AppColors.darkGreen : Colors.grey[600],
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 14,
                    fontFamily: 'Outfit',
                    color: Colors.grey[600],
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  time,
                  style: TextStyle(
                    fontSize: 12,
                    fontFamily: 'Outfit',
                    color: Colors.grey[500],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDisputeInfo() {
    final bool isSitter = userType.toLowerCase().contains('sitter');

    return Container(
      margin: EdgeInsets.only(bottom: 20),
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: _getStatusColor(
                    _getDisputeField('status'),
                  ).withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.info_outline_rounded,
                  color: _getStatusColor(_getDisputeField('status')),
                  size: 20,
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Dispute Information',
                  style: TextStyle(
                    fontSize: 18,
                    fontFamily: 'Outfit-Bold',
                    color: AppColors.darkGreen,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: _getStatusColor(
                    _getDisputeField('status'),
                  ).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: _getStatusColor(
                      _getDisputeField('status'),
                    ).withOpacity(0.3),
                  ),
                ),
                child: Text(
                  _getStatusText(_getDisputeField('status')),
                  style: TextStyle(
                    fontSize: 11,
                    fontFamily: 'Outfit-Bold',
                    color: _getStatusColor(_getDisputeField('status')),
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 20),

          _buildInfoRow('Dispute ID', _getDisputeField('disputeId')),
          _buildInfoRow('Appointment No.', _getDisputeField('appointmentNo')),
          _buildInfoRow('Title', _getDisputeField('title')),
          _buildInfoRow(
            isSitter ? 'Filed by' : 'Sitter',
            isSitter
                ? _getDisputeField('parentName')
                : _getDisputeField('sitterName'),
          ),
          _buildInfoRow('Submitted Date', _getDisputeField('submittedDate')),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: TextStyle(
                fontFamily: 'Outfit-Medium',
                fontSize: 14,
                color: AppColors.darkGreen,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontFamily: 'Outfit',
                fontSize: 14,
                color: Colors.grey[700],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildComplaintSection() {
    // final bool isSitter = userType.toLowerCase().contains('sitter');
    final bool isFiledAgainstMe = dispute?['against']?['id'] == userId;
    final String role =
        isFiledAgainstMe
            ? dispute?['raisedBy']?['role']
            : dispute?['against']?['role'];

    return Container(
      margin: EdgeInsets.only(bottom: 20),
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.coral.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.report_problem_outlined,
                  color: AppColors.coral,
                  size: 20,
                ),
              ),
              SizedBox(width: 12),
              Text(
                role == 'parent'
                    ? 'Parent\'s Complaint'
                    : 'Sitter\'s Complaint',
                style: TextStyle(
                  fontSize: 18,
                  fontFamily: 'Outfit-Bold',
                  color: AppColors.darkGreen,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          SizedBox(height: 16),

          Container(
            width: double.infinity,
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.cream,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey[200]!),
            ),
            child: Text(
              _getDisputeField('reason'),
              style: TextStyle(
                fontSize: 14,
                fontFamily: 'Outfit',
                color: Colors.grey[700],
                height: 1.6,
              ),
            ),
          ),

          if (_getProofImagesCount() > 0) ...[
            SizedBox(height: 16),
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.primaryButton.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.attach_file_rounded,
                    color: AppColors.primaryButton,
                    size: 20,
                  ),
                  SizedBox(width: 8),
                  Text(
                    '${_getProofImagesCount()} attachment(s) provided',
                    style: TextStyle(
                      fontFamily: 'Outfit-Medium',
                      fontSize: 14,
                      color: AppColors.primaryButton,
                    ),
                  ),
                  Spacer(),
                  TextButton(
                    onPressed: () => _showAttachmentsModal(context, 'proof'),
                    child: Text(
                      'View',
                      style: TextStyle(
                        fontFamily: 'Outfit-Bold',
                        fontSize: 14,
                        color: AppColors.primaryButton,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildResponseSection() {
    if (_getDisputeField('response').isEmpty) {
      return SizedBox.shrink();
    }

    final bool isFiledAgainstMe = dispute?['against']?['id'] == userId;
    final String responseAuthor =
        isFiledAgainstMe ? 'Your Response' : 'Sitter\'s Response';

    return Container(
      margin: EdgeInsets.only(bottom: 20),
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.lightGreen.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.reply_rounded,
                  color: AppColors.lightGreen,
                  size: 20,
                ),
              ),
              SizedBox(width: 12),
              Text(
                responseAuthor,
                style: TextStyle(
                  fontSize: 18,
                  fontFamily: 'Outfit-Bold',
                  color: AppColors.darkGreen,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          SizedBox(height: 16),

          Container(
            width: double.infinity,
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.lightGreen.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.lightGreen.withOpacity(0.3)),
            ),
            child: Text(
              _getDisputeField('response'),
              style: TextStyle(
                fontSize: 14,
                fontFamily: 'Outfit',
                color: AppColors.darkGreen,
                height: 1.6,
              ),
            ),
          ),

          // Show response images if they exist
          if (_getResponseImagesCount() > 0) ...[
            SizedBox(height: 16),
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.lightGreen.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.attach_file_rounded,
                    color: AppColors.lightGreen,
                    size: 20,
                  ),
                  SizedBox(width: 8),
                  Text(
                    '${_getResponseImagesCount()} response attachment(s)',
                    style: TextStyle(
                      fontFamily: 'Outfit-Medium',
                      fontSize: 14,
                      color: AppColors.lightGreen,
                    ),
                  ),
                  Spacer(),
                  TextButton(
                    onPressed: () => _showAttachmentsModal(context, 'response'),
                    child: Text(
                      'View',
                      style: TextStyle(
                        fontFamily: 'Outfit-Bold',
                        fontSize: 14,
                        color: AppColors.lightGreen,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildResolutionSection() {
    if (_getDisputeField('status') != 'resolved') {
      return SizedBox.shrink();
    }

    final resolutionNote = _getDisputeField('resolutionNote');
    final resolvedBy = _getDisputeField('resolvedBy');
    final resolvedDate = _getDisputeField('resolvedDate');

    return Container(
      margin: EdgeInsets.only(bottom: 20),
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.darkGreen.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.check_circle_outline_rounded,
                  color: AppColors.darkGreen,
                  size: 20,
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Resolution',
                  style: TextStyle(
                    fontSize: 18,
                    fontFamily: 'Outfit-Bold',
                    color: AppColors.darkGreen,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.darkGreen.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: AppColors.darkGreen.withOpacity(0.3),
                  ),
                ),
                child: Text(
                  'RESOLVED',
                  style: TextStyle(
                    fontSize: 11,
                    fontFamily: 'Outfit-Bold',
                    color: AppColors.darkGreen,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 16),

          // Resolution details
          if (resolvedBy.isNotEmpty) ...[
            _buildResolutionInfoRow('Resolved by', resolvedBy),
          ],
          if (resolvedDate.isNotEmpty) ...[
            _buildResolutionInfoRow('Resolved on', resolvedDate),
          ],

          // Resolution notes (if available)
          if (resolutionNote.isNotEmpty) ...[
            SizedBox(height: 16),
            Text(
              'Resolution Notes',
              style: TextStyle(
                fontSize: 14,
                fontFamily: 'Outfit-Bold',
                color: AppColors.darkGreen,
              ),
            ),
            SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.darkGreen.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.darkGreen.withOpacity(0.3)),
              ),
              child: Text(
                resolutionNote,
                style: TextStyle(
                  fontSize: 14,
                  fontFamily: 'Outfit',
                  color: AppColors.darkGreen,
                  height: 1.6,
                ),
              ),
            ),
          ] else ...[
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.darkGreen.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.darkGreen.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline_rounded,
                    color: AppColors.darkGreen,
                    size: 20,
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'This dispute has been resolved. No additional notes were provided.',
                      style: TextStyle(
                        fontSize: 14,
                        fontFamily: 'Outfit',
                        color: AppColors.darkGreen,
                        height: 1.6,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildResolutionInfoRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: TextStyle(
                fontFamily: 'Outfit-Medium',
                fontSize: 14,
                color: AppColors.darkGreen,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontFamily: 'Outfit',
                fontSize: 14,
                color: Colors.grey[700],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImageAttachmentSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Attachments',
              style: TextStyle(
                fontSize: 16,
                fontFamily: 'Outfit-Bold',
                color: AppColors.darkGreen,
              ),
            ),
            Text(
              ' (Optional)',
              style: TextStyle(
                fontSize: 14,
                fontFamily: 'Outfit',
                color: Colors.grey[500],
              ),
            ),
          ],
        ),
        SizedBox(height: 8),
        Text(
          'Add images to support your response (max 5 images)',
          style: TextStyle(
            fontSize: 12,
            fontFamily: 'Outfit',
            color: Colors.grey[600],
          ),
        ),
        SizedBox(height: 12),

        // Add images button
        GestureDetector(
          onTap: _selectedImages.length < 5 ? _pickImages : null,
          child: Container(
            width: double.infinity,
            height: 50,
            decoration: BoxDecoration(
              border: Border.all(
                color:
                    _selectedImages.length < 5
                        ? AppColors.primaryButton.withOpacity(0.3)
                        : Colors.grey[300]!,
                style: BorderStyle.solid,
              ),
              borderRadius: BorderRadius.circular(12),
              color:
                  _selectedImages.length < 5
                      ? AppColors.primaryButton.withOpacity(0.05)
                      : Colors.grey[100],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.add_photo_alternate_outlined,
                  color:
                      _selectedImages.length < 5
                          ? AppColors.primaryButton
                          : Colors.grey[400],
                  size: 20,
                ),
                SizedBox(width: 8),
                Text(
                  _selectedImages.length < 5
                      ? 'Add Images (${_selectedImages.length}/5)'
                      : 'Maximum images reached (5/5)',
                  style: TextStyle(
                    fontFamily: 'Outfit-Medium',
                    fontSize: 14,
                    color:
                        _selectedImages.length < 5
                            ? AppColors.primaryButton
                            : Colors.grey[500],
                  ),
                ),
              ],
            ),
          ),
        ),

        // Display selected images
        if (_selectedImages.isNotEmpty) ...[
          SizedBox(height: 16),
          Container(
            height: 100,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _selectedImages.length,
              itemBuilder: (context, index) {
                final image = _selectedImages[index];
                return Container(
                  margin: EdgeInsets.only(right: 12),
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey[300]!),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Stack(
                      children: [
                        // Image
                        Container(
                          width: double.infinity,
                          height: double.infinity,
                          child: Image.file(
                            File(image.path),
                            fit: BoxFit.cover,
                          ),
                        ),
                        // Remove button
                        Positioned(
                          top: 4,
                          right: 4,
                          child: GestureDetector(
                            onTap: () => _removeImage(index),
                            child: Container(
                              width: 24,
                              height: 24,
                              decoration: BoxDecoration(
                                color: AppColors.coral,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.close,
                                color: Colors.white,
                                size: 14,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildResponseForm() {
    final bool isFiledAgainstMe = dispute?['against']?['id'] == userId;

    if (_getDisputeField('status') != 'pending' ||
        _hasUserResponded() ||
        !isFiledAgainstMe ||
        !isResponding) {
      return SizedBox.shrink();
    }

    return Container(
      key: _responseFormKey,
      margin: EdgeInsets.only(bottom: 20),
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.primaryButton.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.edit_rounded,
                    color: AppColors.primaryButton,
                    size: 20,
                  ),
                ),
                SizedBox(width: 12),
                Text(
                  'Write Your Response',
                  style: TextStyle(
                    fontSize: 18,
                    fontFamily: 'Outfit-Bold',
                    color: AppColors.darkGreen,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            SizedBox(height: 16),

            Text(
              'Please provide a detailed response to address the concerns raised in this dispute:',
              style: TextStyle(
                fontSize: 14,
                fontFamily: 'Outfit',
                color: Colors.grey[600],
                height: 1.5,
              ),
            ),
            SizedBox(height: 16),

            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: TextFormField(
                controller: _responseController,
                focusNode: _responseFocusNode,
                maxLines: 6,
                style: TextStyle(
                  fontFamily: 'Outfit',
                  fontSize: 14,
                  color: Colors.black,
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Response cannot be empty';
                  }
                  if (value.trim().length < 20) {
                    return 'Please provide a more detailed response (at least 20 characters)';
                  }
                  return null;
                },
                decoration: InputDecoration(
                  hintText: 'Enter your detailed response here...',
                  hintStyle: TextStyle(
                    fontFamily: 'Outfit',
                    fontSize: 14,
                    color: Colors.grey[500],
                  ),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.all(16),
                  errorStyle: TextStyle(
                    fontFamily: 'Outfit',
                    fontSize: 12,
                    color: AppColors.coral,
                  ),
                ),
              ),
            ),
            SizedBox(height: 20),

            // Image attachment section
            _buildImageAttachmentSection(),
            SizedBox(height: 20),

            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed:
                        _isSubmittingResponse
                            ? null
                            : () {
                              setState(() {
                                isResponding = false;
                              });
                              _responseController.clear();
                              _selectedImages.clear();
                            },
                    style: OutlinedButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      foregroundColor:
                          _isSubmittingResponse
                              ? Colors.grey[400]
                              : Colors.grey[600],
                      side: BorderSide(
                        color:
                            _isSubmittingResponse
                                ? Colors.grey[200]!
                                : Colors.grey[300]!,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      'Cancel',
                      style: TextStyle(fontFamily: 'Outfit-Bold', fontSize: 16),
                    ),
                  ),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _isSubmittingResponse ? null : _submitResponse,
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      backgroundColor:
                          _isSubmittingResponse
                              ? Colors.grey[400]
                              : AppColors.primaryButton,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child:
                        _isSubmittingResponse
                            ? Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      Colors.white,
                                    ),
                                  ),
                                ),
                                SizedBox(width: 8),
                                Text(
                                  'Submitting...',
                                  style: TextStyle(
                                    fontFamily: 'Outfit-Bold',
                                    fontSize: 16,
                                  ),
                                ),
                              ],
                            )
                            : Text(
                              'Submit Response',
                              style: TextStyle(
                                fontFamily: 'Outfit-Bold',
                                fontSize: 16,
                              ),
                            ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // final bool isSitter = userType.toLowerCase().contains('sitter');
    final bool isFiledAgainstMe = dispute?['against']?['id'] == userId;
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: AppColors.darkGreen,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, size: 20, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Dispute Details',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontFamily: 'Unbounded-Bold',
            fontWeight: FontWeight.w700,
          ),
        ),
        centerTitle: true,
      ),
      body:
          isLoading
              ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(
                        AppColors.darkGreen,
                      ),
                    ),
                    SizedBox(height: 16),
                    Text(
                      'Loading dispute details...',
                      style: TextStyle(
                        fontFamily: 'Outfit-Medium',
                        fontSize: 16,
                        color: AppColors.darkGreen,
                      ),
                    ),
                  ],
                ),
              )
              : errorMessage != null
              ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.error_outline, size: 64, color: AppColors.coral),
                    SizedBox(height: 16),
                    Text(
                      'Error Loading Dispute',
                      style: TextStyle(
                        fontFamily: 'Outfit-Bold',
                        fontSize: 20,
                        color: AppColors.darkGreen,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      errorMessage!,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'Outfit',
                        fontSize: 16,
                        color: Colors.grey[600],
                      ),
                    ),
                    SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: _fetchDisputeDetails,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryButton,
                        foregroundColor: Colors.white,
                      ),
                      child: Text(
                        'Retry',
                        style: TextStyle(fontFamily: 'Outfit-Bold'),
                      ),
                    ),
                  ],
                ),
              )
              : SingleChildScrollView(
                controller: _scrollController,
                padding: EdgeInsets.all(screenWidth * 0.05),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildDisputeInfo(),
                    _buildComplaintSection(),
                    _buildResponseSection(),
                    _buildResponseForm(),
                    _buildResolutionSection(),
                    _buildStatusTimeline(),
                  ],
                ),
              ),
      bottomNavigationBar:
          !isLoading &&
                  errorMessage == null &&
                  dispute != null &&
                  isFiledAgainstMe &&
                  _getDisputeField('status') == 'pending' &&
                  !_hasUserResponded() &&
                  !isResponding
              ? Container(
                padding: EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: Offset(0, -2),
                    ),
                  ],
                ),
                child: SafeArea(
                  child: SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: _scrollToResponseForm,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryButton,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.reply_rounded, size: 20),
                          SizedBox(width: 8),
                          Text(
                            'Respond to Dispute',
                            style: TextStyle(
                              fontFamily: 'Outfit-Bold',
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              )
              : null,
    );
  }
}
