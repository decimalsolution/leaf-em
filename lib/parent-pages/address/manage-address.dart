import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/parent-pages/address/add-address.dart';
import 'package:leaf_em/widgets/custom-button.dart';
import 'package:leaf_em/services/address_service.dart';
import 'package:leaf_em/models/address.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:leaf_em/bloc/user/user_bloc.dart';
import 'package:leaf_em/bloc/user/user_state.dart';

class ManageAddress extends StatefulWidget {
  const ManageAddress({super.key});

  @override
  State<ManageAddress> createState() => _ManageAddressState();
}

class _ManageAddressState extends State<ManageAddress>
    with TickerProviderStateMixin {
  List<Address> addresses = [];
  List<Address> filteredAddresses = [];
  bool isLoading = true;
  String? error;
  final TextEditingController _searchController = TextEditingController();
  late AnimationController _fadeAnimationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _fadeAnimationController = AnimationController(
      duration: Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _fadeAnimationController,
        curve: Curves.easeOutCubic,
      ),
    );
    _searchController.addListener(_filterAddresses);
    _fetchAddresses();
  }

  @override
  void dispose() {
    _fadeAnimationController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _filterAddresses() {
    final query = _searchController.text.toLowerCase().trim();
    setState(() {
      if (query.isEmpty) {
        filteredAddresses = List.from(addresses);
      } else {
        filteredAddresses =
            addresses.where((address) {
              final name = address.addressName.toLowerCase();
              final addr = (address.address ?? '').toLowerCase();
              return name.contains(query) || addr.contains(query);
            }).toList();
      }
    });
  }

  Future<void> _fetchAddresses() async {
    setState(() {
      isLoading = true;
      error = null;
    });
    try {
      final userState = context.read<UserBloc>().state;
      if (userState is! UserLoaded) {
        setState(() {
          error = 'User not loaded';
          isLoading = false;
        });
        return;
      }
      final fetched = await AddressService().fetchAddresses();
      setState(() {
        addresses =
            fetched.where((a) => a.userId == userState.user.id).toList();
        filteredAddresses = List.from(addresses);
        isLoading = false;
      });
      _fadeAnimationController.forward();
    } catch (e) {
      setState(() {
        error = e.toString();
        isLoading = false;
      });
    }
  }

  Future<void> _goToAddAddress({int? editIndex}) async {
    print('editIndex: $editIndex');
    print(
      'addresses[editIndex].id: ${editIndex != null ? addresses[editIndex].id : null}',
    );
    final result = await Navigator.of(context).push(
      MaterialPageRoute(
        builder:
            (context) => AddAddressScreen(
              addressId: editIndex != null ? addresses[editIndex].id : null,
            ),
      ),
    );

    if (result != null && result is Map) {
      // Refresh the addresses list from the server after add/edit
      _fetchAddresses();
    }
  }

  void _deleteAddress(int index) async {
    final addressToDelete = addresses[index];
    final confirm = await _showDeleteConfirmationDialog(
      addressToDelete,
      MediaQuery.of(context).size.width,
      MediaQuery.of(context).size.height,
    );

    if (confirm == true) {
      // Show loading dialog
      showDialog(
        context: context,
        barrierDismissible: false,
        builder:
            (context) => AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(
                      AppColors.mediumGreen,
                    ),
                  ),
                  SizedBox(height: 16),
                  Text(
                    'Deleting address...',
                    style: TextStyle(
                      fontSize: 16,
                      fontFamily: 'Outfit-Medium',
                      color: AppColors.darkGray,
                    ),
                  ),
                ],
              ),
            ),
      );

      try {
        // Call backend delete service
        await AddressService().deleteAddress(addressToDelete.id);

        // Close loading dialog
        Navigator.pop(context);

        // Update local state after successful deletion
        setState(() {
          addresses.removeAt(index);
          filteredAddresses = List.from(addresses);
        });

        // Show success message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Icon(Icons.check_circle, color: Colors.white),
                SizedBox(width: 8),
                Text(
                  'Address deleted successfully',
                  style: TextStyle(
                    fontFamily: 'Outfit-Medium',
                    color: Colors.white,
                  ),
                ),
              ],
            ),
            backgroundColor: AppColors.mediumGreen,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            duration: Duration(seconds: 3),
          ),
        );
      } catch (e) {
        // Close loading dialog
        Navigator.pop(context);

        // Show error dialog
        _showErrorDialog(
          'Delete Failed',
          'Failed to delete address: ${e.toString().replaceAll('Exception: ', '')}',
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final double screenHeight = MediaQuery.of(context).size.height;
    final double screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: AppColors.cream,
      extendBodyBehindAppBar: false,
      appBar: _buildAppBar(screenWidth),
      body:
          isLoading
              ? _buildLoadingState()
              : error != null
              ? _buildErrorState(screenWidth, screenHeight)
              : addresses.isEmpty
              ? GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTap: () => FocusScope.of(context).unfocus(),
                child: _buildEmptyState(screenWidth, screenHeight),
              )
              : GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTap: () => FocusScope.of(context).unfocus(),
                child: _buildAddressesList(screenWidth, screenHeight),
              ),
    );
  }

  PreferredSizeWidget _buildAppBar(double screenWidth) {
    return AppBar(
      automaticallyImplyLeading: false,
      titleSpacing: screenWidth * -0.03,
      elevation: 0,
      backgroundColor: AppColors.darkGreen,
      leading: IconButton(
        icon: Icon(
          Icons.arrow_back_ios,
          size: screenWidth * 0.04,
          color: Colors.white,
        ),
        onPressed: () => Navigator.pop(context),
      ),
      title: Text(
        'Manage Address',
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
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.mediumGreen.withOpacity(0.2),
                  blurRadius: 20,
                  spreadRadius: 5,
                ),
              ],
            ),
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.mediumGreen),
              strokeWidth: 3,
            ),
          ),
          SizedBox(height: 24),
          Text(
            'Loading your addresses...',
            style: TextStyle(
              fontSize: 16,
              fontFamily: 'Outfit-Medium',
              color: AppColors.darkGray,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(double screenWidth, double screenHeight) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(screenWidth * 0.08),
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
              'We couldn\'t load your addresses right now.',
              style: TextStyle(
                fontSize: 16,
                fontFamily: 'Outfit-Regular',
                color: AppColors.darkGray,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 8),
            Text(
              error!,
              style: TextStyle(
                fontSize: 14,
                fontFamily: 'Outfit-Regular',
                color: AppColors.gray,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 32),
            CustomButton(text: 'Try Again', onPressed: _fetchAddresses),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(double screenWidth, double screenHeight) {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(
          horizontal: screenWidth * 0.08,
          vertical: screenHeight * 0.08,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Modern illustration container
            Container(
              width: screenWidth * 0.45,
              height: screenWidth * 0.45,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppColors.lightGreen.withOpacity(0.15),
                    AppColors.lightGreen.withOpacity(0.05),
                    Colors.transparent,
                  ],
                ),
              ),
              child: Center(
                child: Container(
                  padding: EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.mediumGreen.withOpacity(0.1),
                        blurRadius: 20,
                        spreadRadius: 5,
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.location_on_outlined,
                    color: AppColors.mediumGreen,
                    size: 48,
                  ),
                ),
              ),
            ),
            SizedBox(height: screenHeight * 0.04),
            Text(
              "No Addresses Yet",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 24,
                fontFamily: 'Unbounded-Bold',
                color: AppColors.darkGreen,
                height: 1.2,
              ),
            ),
            SizedBox(height: screenHeight * 0.015),
            Text(
              "Add your home or preferred locations\nto get started",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                fontFamily: 'Outfit-Regular',
                color: AppColors.darkGray,
                height: 1.5,
              ),
            ),
            SizedBox(height: screenHeight * 0.05),
            // Modern CTA button
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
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
              child: ElevatedButton.icon(
                onPressed: () => _goToAddAddress(),
                icon: Icon(
                  Icons.add_location_outlined,
                  color: Colors.white,
                  size: 20,
                ),
                label: Text(
                  'Add Address',
                  style: TextStyle(
                    fontSize: 16,
                    fontFamily: 'Outfit-SemiBold',
                    color: Colors.white,
                    letterSpacing: 0.3,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  foregroundColor: Colors.white,
                  shadowColor: Colors.transparent,
                  padding: EdgeInsets.symmetric(horizontal: 28, vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  elevation: 0,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAddressesList(double screenWidth, double screenHeight) {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: Column(
        children: [
          // Search Section
          _buildSearchSection(screenWidth, screenHeight),

          // Addresses Count
          if (addresses.isNotEmpty)
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: screenWidth * 0.05,
                vertical: screenHeight * 0.01,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _searchController.text.isEmpty
                        ? '${addresses.length} Address${addresses.length == 1 ? '' : 'es'}'
                        : '${filteredAddresses.length} of ${addresses.length} Addresses',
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
            ),

          // Addresses List
          Expanded(
            child:
                filteredAddresses.isEmpty
                    ? _buildNoResultsState(screenWidth, screenHeight)
                    : ListView.builder(
                      padding: EdgeInsets.symmetric(
                        horizontal: screenWidth * 0.05,
                        vertical: screenHeight * 0.01,
                      ),
                      itemCount: filteredAddresses.length,
                      itemBuilder: (context, index) {
                        return _buildAddressCard(
                          filteredAddresses[index],
                          addresses.indexOf(filteredAddresses[index]),
                          screenWidth,
                          screenHeight,
                        );
                      },
                    ),
          ),

          // Add New Button
          _buildAddNewButton(screenWidth, screenHeight),
        ],
      ),
    );
  }

  Widget _buildSearchSection(double screenWidth, double screenHeight) {
    return Container(
      margin: EdgeInsets.all(screenWidth * 0.05),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(screenWidth * 0.04),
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
          hintText: 'Search addresses...',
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
            borderRadius: BorderRadius.circular(screenWidth * 0.04),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(screenWidth * 0.04),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(screenWidth * 0.04),
            borderSide: BorderSide(color: AppColors.mediumGreen, width: 2),
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: EdgeInsets.symmetric(
            horizontal: screenWidth * 0.04,
            vertical: screenHeight * 0.02,
          ),
        ),
      ),
    );
  }

  Widget _buildAddressCard(
    Address address,
    int index,
    double screenWidth,
    double screenHeight,
  ) {
    return Container(
      margin: EdgeInsets.only(bottom: screenHeight * 0.015),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.lightGreen.withOpacity(0.2),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.darkGreen.withOpacity(0.06),
            blurRadius: 12,
            offset: Offset(0, 3),
            spreadRadius: 0,
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () {},
          child: Padding(
            padding: EdgeInsets.all(20),
            child: Row(
              children: [
                // Modern Location Icon
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        AppColors.mediumGreen.withOpacity(0.15),
                        AppColors.lightGreen.withOpacity(0.1),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(
                    Icons.location_on_rounded,
                    color: AppColors.mediumGreen,
                    size: 24,
                  ),
                ),

                SizedBox(width: 16),

                // Address Details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Address Name
                      Text(
                        address.addressName,
                        style: TextStyle(
                          fontSize: 18,
                          fontFamily: 'Outfit-SemiBold',
                          color: AppColors.darkGreen,
                          letterSpacing: -0.3,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),

                      SizedBox(height: 4),

                      // Address
                      Text(
                        address.address ?? '',
                        style: TextStyle(
                          fontSize: 14,
                          fontFamily: 'Outfit-Regular',
                          color: AppColors.darkGray,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),

                // Action Menu
                _buildActionMenu(address, index, screenWidth, screenHeight),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActionMenu(
    Address address,
    int index,
    double screenWidth,
    double screenHeight,
  ) {
    return PopupMenuButton<String>(
      onSelected: (value) async {
        if (value == 'edit') {
          _goToAddAddress(editIndex: index);
        } else if (value == 'delete') {
          _deleteAddress(index);
        }
      },
      color: Colors.white,
      surfaceTintColor: Colors.white,
      elevation: 8,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      offset: Offset(-40, 10),
      itemBuilder:
          (context) => [
            PopupMenuItem(
              value: 'edit',
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.mediumGreen.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      Icons.edit_outlined,
                      color: AppColors.mediumGreen,
                      size: 16,
                    ),
                  ),
                  SizedBox(width: 12),
                  Text(
                    'Edit',
                    style: TextStyle(
                      fontSize: 15,
                      fontFamily: 'Outfit-Medium',
                      color: AppColors.darkGreen,
                    ),
                  ),
                ],
              ),
            ),
            PopupMenuItem(
              value: 'delete',
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.coral.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      Icons.delete_outline_rounded,
                      color: AppColors.coral,
                      size: 16,
                    ),
                  ),
                  SizedBox(width: 12),
                  Text(
                    'Delete',
                    style: TextStyle(
                      fontSize: 15,
                      fontFamily: 'Outfit-Medium',
                      color: AppColors.coral,
                    ),
                  ),
                ],
              ),
            ),
          ],
      icon: Container(
        padding: EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: AppColors.lightGreen.withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(
          Icons.more_vert_rounded,
          color: AppColors.darkGreen,
          size: 18,
        ),
      ),
    );
  }

  Widget _buildNoResultsState(double screenWidth, double screenHeight) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(screenWidth * 0.08),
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
              'No matching addresses',
              style: TextStyle(
                fontSize: 20,
                fontFamily: 'Unbounded-Bold',
                color: AppColors.darkGreen,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 12),
            Text(
              'Try adjusting your search terms\nor add a new address',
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
    );
  }

  Widget _buildAddNewButton(double screenWidth, double screenHeight) {
    return Container(
      padding: EdgeInsets.only(
        left: screenWidth * 0.05,
        right: screenWidth * 0.05,
        top: screenHeight * 0.02,
        bottom: MediaQuery.of(context).padding.bottom + screenHeight * 0.02,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(
            color: AppColors.lightGreen.withOpacity(0.2),
            width: 1,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.darkGreen.withOpacity(0.08),
            blurRadius: 16,
            offset: Offset(0, -2),
            spreadRadius: 0,
          ),
        ],
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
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
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: ElevatedButton.icon(
          onPressed: () => _goToAddAddress(),
          icon: Icon(
            Icons.add_location_outlined,
            color: Colors.white,
            size: 20,
          ),
          label: Text(
            'Add New Address',
            style: TextStyle(
              fontSize: 16,
              fontFamily: 'Outfit-SemiBold',
              color: Colors.white,
              letterSpacing: 0.3,
            ),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            foregroundColor: Colors.white,
            shadowColor: Colors.transparent,
            padding: EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            elevation: 0,
            minimumSize: Size(double.infinity, 52),
          ),
        ),
      ),
    );
  }

  Future<bool?> _showDeleteConfirmationDialog(
    Address address,
    double screenWidth,
    double screenHeight,
  ) {
    return showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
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
                    Icons.delete_rounded,
                    color: AppColors.coral,
                    size: 32,
                  ),
                ),
                SizedBox(height: 20),
                Text(
                  'Delete Address',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.darkGreen,
                    fontFamily: 'Unbounded-Bold',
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
                        text: '"${address.addressName}"',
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
    );
  }

  void _showErrorDialog(String title, String message) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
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
                    Icons.error_outline,
                    color: AppColors.coral,
                    size: 32,
                  ),
                ),
                SizedBox(height: 20),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 20,
                    fontFamily: 'Unbounded-Bold',
                    color: AppColors.darkGreen,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 16),
                Text(
                  message,
                  style: TextStyle(
                    fontSize: 16,
                    fontFamily: 'Outfit-Regular',
                    color: AppColors.darkGray,
                    height: 1.4,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.coral,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    'OK',
                    style: TextStyle(
                      fontSize: 16,
                      fontFamily: 'Outfit-SemiBold',
                    ),
                  ),
                ),
              ],
            ),
          ),
    );
  }
}
