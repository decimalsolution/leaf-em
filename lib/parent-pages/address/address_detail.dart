import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/parent-pages/address/add-address.dart';
import 'package:leaf_em/services/address_service.dart';
import 'package:leaf_em/models/address.dart';

class AddressDetail extends StatefulWidget {
  final Address address;

  const AddressDetail({super.key, required this.address});

  @override
  State<AddressDetail> createState() => _AddressDetailState();
}

class _AddressDetailState extends State<AddressDetail>
    with TickerProviderStateMixin {
  late AnimationController _fadeAnimationController;
  late Animation<double> _fadeAnimation;
  final AddressService _addressService = AddressService();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _fadeAnimationController = AnimationController(
      duration: Duration(milliseconds: 600),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _fadeAnimationController,
        curve: Curves.easeOutCubic,
      ),
    );
    _fadeAnimationController.forward();
  }

  @override
  void dispose() {
    _fadeAnimationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: AppColors.cream,
      extendBodyBehindAppBar: false,
      appBar: _buildAppBar(screenWidth),
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: SingleChildScrollView(
            padding: EdgeInsets.all(screenWidth * 0.05),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeaderCard(screenWidth, screenHeight),
                SizedBox(height: screenHeight * 0.025),
                _buildAddressDetailsCard(screenWidth, screenHeight),
                SizedBox(height: screenHeight * 0.025),
                _buildLocationInfoCard(screenWidth, screenHeight),
                SizedBox(height: screenHeight * 0.025),
                _buildActionButtons(screenWidth, screenHeight),
              ],
            ),
          ),
        ),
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
        'Address Details',
        style: TextStyle(
          color: Colors.white,
          fontSize: 22,
          fontFamily: 'Unbounded-Bold',
        ),
      ),
      actions: [
        IconButton(
          icon: Container(
            padding: EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(Icons.edit_outlined, color: Colors.white, size: 20),
          ),
          onPressed: () => _navigateToEdit(),
        ),
        SizedBox(width: 8),
      ],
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

  Widget _buildHeaderCard(double screenWidth, double screenHeight) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.lightGreen.withOpacity(0.3),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.darkGreen.withOpacity(0.08),
            blurRadius: 20,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          // Top colored section
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppColors.mediumGreen, AppColors.lightGreen],
              ),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.home_rounded,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
                SizedBox(width: 14),
                Expanded(
                  child: Text(
                    'Address Information',
                    style: TextStyle(
                      fontSize: 16,
                      fontFamily: 'Outfit-SemiBold',
                      color: Colors.white,
                      letterSpacing: 0.2,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // White content section
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 4,
                      height: 40,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [AppColors.mediumGreen, AppColors.lightGreen],
                        ),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Address Name',
                            style: TextStyle(
                              fontSize: 12,
                              fontFamily: 'Outfit-Medium',
                              color: AppColors.gray,
                              letterSpacing: 0.3,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            widget.address.addressName,
                            style: TextStyle(
                              fontSize: 20,
                              fontFamily: 'Unbounded-Bold',
                              color: AppColors.darkGreen,
                              letterSpacing: -0.3,
                              height: 1.2,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAddressDetailsCard(double screenWidth, double screenHeight) {
    final fullAddress = widget.address.address ?? '';

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20),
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
                  color: AppColors.lightGreen.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.location_on_outlined,
                  color: AppColors.mediumGreen,
                  size: 20,
                ),
              ),
              SizedBox(width: 12),
              Text(
                'Location Details',
                style: TextStyle(
                  fontSize: 18,
                  fontFamily: 'Outfit-SemiBold',
                  color: AppColors.darkGreen,
                ),
              ),
            ],
          ),
          SizedBox(height: 20),
          if (fullAddress.isNotEmpty) ...[
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.lightGreen.withOpacity(0.05),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.lightGreen.withOpacity(0.1),
                  width: 1,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Full Address',
                    style: TextStyle(
                      fontSize: 12,
                      fontFamily: 'Outfit-Medium',
                      color: AppColors.gray,
                      letterSpacing: 0.3,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    fullAddress,
                    style: TextStyle(
                      fontSize: 16,
                      fontFamily: 'Outfit-Regular',
                      color: AppColors.darkGreen,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ] else ...[
            Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.neutralBeige.withOpacity(0.3),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: AppColors.gray, size: 20),
                  SizedBox(width: 12),
                  Text(
                    'No detailed address information available',
                    style: TextStyle(
                      fontSize: 14,
                      fontFamily: 'Outfit-Regular',
                      color: AppColors.gray,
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

  Widget _buildLocationInfoCard(double screenWidth, double screenHeight) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20),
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
                  color: AppColors.coral.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.info_outlined,
                  color: AppColors.coral,
                  size: 20,
                ),
              ),
              SizedBox(width: 12),
              Text(
                'Address Information',
                style: TextStyle(
                  fontSize: 18,
                  fontFamily: 'Outfit-SemiBold',
                  color: AppColors.darkGreen,
                ),
              ),
            ],
          ),
          SizedBox(height: 20),
          if (widget.address.city != null || widget.address.state != null)
            _buildDetailRow(
              'City & State',
              '${widget.address.city ?? ''} ${widget.address.state ?? ''}'
                  .trim(),
            ),
          if (widget.address.postalCode != null &&
              widget.address.postalCode!.isNotEmpty)
            _buildDetailRow('Postal Code', widget.address.postalCode!),
          if (widget.address.country != null &&
              widget.address.country!.isNotEmpty)
            _buildDetailRow('Country', widget.address.country!),
          if (widget.address.appartmentNo != null &&
              widget.address.appartmentNo!.isNotEmpty)
            _buildDetailRow('Apartment/Unit', widget.address.appartmentNo!),
          _buildDetailRow('Address Type', widget.address.label),
          _buildDetailRow(
            'Primary Address',
            widget.address.isPrimary ? 'Yes' : 'No',
          ),
          if (widget.address.specialInstructions != null &&
              widget.address.specialInstructions!.isNotEmpty)
            _buildDetailRow(
              'Special Instructions',
              widget.address.specialInstructions!,
            ),
          Container(
            margin: EdgeInsets.only(top: 12),
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.mediumGreen.withOpacity(0.05),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppColors.mediumGreen.withOpacity(0.1),
                width: 1,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.info_outline,
                  color: AppColors.mediumGreen,
                  size: 16,
                ),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'This address can be used for plant care appointments and delivery services.',
                    style: TextStyle(
                      fontSize: 13,
                      fontFamily: 'Outfit-Regular',
                      color: AppColors.mediumGreen,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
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
                fontSize: 14,
                fontFamily: 'Outfit-Medium',
                color: AppColors.gray,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 14,
                fontFamily: 'Outfit-Regular',
                color: AppColors.darkGreen,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(double screenWidth, double screenHeight) {
    return Row(
      children: [
        // Edit Button
        Expanded(
          child: SizedBox(
            height: 48,
            child: ElevatedButton.icon(
              onPressed: () => _navigateToEdit(),
              icon: Icon(Icons.edit_outlined, color: Colors.white, size: 18),
              label: Text(
                'Edit',
                style: TextStyle(
                  fontSize: 16,
                  fontFamily: 'Outfit-SemiBold',
                  color: Colors.white,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryButton,
                foregroundColor: Colors.white,
                elevation: 2,
                shadowColor: AppColors.primaryButton.withOpacity(0.3),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ),

        SizedBox(width: 16),

        // Delete Button
        Expanded(
          child: SizedBox(
            height: 48,
            child: OutlinedButton.icon(
              onPressed: () => _handleDelete(),
              icon: Icon(
                Icons.delete_outline_rounded,
                color: AppColors.coral,
                size: 18,
              ),
              label: Text(
                'Delete',
                style: TextStyle(
                  fontSize: 16,
                  fontFamily: 'Outfit-SemiBold',
                  color: AppColors.coral,
                ),
              ),
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: AppColors.coral, width: 1.5),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _navigateToEdit() async {
    final result = await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => AddAddressScreen(addressId: widget.address.id),
      ),
    );
    if (result == true) {
      Navigator.pop(context, true); // Return to list and refresh
    }
  }

  void _handleDelete() async {
    final confirm = await _showDeleteConfirmationDialog();
    if (confirm == true) {
      setState(() {
        _isLoading = true;
      });
      try {
        await _addressService.deleteAddress(widget.address.id);
        Navigator.pop(context, true); // Return to list and refresh
      } catch (e) {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to delete address: ${e.toString()}'),
            backgroundColor: AppColors.coral,
          ),
        );
      }
    }
  }

  Future<bool?> _showDeleteConfirmationDialog() {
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
                        text: '"${widget.address.addressName}"',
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
}
