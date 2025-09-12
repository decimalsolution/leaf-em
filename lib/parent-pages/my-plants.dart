import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/parent-pages/add-new-plant.dart';
import 'package:leaf_em/plant-models/plant-details.dart';
import 'package:leaf_em/plant-models/plant.dart';
import 'package:leaf_em/services/plant_service.dart';
import 'package:leaf_em/utils/global_variables.dart';
import 'package:leaf_em/widgets/awesome_loader.dart';

class MyPlants extends StatefulWidget {
  const MyPlants({super.key});

  @override
  State<MyPlants> createState() => _MyPlantsState();
}

class _MyPlantsState extends State<MyPlants> with TickerProviderStateMixin {
  final PlantService _plantService = PlantService();
  List<Plant> plants = [];
  bool _isLoading = false;
  String? _errorMessage;
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;
  final TextEditingController _searchController = TextEditingController();
  List<Plant> _filteredPlants = [];

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeOutCubic),
    );
    _searchController.addListener(_filterPlants);
    _fetchPlants();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _filterPlants() {
    final query = _searchController.text.toLowerCase().trim();
    if (!mounted) return;
    setState(() {
      if (query.isEmpty) {
        _filteredPlants = List.from(plants);
      } else {
        _filteredPlants =
            plants.where((plant) {
              final name = plant.name.toLowerCase();
              final description = plant.description.toLowerCase();
              return name.contains(query) || description.contains(query);
            }).toList();
      }
    });
  }

  Future<void> _fetchPlants() async {
    if (!mounted) return;
    if (mounted) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      final result = await _plantService.fetchPlants();

      if (result['success']) {
        if (mounted) {
          setState(() {
            plants = result['data'] as List<Plant>;
            _filteredPlants = List.from(plants);
            _isLoading = false;
          });
          _fadeController.forward();
        }
      } else {
        if (mounted) {
          setState(() {
            _errorMessage = result['message'] ?? 'Failed to fetch plants';
            _isLoading = false;
          });
          _showErrorSnackBar(_errorMessage!);
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'An error occurred while fetching plants';
          _isLoading = false;
        });
        _showErrorSnackBar(_errorMessage!);
      }
    }
  }

  Future<void> _deletePlant(Plant plant) async {
    if (plant.id == null) {
      _showErrorSnackBar('Cannot delete plant: missing ID');
      return;
    }

    final confirmed = await _showDeleteConfirmationDialog(plant);
    if (!confirmed) return;

    if (mounted) {
      setState(() {
        _isLoading = true;
      });
    }

    try {
      final result = await _plantService.deletePlant(plant.id!);

      if (result['success']) {
        if (mounted) {
          setState(() {
            plants.remove(plant);
            _filteredPlants.remove(plant);
            _isLoading = false;
          });
          _showSuccessSnackBar('Plant deleted successfully');
        }
      } else {
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
          _showErrorSnackBar(result['message'] ?? 'Failed to delete plant');
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        _showErrorSnackBar('An error occurred while deleting plant');
      }
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(Icons.error_outline, color: Colors.white, size: 20),
            SizedBox(width: 8),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: AppColors.coral,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: EdgeInsets.all(16),
      ),
    );
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(Icons.check_circle_outline, color: Colors.white, size: 20),
            SizedBox(width: 8),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: AppColors.lightGreen,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: EdgeInsets.all(16),
      ),
    );
  }

  Future<bool> _showDeleteConfirmationDialog(Plant plant) async {
    return await showDialog<bool>(
          context: context,
          builder:
              (context) => AlertDialog(
                backgroundColor: AppColors.cream,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                contentPadding: EdgeInsets.all(24),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.coral.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.delete_outline_rounded,
                        color: AppColors.coral,
                        size: 32,
                      ),
                    ),
                    SizedBox(height: 20),
                    Text(
                      'Delete Plant',
                      style: TextStyle(
                        fontSize: 20,
                        fontFamily: 'Unbounded-Bold',
                        color: AppColors.darkGreen,
                      ),
                    ),
                    SizedBox(height: 16),
                    RichText(
                      textAlign: TextAlign.center,
                      text: TextSpan(
                        style: TextStyle(
                          fontSize: 16,
                          color: AppColors.darkGray,
                          fontFamily: 'Outfit-Regular',
                          height: 1.4,
                        ),
                        children: [
                          TextSpan(text: 'Are you sure you want to delete '),
                          TextSpan(
                            text: '"${plant.name}"',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: AppColors.darkGreen,
                            ),
                          ),
                          TextSpan(text: '? This action cannot be undone.'),
                        ],
                      ),
                    ),
                    SizedBox(height: 24),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => Navigator.pop(context, false),
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(color: AppColors.darkGreen),
                              padding: EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: Text(
                              'Cancel',
                              style: TextStyle(
                                color: AppColors.darkGreen,
                                fontSize: 16,
                                fontFamily: 'Outfit-SemiBold',
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: 16),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () => Navigator.pop(context, true),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.coral,
                              foregroundColor: Colors.white,
                              padding: EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: Text(
                              'Delete',
                              style: TextStyle(
                                fontSize: 16,
                                fontFamily: 'Outfit-SemiBold',
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
        ) ??
        false;
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: AppColors.cream,
      extendBodyBehindAppBar: false,
      appBar: _buildAppBar(size),
      body: Stack(
        children: [
          SafeArea(
            child:
                _isLoading
                    ? _buildLoadingState()
                    : _errorMessage != null
                    ? _buildErrorState(size)
                    : plants.isEmpty
                    ? _buildEmptyState(size)
                    : GestureDetector(
                      behavior: HitTestBehavior.translucent,
                      onTap: () => FocusScope.of(context).unfocus(),
                      child: _buildPlantsContent(size),
                    ),
          ),
          if (plants.isNotEmpty) _buildFloatingActionButton(size),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(Size size) {
    return AppBar(
      automaticallyImplyLeading: false,
      backgroundColor: AppColors.darkGreen,
      elevation: 0,
      title: Text(
        'My Plants',
        style: TextStyle(
          color: Colors.white,
          fontSize: 24,
          fontFamily: 'Unbounded-Bold',
        ),
      ),
      bottom: PreferredSize(
        preferredSize: Size.fromHeight(0),
        child: Container(
          height: 3,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppColors.lightGreen.withOpacity(0.6),
                AppColors.mediumGreen.withOpacity(0.3),
                Colors.transparent,
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingState() {
    return AwesomeLoader(message: 'Loading your plants...');
  }

  Widget _buildErrorState(Size size) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(size.width * 0.08),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.red.withOpacity(0.1),
                    blurRadius: 20,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: Icon(
                Icons.error_outline,
                color: AppColors.coral,
                size: 48,
              ),
            ),
            SizedBox(height: 24),
            Text(
              'Oops! Something went wrong',
              style: TextStyle(
                fontSize: 20,
                fontFamily: 'Unbounded-Bold',
                color: AppColors.darkGreen,
              ),
            ),
            SizedBox(height: 12),
            Text(
              'We couldn\'t load your plants right now.',
              style: TextStyle(
                fontSize: 16,
                fontFamily: 'Outfit-Regular',
                color: AppColors.darkGray,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 8),
            Text(
              _errorMessage!,
              style: TextStyle(
                fontSize: 14,
                fontFamily: 'Outfit-Regular',
                color: AppColors.gray,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 32),
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: LinearGradient(
                  colors: [AppColors.coral, AppColors.coral.withOpacity(0.9)],
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.coral.withOpacity(0.3),
                    blurRadius: 12,
                    offset: Offset(0, 6),
                  ),
                ],
              ),
              child: ElevatedButton(
                onPressed: _fetchPlants,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  padding: EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: Text(
                  'Try Again',
                  style: TextStyle(
                    fontSize: 16,
                    fontFamily: 'Outfit-SemiBold',
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(Size size) {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: SingleChildScrollView(
        physics: AlwaysScrollableScrollPhysics(),
        child: Container(
          width: double.infinity,
          child: Stack(
            children: [
              // Subtle decorative floating elements
              Positioned(
                top: size.height * 0.2,
                left: size.width * 0.1,
                child: _buildFloatingDecoration(
                  size * 0.04,
                  AppColors.lightGreen.withOpacity(0.06),
                ),
              ),
              Positioned(
                top: size.height * 0.3,
                right: size.width * 0.15,
                child: _buildFloatingDecoration(
                  size * 0.03,
                  AppColors.mediumGreen.withOpacity(0.05),
                ),
              ),
              Positioned(
                bottom: size.height * 0.3,
                right: size.width * 0.1,
                child: _buildFloatingDecoration(
                  size * 0.025,
                  AppColors.coral.withOpacity(0.05),
                ),
              ),

              // Main content
              Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: size.width * 0.08,
                    vertical: size.height * 0.04,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Simplified plant illustration
                      Container(
                        width: size.width * 0.5,
                        height: size.width * 0.5,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.lightGreen.withOpacity(0.08),
                        ),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            // Main plant container
                            Container(
                              width: size.width * 0.32,
                              height: size.width * 0.32,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.mediumGreen.withOpacity(
                                      0.1,
                                    ),
                                    blurRadius: 20,
                                    spreadRadius: 3,
                                    offset: Offset(0, 6),
                                  ),
                                ],
                              ),
                              child: Container(
                                padding: EdgeInsets.all(size.width * 0.06),
                                child: Container(
                                  color: Colors.white,
                                  child: Image.asset(
                                    'assets/images/plant.png',
                                    fit: BoxFit.contain,
                                  ),
                                ),
                              ),
                            ),
                            // Minimal sparkle effects
                            Positioned(
                              top: size.width * 0.1,
                              right: size.width * 0.1,
                              child: _buildSparkle(6, AppColors.lightGreen),
                            ),
                            Positioned(
                              bottom: size.width * 0.08,
                              left: size.width * 0.08,
                              child: _buildSparkle(4, AppColors.coral),
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: size.height * 0.04),

                      // Simplified title
                      Text(
                        'Your Plant Garden\nAwaits!',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 28,
                          fontFamily: 'Unbounded-Bold',
                          color: AppColors.darkGreen,
                          height: 1.1,
                          letterSpacing: -0.5,
                        ),
                      ),

                      SizedBox(height: size.height * 0.015),

                      // Simplified subtitle
                      Text(
                        'Start building your collection of\nbeautiful plants',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          fontFamily: 'Outfit-Regular',
                          color: AppColors.darkGray.withOpacity(0.8),
                          height: 1.4,
                        ),
                      ),

                      SizedBox(height: size.height * 0.04),

                      // Simplified call-to-action button
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(25),
                          color: AppColors.coral,
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.coral.withOpacity(0.3),
                              blurRadius: 15,
                              offset: Offset(0, 8),
                            ),
                          ],
                        ),
                        child: ElevatedButton.icon(
                          onPressed: () async {
                            final bool? newPlant = await Navigator.of(
                              context,
                            ).push(
                              MaterialPageRoute(
                                builder: (context) => AddNewPlant(),
                              ),
                            );
                            if (newPlant == true) {
                              _fetchPlants();
                            }
                          },
                          icon: Container(
                            padding: EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              Icons.add_rounded,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                          label: Text(
                            'Add Your First Plant',
                            style: TextStyle(
                              fontSize: 18,
                              fontFamily: 'Outfit-SemiBold',
                              color: Colors.white,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            padding: EdgeInsets.symmetric(
                              horizontal: size.width * 0.08,
                              vertical: size.height * 0.018,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(25),
                            ),
                            elevation: 0,
                          ),
                        ),
                      ),

                      SizedBox(height: size.height * 0.02),

                      // Subtle helper text
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: size.width * 0.04,
                          vertical: size.height * 0.008,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.lightGreen.withOpacity(0.06),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.lightbulb_outline_rounded,
                              size: 14,
                              color: AppColors.mediumGreen.withOpacity(0.7),
                            ),
                            SizedBox(width: 6),
                            Text(
                              'Tap the + button anytime to add plants',
                              style: TextStyle(
                                fontSize: 12,
                                fontFamily: 'Outfit-Medium',
                                color: AppColors.mediumGreen.withOpacity(0.8),
                              ),
                            ),
                          ],
                        ),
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

  Widget _buildFloatingDecoration(Size size, Color color) {
    return Container(
      width: size.width,
      height: size.height,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }

  Widget _buildSparkle(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withOpacity(0.6),
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.3),
            blurRadius: size * 0.5,
            spreadRadius: size * 0.1,
          ),
        ],
      ),
    );
  }

  Widget _buildPlantsContent(Size size) {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: RefreshIndicator(
        onRefresh: _fetchPlants,
        color: AppColors.mediumGreen,
        backgroundColor: Colors.white,
        strokeWidth: 3,
        displacement: 40,
        child: CustomScrollView(
          physics: AlwaysScrollableScrollPhysics(),
          slivers: [
            if (plants.length > 3)
              SliverToBoxAdapter(child: _buildSearchSection(size)),
            if (plants.isNotEmpty)
              SliverToBoxAdapter(child: _buildPlantsHeader(size)),
            if (_filteredPlants.isEmpty && _searchController.text.isNotEmpty)
              SliverFillRemaining(child: _buildNoResultsState(size))
            else ...[
              _buildSliverPlantsGrid(size),
              SliverPadding(
                padding: EdgeInsets.only(bottom: size.height * 0.02),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSearchSection(Size size) {
    return Container(
      margin: EdgeInsets.all(size.width * 0.05),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(size.width * 0.04),
        boxShadow: [
          BoxShadow(
            color: AppColors.darkGreen.withOpacity(0.1),
            blurRadius: 20,
            offset: Offset(0, 4),
            spreadRadius: 0,
          ),
        ],
      ),
      child: TextField(
        controller: _searchController,
        style: TextStyle(
          color: Colors.black,
          fontSize: 16,
          fontFamily: 'Outfit-Medium',
        ),
        decoration: InputDecoration(
          hintText: 'Search your plants...',
          hintStyle: TextStyle(
            color: AppColors.gray,
            fontSize: 16,
            fontFamily: 'Outfit-Regular',
          ),
          prefixIcon: Container(
            padding: EdgeInsets.all(12),
            child: Icon(
              Icons.search_rounded,
              color: AppColors.mediumGreen,
              size: 24,
            ),
          ),
          suffixIcon:
              _searchController.text.isNotEmpty
                  ? IconButton(
                    icon: Icon(
                      Icons.clear_rounded,
                      color: AppColors.gray,
                      size: 20,
                    ),
                    onPressed: () {
                      _searchController.clear();
                    },
                  )
                  : null,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(size.width * 0.04),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(size.width * 0.04),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(size.width * 0.04),
            borderSide: BorderSide(color: AppColors.mediumGreen, width: 2),
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: EdgeInsets.symmetric(
            horizontal: size.width * 0.04,
            vertical: size.height * 0.02,
          ),
        ),
      ),
    );
  }

  Widget _buildPlantsHeader(Size size) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: size.width * 0.05,
        vertical: size.height * 0.01,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            _searchController.text.isEmpty
                ? '${plants.length} Plant${plants.length == 1 ? '' : 's'}'
                : '${_filteredPlants.length} of ${plants.length} Plants',
            style: TextStyle(
              fontSize: 16,
              fontFamily: 'Outfit-Medium',
              color: AppColors.darkGray,
            ),
          ),
          if (_searchController.text.isNotEmpty)
            TextButton.icon(
              onPressed: () {
                _searchController.clear();
              },
              icon: Icon(Icons.clear, size: 16, color: AppColors.coral),
              label: Text(
                'Clear',
                style: TextStyle(
                  fontSize: 14,
                  fontFamily: 'Outfit-Medium',
                  color: AppColors.coral,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildNoResultsState(Size size) {
    return SingleChildScrollView(
      physics: AlwaysScrollableScrollPhysics(),
      child: Container(
        height: size.height * 0.6,
        child: Center(
          child: Padding(
            padding: EdgeInsets.all(size.width * 0.08),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.gray.withOpacity(0.1),
                        blurRadius: 20,
                        spreadRadius: 5,
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.search_off_rounded,
                    color: AppColors.gray,
                    size: 48,
                  ),
                ),
                SizedBox(height: 24),
                Text(
                  'No matching plants',
                  style: TextStyle(
                    fontSize: 20,
                    fontFamily: 'Unbounded-Bold',
                    color: AppColors.darkGreen,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 12),
                Text(
                  'Try adjusting your search terms\nor add a new plant',
                  style: TextStyle(
                    fontSize: 14,
                    fontFamily: 'Outfit-Regular',
                    color: AppColors.darkGray,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSliverPlantsGrid(Size size) {
    return SliverPadding(
      padding: EdgeInsets.symmetric(horizontal: size.width * 0.05),
      sliver: SliverGrid(
        delegate: SliverChildBuilderDelegate((context, index) {
          return _buildPlantCard(_filteredPlants[index], index, size);
        }, childCount: _filteredPlants.length),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: size.width * 0.04,
          mainAxisSpacing: size.width * 0.04,
          childAspectRatio: 0.75,
        ),
      ),
    );
  }

  Widget _buildPlantCard(Plant plant, int index, Size size) {
    String plantImageURL =
        plant.imagePath != null && plant.imagePath!.isNotEmpty
            ? apiBaseUrl.replaceAll('/api', '') + plant.imagePath!
            // : 'assets/images/Green Plant Illustration.jpg';
            : 'assets/images/delete-card-illustration.png';

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 25,
            offset: Offset(0, 12),
            spreadRadius: 0,
          ),
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 8,
            offset: Offset(0, 4),
            spreadRadius: 0,
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder:
                    (context) => PlantDetailScreen(
                      plantId: plant.id!,
                      onDelete: (plantId) {
                        _deletePlant(plant);
                      },
                      onUpdate: (updatedPlant) {
                        _fetchPlants();
                      },
                    ),
              ),
            );
          },
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),

            child: Stack(
              children: [
                // Main Image Background with white background
                Positioned.fill(
                  child: Container(
                    color: Colors.white,
                    child: Image.network(
                      plantImageURL,
                      fit: BoxFit.cover,
                      errorBuilder:
                          (context, error, stackTrace) => Container(
                            color: Colors.white,
                            child: Image.asset(
                              'assets/images/delete-card-illustration.png',
                              fit: BoxFit.cover,
                            ),
                          ),
                    ),
                  ),
                ),

                // Gradient overlay for better contrast
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.transparent,
                          Colors.black.withOpacity(0.6),
                        ],
                        stops: [0.0, 0.4, 1.0],
                      ),
                    ),
                  ),
                ),

                // Menu Button (Top Right)
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: PopupMenuButton<String>(
                      icon: Icon(
                        Icons.more_vert_rounded,
                        size: 16,
                        color: Colors.white,
                      ),
                      padding: EdgeInsets.zero,
                      color: Colors.white,
                      elevation: 16,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      offset: Offset(-40, 40),
                      itemBuilder:
                          (context) => [
                            PopupMenuItem<String>(
                              value: 'edit',
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.edit_outlined,
                                    size: 20,
                                    color: AppColors.coral,
                                  ),
                                  SizedBox(width: 12),
                                  Text(
                                    'Edit Plant',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontFamily: 'Outfit-Medium',
                                      color: AppColors.darkGreen,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            PopupMenuItem<String>(
                              value: 'delete',
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.delete_outline_rounded,
                                    size: 20,
                                    color: AppColors.coral,
                                  ),
                                  SizedBox(width: 12),
                                  Text(
                                    'Delete Plant',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontFamily: 'Outfit-Medium',
                                      color: AppColors.darkGreen,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                      onSelected: (value) async {
                        if (value == 'edit') {
                          final bool? didUpdate = await Navigator.of(
                            context,
                          ).push(
                            MaterialPageRoute(
                              builder:
                                  (context) => AddNewPlant(plantId: plant.id),
                            ),
                          );
                          if (didUpdate == true) {
                            _fetchPlants();
                          }
                        } else if (value == 'delete') {
                          _deletePlant(plant);
                        }
                      },
                    ),
                  ),
                ),

                // Bottom Info Container
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: Container(
                    padding: EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.only(
                        bottomLeft: Radius.circular(20),
                        bottomRight: Radius.circular(20),
                      ),
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withOpacity(0.2),
                          Colors.black.withOpacity(0.4),
                        ],
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Plant Name
                        Text(
                          plant.name,
                          overflow: TextOverflow.ellipsis,
                          maxLines: 2,
                          style: TextStyle(
                            fontSize: 22,
                            fontFamily: 'Outfit-Bold',
                            color: Colors.white,
                            height: 1.1,
                            letterSpacing: 0.3,
                            shadows: [
                              Shadow(
                                color: Colors.black.withOpacity(0.9),
                                offset: Offset(0, 2),
                                blurRadius: 6,
                              ),
                              Shadow(
                                color: Colors.black.withOpacity(0.5),
                                offset: Offset(0, 1),
                                blurRadius: 2,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPlantIcon() {
    return Container(
      width: double.infinity,
      height: double.infinity,
      child: Icon(
        Icons.spa_rounded,
        size: 48,
        color: AppColors.mediumGreen.withOpacity(0.6),
      ),
    );
  }

  Widget _buildEnhancedPlantIcon() {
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
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.9),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.mediumGreen.withOpacity(0.2),
                    blurRadius: 8,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Icon(
                Icons.eco_rounded,
                size: 32,
                color: AppColors.mediumGreen,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'No Image',
              style: TextStyle(
                fontSize: 12,
                fontFamily: 'Outfit-Medium',
                color: AppColors.mediumGreen.withOpacity(0.7),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildModernPlantIcon() {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.mediumGreen.withOpacity(0.8),
            AppColors.lightGreen.withOpacity(0.6),
          ],
        ),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white.withOpacity(0.3),
                  width: 2,
                ),
              ),
              child: Icon(
                Icons.local_florist_rounded,
                size: 40,
                color: Colors.white,
              ),
            ),
            SizedBox(height: 12),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.9),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                'No Image',
                style: TextStyle(
                  fontSize: 12,
                  fontFamily: 'Outfit-SemiBold',
                  color: AppColors.darkGreen,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFloatingActionButton(Size size) {
    return Positioned(
      bottom: 20,
      right: 20,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            colors: [
              AppColors.mediumGreen,
              AppColors.mediumGreen.withOpacity(0.9),
            ],
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.mediumGreen.withOpacity(0.3),
              blurRadius: 12,
              offset: Offset(0, 6),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () async {
              final bool? newPlant = await Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (context) => AddNewPlant()));
              if (newPlant == true) {
                _fetchPlants();
              }
            },
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.add_rounded, color: Colors.white, size: 20),
                  SizedBox(width: 8),
                  Text(
                    'Add Plant',
                    style: TextStyle(
                      fontSize: 16,
                      fontFamily: 'Outfit-SemiBold',
                      color: Colors.white,
                      letterSpacing: 0.3,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
