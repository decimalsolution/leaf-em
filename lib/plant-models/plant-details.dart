import 'dart:io';
import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/parent-pages/add-new-plant.dart';
import 'package:leaf_em/plant-models/edit-plant-info.dart';
import 'package:leaf_em/plant-models/plant.dart';
import 'package:leaf_em/services/plant_service.dart';
import 'package:leaf_em/services/file_service.dart';
import 'package:image_picker/image_picker.dart';
import 'package:leaf_em/utils/global_variables.dart';

class PlantDetailScreen extends StatefulWidget {
  final String plantId;
  final Function(String)? onDelete;
  final Function(Map<String, dynamic>)? onUpdate;

  const PlantDetailScreen({
    super.key,
    required this.plantId,
    this.onDelete,
    this.onUpdate,
  });

  @override
  _PlantDetailScreenState createState() => _PlantDetailScreenState();
}

class _PlantDetailScreenState extends State<PlantDetailScreen>
    with TickerProviderStateMixin {
  File? _image;
  final ImagePicker _picker = ImagePicker();
  final PlantService _plantService = PlantService();
  final FileService _fileService = FileService();

  Map<String, dynamic>? _plantData;
  bool _isLoading = true;
  bool _isUpdatingImage = false;
  String? _errorMessage;

  late AnimationController _fadeController;
  late AnimationController _slideController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeOutCubic),
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _slideController, curve: Curves.easeOutCubic),
    );
    _fetchPlantData();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    super.dispose();
  }

  Future<void> _fetchPlantData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final result = await _plantService.fetchPlantById(widget.plantId);

      if (result['success']) {
        setState(() {
          _plantData = result['data'];
          _isLoading = false;
        });
        _fadeController.forward();
        _slideController.forward();
      } else {
        setState(() {
          _errorMessage = result['message'] ?? 'Failed to fetch plant data';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'An unexpected error occurred';
        _isLoading = false;
      });
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    final pickedFile = await _picker.pickImage(source: source);
    if (pickedFile != null) {
      Navigator.of(context).pop(); // Close image picker first

      // Show confirmation dialog
      _showImageUpdateConfirmationDialog(File(pickedFile.path));
    }
  }

  Future<void> _updatePlantImage(File imageFile) async {
    setState(() {
      _isUpdatingImage = true;
    });

    try {
      // Step 1: Upload the image
      final uploadResult = await _fileService.uploadFiles([imageFile]);

      if (!uploadResult['success']) {
        throw Exception(uploadResult['message'] ?? 'Failed to upload image');
      }

      // Step 2: Get the uploaded image ID
      final uploadedFiles = uploadResult['data'] as List<dynamic>;
      if (uploadedFiles.isEmpty) {
        throw Exception('No file was uploaded');
      }

      final imageId = uploadedFiles[0]['id']?.toString();
      if (imageId == null) {
        throw Exception('Image upload returned invalid response');
      }

      // Step 3: Update the plant with the new image ID
      final updateResult = await _plantService.updatePlant(
        plantId: widget.plantId,
        plantImageId: imageId,
      );

      if (!updateResult['success']) {
        throw Exception(updateResult['message'] ?? 'Failed to update plant');
      }

      // Step 4: Update local state and refresh data
      setState(() {
        _image = imageFile;
        _isUpdatingImage = false;
      });

      await _fetchPlantData(); // Refresh plant data from server

      if (widget.onUpdate != null && _plantData != null) {
        widget.onUpdate!(_plantData!);
      }

      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(Icons.check_circle, color: Colors.white, size: 20),
              SizedBox(width: 8),
              Text('Plant image updated successfully!'),
            ],
          ),
          backgroundColor: AppColors.mediumGreen,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          margin: EdgeInsets.all(16),
        ),
      );
    } catch (e) {
      setState(() {
        _isUpdatingImage = false;
      });

      // Show error message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(Icons.error_outline, color: Colors.white, size: 20),
              SizedBox(width: 8),
              Expanded(
                child: Text(e.toString().replaceFirst('Exception: ', '')),
              ),
            ],
          ),
          backgroundColor: AppColors.coral,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          margin: EdgeInsets.all(16),
        ),
      );
    }
  }

  void _showImageUpdateConfirmationDialog(File imageFile) {
    showDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(0.6),
      builder:
          (context) => Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
            elevation: 16,
            child: Container(
              width: MediaQuery.of(context).size.width * 0.9,
              constraints: BoxConstraints(maxWidth: 400),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 20,
                    offset: Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.fromLTRB(32, 32, 32, 24),
                    decoration: BoxDecoration(
                      color: AppColors.lightGreen.withOpacity(0.05),
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(24),
                        topRight: Radius.circular(24),
                      ),
                    ),
                    child: Column(
                      children: [
                        Container(
                          width: 72,
                          height: 72,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                AppColors.lightGreen,
                                AppColors.mediumGreen,
                              ],
                            ),
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.lightGreen.withOpacity(0.3),
                                blurRadius: 12,
                                offset: Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Icon(
                            Icons.photo_camera_rounded,
                            size: 36,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(height: 16),
                        Text(
                          'Update Plant Image?',
                          style: TextStyle(
                            fontSize: 18,
                            fontFamily: 'Unbounded-Bold',
                            color: AppColors.darkGreen,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'This will replace the current plant image with the new one you selected.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14,
                            fontFamily: 'Outfit-Medium',
                            color: AppColors.gray,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.all(24),
                    child: Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () => Navigator.of(context).pop(),
                            child: Container(
                              padding: EdgeInsets.symmetric(vertical: 16),
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: AppColors.gray.withOpacity(0.3),
                                  width: 1,
                                ),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                'CANCEL',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: AppColors.gray,
                                  fontFamily: 'Outfit-Bold',
                                  fontSize: 16,
                                ),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: 16),
                        Expanded(
                          child: GestureDetector(
                            onTap: () {
                              Navigator.of(context).pop();
                              _updatePlantImage(imageFile);
                            },
                            child: Container(
                              padding: EdgeInsets.symmetric(vertical: 16),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    AppColors.lightGreen,
                                    AppColors.mediumGreen,
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.lightGreen.withOpacity(
                                      0.3,
                                    ),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Text(
                                'UPDATE',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontFamily: 'Outfit-Bold',
                                  fontSize: 16,
                                ),
                              ),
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

  Future<void> _deletePlant() async {
    final result = await _plantService.deletePlant(widget.plantId);

    if (result['success']) {
      if (widget.onDelete != null) {
        widget.onDelete!(widget.plantId);
      }
      Navigator.of(context).pop();
      Navigator.of(context).pop();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(Icons.error_outline, color: Colors.white, size: 20),
              SizedBox(width: 8),
              Expanded(
                child: Text(result['message'] ?? 'Failed to delete plant'),
              ),
            ],
          ),
          backgroundColor: AppColors.coral,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          margin: EdgeInsets.all(16),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final screenWidth = size.width;
    final screenHeight = size.height;

    return Scaffold(
      backgroundColor: AppColors.cream,
      body:
          _isLoading
              ? Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      AppColors.cream,
                      AppColors.neutralBeige.withOpacity(0.3),
                    ],
                  ),
                ),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              AppColors.lightGreen.withOpacity(0.1),
                              AppColors.mediumGreen.withOpacity(0.1),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(50),
                        ),
                        child: CircularProgressIndicator(
                          color: AppColors.mediumGreen,
                          strokeWidth: 3,
                        ),
                      ),
                      SizedBox(height: 24),
                      Text(
                        'Loading plant details...',
                        style: TextStyle(
                          color: AppColors.darkGreen,
                          fontSize: 16,
                          fontFamily: 'Outfit-Medium',
                        ),
                      ),
                    ],
                  ),
                ),
              )
              : _errorMessage != null
              ? Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      AppColors.cream,
                      AppColors.neutralBeige.withOpacity(0.3),
                    ],
                  ),
                ),
                child: SafeArea(
                  child: Column(
                    children: [
                      _buildAppBar(),
                      Expanded(
                        child: Center(
                          child: Container(
                            margin: EdgeInsets.all(screenWidth * 0.08),
                            padding: EdgeInsets.all(screenWidth * 0.06),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(24),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.coral.withOpacity(0.1),
                                  blurRadius: 20,
                                  offset: const Offset(0, 10),
                                ),
                              ],
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  padding: EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: AppColors.coral.withOpacity(0.1),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    Icons.error_outline_rounded,
                                    size: screenWidth * 0.15,
                                    color: AppColors.coral,
                                  ),
                                ),
                                SizedBox(height: screenHeight * 0.02),
                                Text(
                                  'Oops! Something went wrong',
                                  style: TextStyle(
                                    color: AppColors.darkGreen,
                                    fontSize: 20,
                                    fontFamily: 'Unbounded-Bold',
                                  ),
                                ),
                                SizedBox(height: screenHeight * 0.01),
                                Text(
                                  _errorMessage!,
                                  style: TextStyle(
                                    color: AppColors.gray,
                                    fontSize: 16,
                                    fontFamily: 'Outfit-Medium',
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                SizedBox(height: screenHeight * 0.03),
                                _buildActionButton(
                                  'TRY AGAIN',
                                  AppColors.lightGreen,
                                  Icons.refresh_rounded,
                                  _fetchPlantData,
                                  screenWidth,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              )
              : _buildMainContent(screenWidth, screenHeight),
    );
  }

  Widget _buildAppBar() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: AppColors.darkGreen.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            GestureDetector(
              onTap: () => Navigator.of(context).pop(),
              child: Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.lightGreen.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.arrow_back_ios,
                  color: AppColors.darkGreen,
                  size: 20,
                ),
              ),
            ),
            SizedBox(width: 16),
            Expanded(
              child: Text(
                'Plant Details',
                style: TextStyle(
                  color: AppColors.darkGreen,
                  fontSize: 24,
                  fontFamily: 'Unbounded-Bold',
                ),
              ),
            ),
            if (!_isLoading && _plantData != null)
              GestureDetector(
                onTap: () async {
                  final Plant plant = Plant.fromJson(_plantData!);
                  final updatedPlant = await Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => AddNewPlant(plantId: plant.id),
                    ),
                  );
                  if (updatedPlant != null) {
                    await _fetchPlantData();
                    if (widget.onUpdate != null && _plantData != null) {
                      widget.onUpdate!(_plantData!);
                    }
                  }
                },
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [AppColors.lightGreen, AppColors.mediumGreen],
                    ),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.lightGreen.withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Text(
                    'Edit',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontFamily: 'Outfit-Bold',
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildMainContent(double screenWidth, double screenHeight) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.cream, AppColors.neutralBeige.withOpacity(0.3)],
        ),
      ),
      child: Column(
        children: [
          _buildAppBar(),
          Expanded(
            child: SingleChildScrollView(
              physics: BouncingScrollPhysics(),
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: SlideTransition(
                  position: _slideAnimation,
                  child: Column(
                    children: [
                      _buildImageSection(screenWidth, screenHeight),
                      _buildContentSection(screenWidth, screenHeight),
                      _buildActionButtons(screenWidth, screenHeight),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImageSection(double screenWidth, double screenHeight) {
    return Container(
      margin: EdgeInsets.all(16),
      child: Stack(
        children: [
          Container(
            width: double.infinity,
            height: screenHeight * 0.25,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColors.lightGreen.withOpacity(0.1),
                  AppColors.mediumGreen.withOpacity(0.1),
                ],
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: AppColors.darkGreen.withOpacity(0.1),
                  blurRadius: 15,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: _buildImageWidget(context),
            ),
          ),
          Positioned(
            top: 12,
            right: 12,
            child: GestureDetector(
              onTap:
                  _isUpdatingImage
                      ? null
                      : () => _showImagePickerBottomSheet(
                        screenWidth,
                        screenHeight,
                      ),
              child: Container(
                padding: EdgeInsets.all(10),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors:
                        _isUpdatingImage
                            ? [
                              AppColors.gray.withOpacity(0.6),
                              AppColors.gray.withOpacity(0.4),
                            ]
                            : [
                              AppColors.darkGreen,
                              AppColors.darkGreen.withOpacity(0.8),
                            ],
                  ),
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: (_isUpdatingImage
                              ? AppColors.gray
                              : AppColors.darkGreen)
                          .withOpacity(0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child:
                    _isUpdatingImage
                        ? SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.white,
                            ),
                          ),
                        )
                        : Icon(
                          Icons.camera_alt_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContentSection(double screenWidth, double screenHeight) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16),
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.darkGreen.withOpacity(0.08),
            blurRadius: 15,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildPlantHeader(),
          SizedBox(height: 20),
          _buildInfoGrid(screenWidth),
        ],
      ),
    );
  }

  Widget _buildPlantHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppColors.lightGreen.withOpacity(0.1),
                AppColors.mediumGreen.withOpacity(0.1),
              ],
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: AppColors.lightGreen.withOpacity(0.3),
              width: 1,
            ),
          ),
          child: Text(
            (_plantData!['summary']?['categoryLabel'] != null &&
                    _plantData!['summary']['categoryLabel']
                        .toString()
                        .isNotEmpty)
                ? _plantData!['summary']['categoryLabel']
                    .toString()
                    .toUpperCase()
                : 'UNCATEGORIZED',
            style: TextStyle(
              fontSize: 11,
              fontFamily: 'Outfit-Bold',
              color: AppColors.mediumGreen,
              letterSpacing: 0.4,
            ),
          ),
        ),
        SizedBox(height: 10),
        Text(
          (_plantData!['name'] ?? 'Unknown Plant').toString(),
          style: TextStyle(
            fontSize: 24,
            fontFamily: 'Unbounded-Bold',
            color: AppColors.darkGreen,
            height: 1.1,
          ),
        ),
        if (_plantData!['summary']?['locationLabel'] != null &&
            _plantData!['summary']['locationLabel'].toString().isNotEmpty)
          Padding(
            padding: EdgeInsets.only(top: 6),
            child: Row(
              children: [
                Icon(
                  Icons.location_on_rounded,
                  color: AppColors.gray,
                  size: 14,
                ),
                SizedBox(width: 3),
                Text(
                  _plantData!['summary']['locationLabel'].toString(),
                  style: TextStyle(
                    fontSize: 13,
                    fontFamily: 'Outfit-Medium',
                    color: AppColors.gray,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildInfoGrid(double screenWidth) {
    return Column(
      children: [
        _buildInfoCard(
          'Description',
          (_plantData!['description'] != null &&
                  _plantData!['description'].toString().isNotEmpty)
              ? _plantData!['description'].toString()
              : 'No description provided yet. Add one to help your plant sitter understand your plant better.',
          Icons.description_rounded,
          AppColors.lightGreen,
        ),
        _buildInfoCard(
          'Care Instructions',
          (_plantData!['careInstructions'] != null &&
                  _plantData!['careInstructions'].toString().isNotEmpty)
              ? _plantData!['careInstructions'].toString()
              : 'No care instructions provided. Consider adding specific watering, lighting, and feeding instructions.',
          Icons.spa_rounded,
          AppColors.mediumGreen,
        ),
        _buildInfoCard(
          'Plant Address',
          (_plantData!['address'] != null &&
                  _plantData!['address'].toString().isNotEmpty)
              ? _plantData!['address'].toString()
              : 'Address not provided',
          Icons.home_rounded,
          AppColors.sage,
        ),
      ],
    );
  }

  Widget _buildInfoCard(
    String title,
    String content,
    IconData icon,
    Color color,
  ) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              SizedBox(width: 12),
              Text(
                title,
                style: TextStyle(
                  fontSize: 16,
                  fontFamily: 'Unbounded-Medium',
                  color: AppColors.darkGreen,
                ),
              ),
            ],
          ),
          SizedBox(height: 12),
          Padding(
            padding: EdgeInsets.only(left: 44),
            child: Text(
              content,
              style: TextStyle(
                fontSize: 14,
                fontFamily: 'Outfit-Regular',
                color: AppColors.darkGray,
                height: 1.5,
              ),
            ),
          ),
          SizedBox(height: 8),
          Padding(
            padding: EdgeInsets.only(left: 44),
            child: Container(
              height: 1,
              color: AppColors.neutralBeige.withOpacity(0.3),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(double screenWidth, double screenHeight) {
    return Container(
      margin: EdgeInsets.fromLTRB(16, 16, 16, 20),
      child: Row(
        children: [
          Expanded(
            child: _buildActionButton(
              'Edit Plant',
              AppColors.lightGreen,
              Icons.edit_rounded,
              () async {
                final Plant plant = Plant.fromJson(_plantData!);
                final updatedPlant = await Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => AddNewPlant(plantId: plant.id),
                  ),
                );
                if (updatedPlant != null) {
                  await _fetchPlantData();
                  if (widget.onUpdate != null && _plantData != null) {
                    widget.onUpdate!(_plantData!);
                  }
                }
              },
              screenWidth,
            ),
          ),
          SizedBox(width: 12),
          Expanded(
            child: _buildActionButton(
              'Delete Plant',
              AppColors.coral,
              Icons.delete_rounded,
              () => _showDeleteConfirmationDialog(),
              screenWidth,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(
    String text,
    Color color,
    IconData icon,
    VoidCallback onPressed,
    double screenWidth,
  ) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: [color, color.withOpacity(0.8)]),
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.3),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 18),
            SizedBox(width: 7),
            Text(
              text,
              style: TextStyle(
                color: Colors.white,
                fontFamily: 'Outfit-Bold',
                fontSize: 15,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showImagePickerBottomSheet(double screenWidth, double screenHeight) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (BuildContext context) {
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: SafeArea(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  SizedBox(height: 24),
                  Container(
                    padding: EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          AppColors.lightGreen.withOpacity(0.1),
                          AppColors.mediumGreen.withOpacity(0.1),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(50),
                    ),
                    child: Icon(
                      Icons.photo_camera,
                      color: AppColors.mediumGreen,
                      size: 32,
                    ),
                  ),
                  SizedBox(height: 16),
                  Text(
                    'Update Plant Photo',
                    style: TextStyle(
                      fontSize: 20,
                      fontFamily: 'Unbounded-Bold',
                      color: AppColors.darkGreen,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Choose a new photo for your plant',
                    style: TextStyle(
                      fontSize: 14,
                      fontFamily: 'Outfit-Medium',
                      color: AppColors.gray,
                    ),
                  ),
                  SizedBox(height: 32),
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () => _pickImage(ImageSource.camera),
                          child: Container(
                            padding: EdgeInsets.symmetric(vertical: 16),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  AppColors.mediumGreen,
                                  AppColors.darkGreen,
                                ],
                              ),
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.mediumGreen.withOpacity(0.3),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Column(
                              children: [
                                Icon(
                                  Icons.camera_alt_rounded,
                                  color: Colors.white,
                                  size: 24,
                                ),
                                SizedBox(height: 8),
                                Text(
                                  'Camera',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontFamily: 'Outfit-Bold',
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 16),
                      Expanded(
                        child: GestureDetector(
                          onTap: () => _pickImage(ImageSource.gallery),
                          child: Container(
                            padding: EdgeInsets.symmetric(vertical: 16),
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: AppColors.mediumGreen,
                                width: 2,
                              ),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Column(
                              children: [
                                Icon(
                                  Icons.photo_library_rounded,
                                  color: AppColors.mediumGreen,
                                  size: 24,
                                ),
                                SizedBox(height: 8),
                                Text(
                                  'Gallery',
                                  style: TextStyle(
                                    color: AppColors.mediumGreen,
                                    fontFamily: 'Outfit-Bold',
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 24),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _showDeleteConfirmationDialog() {
    showDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(0.6),
      builder:
          (context) => Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
            elevation: 16,
            child: Container(
              width: MediaQuery.of(context).size.width * 0.9,
              constraints: BoxConstraints(maxWidth: 400),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 20,
                    offset: Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.fromLTRB(32, 32, 32, 24),
                    decoration: BoxDecoration(
                      color: AppColors.coral.withOpacity(0.05),
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(24),
                        topRight: Radius.circular(24),
                      ),
                    ),
                    child: Column(
                      children: [
                        Container(
                          width: 72,
                          height: 72,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                AppColors.coral,
                                AppColors.coral.withOpacity(0.8),
                              ],
                            ),
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.coral.withOpacity(0.3),
                                blurRadius: 12,
                                offset: Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Icon(
                            Icons.delete_rounded,
                            size: 36,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(height: 16),
                        Text(
                          'Delete Plant?',
                          style: TextStyle(
                            fontSize: 24,
                            fontFamily: 'Unbounded-Bold',
                            color: AppColors.darkGreen,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'This action cannot be undone. All plant data and care history will be permanently deleted.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14,
                            fontFamily: 'Outfit-Medium',
                            color: AppColors.gray,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.all(24),
                    child: Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () => Navigator.of(context).pop(),
                            child: Container(
                              padding: EdgeInsets.symmetric(vertical: 16),
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: AppColors.gray.withOpacity(0.3),
                                  width: 1,
                                ),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                'CANCEL',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: AppColors.gray,
                                  fontFamily: 'Outfit-Bold',
                                  fontSize: 16,
                                ),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: 16),
                        Expanded(
                          child: GestureDetector(
                            onTap: () {
                              Navigator.of(context).pop();
                              _deletePlant();
                            },
                            child: Container(
                              padding: EdgeInsets.symmetric(vertical: 16),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    AppColors.coral,
                                    AppColors.coral.withOpacity(0.8),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.coral.withOpacity(0.3),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Text(
                                'DELETE',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontFamily: 'Outfit-Bold',
                                  fontSize: 16,
                                ),
                              ),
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

  Widget _buildImageWidget(BuildContext context) {
    if (_image != null) {
      return Image.file(
        _image!,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (context, error, stackTrace) {
          return _buildPlaceholderImage();
        },
      );
    }

    if (_plantData != null &&
        _plantData!['plantImage'] != null &&
        _plantData!['plantImage']['url'] != null) {
      final imageUrl =
          apiBaseUrl.replaceAll('/api', '') +
          _plantData!['plantImage']['url'].toString();

      if (imageUrl.startsWith('http')) {
        return Image.network(
          imageUrl,
          fit: BoxFit.cover,
          width: double.infinity,
          height: double.infinity,
          errorBuilder: (context, error, stackTrace) {
            return _buildPlaceholderImage();
          },
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return Center(
              child: CircularProgressIndicator(
                value:
                    loadingProgress.expectedTotalBytes != null
                        ? loadingProgress.cumulativeBytesLoaded /
                            loadingProgress.expectedTotalBytes!
                        : null,
                color: AppColors.mediumGreen,
              ),
            );
          },
        );
      } else {
        try {
          final file = File(imageUrl);
          if (file.existsSync()) {
            return Image.file(
              file,
              fit: BoxFit.cover,
              width: double.infinity,
              height: double.infinity,
              errorBuilder: (context, error, stackTrace) {
                return _buildPlaceholderImage();
              },
            );
          }
        } catch (e) {
          print('Error loading local image: $e');
        }
      }
    }

    return _buildPlaceholderImage();
  }

  Widget _buildPlaceholderImage() {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.lightGreen.withOpacity(0.2),
            AppColors.mediumGreen.withOpacity(0.1),
          ],
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.8),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.spa_rounded,
              size: 48,
              color: AppColors.mediumGreen,
            ),
          ),
          SizedBox(height: 16),
          Text(
            'No photo yet',
            style: TextStyle(
              color: AppColors.mediumGreen,
              fontFamily: 'Outfit-Medium',
              fontSize: 16,
            ),
          ),
          Text(
            'Tap the camera icon to add one',
            style: TextStyle(
              color: AppColors.gray,
              fontFamily: 'Outfit-Regular',
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}
