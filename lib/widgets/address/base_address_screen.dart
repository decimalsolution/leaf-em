import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/models/address_form_data.dart';
import 'package:leaf_em/utils/geocoding_service.dart';
import 'package:leaf_em/widgets/address/address_form_widget.dart';
import 'package:leaf_em/widgets/address/address_search_widget.dart';
import 'package:leaf_em/widgets/address/draggable_address_sheet.dart';
import 'package:leaf_em/widgets/custom-button.dart';
import 'package:leaf_em/widgets/map/reusable_map_widget.dart';

enum AddressScreenMode { search, form }

class BaseAddressScreen extends StatefulWidget {
  final AddressFormConfig config;
  final AddressFormData? initialData;
  final Function(AddressFormData) onSubmit;
  final String title;
  final String subtitle;
  final String submitButtonText;
  final bool showBackButton;
  final VoidCallback? onBackPressed;
  final bool startWithLocationSearch;

  const BaseAddressScreen({
    super.key,
    required this.config,
    required this.onSubmit,
    required this.title,
    required this.subtitle,
    this.initialData,
    this.submitButtonText = 'SUBMIT',
    this.showBackButton = false,
    this.onBackPressed,
    this.startWithLocationSearch = false,
  });

  @override
  State<BaseAddressScreen> createState() => _BaseAddressScreenState();
}

class _BaseAddressScreenState extends State<BaseAddressScreen>
    with TickerProviderStateMixin {
  final GeocodingService _geocodingService = GeocodingService();
  final DraggableScrollableController _sheetController =
      DraggableScrollableController();
  // Form state will be managed through widget rebuilding

  // State management
  AddressScreenMode _currentMode = AddressScreenMode.search;
  LatLng _selectedPosition = LatLng(
    37.7749,
    -122.4194,
  ); // Default to San Francisco
  AddressFormData _currentFormData = AddressFormData();
  bool _isLoading = false;
  bool _mapInitialized = false;
  bool _isFetchingCurrentLocation = false;

  // Search controller for location input
  final TextEditingController _searchController = TextEditingController();

  // Continue button state - only enabled when valid address is selected
  bool _hasValidAddressSelected = false;

  // Animation controllers
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();

    _initializeAnimations();
    _initializeData();
    _autoLocateOrLoadData();

    // Listen to search controller changes for continue button state
    _searchController.addListener(_updateContinueButtonState);
  }

  void _initializeAnimations() {
    _fadeController = AnimationController(
      duration: Duration(milliseconds: 800),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut),
    );

    _fadeController.forward();
  }

  void _initializeData() {
    if (widget.initialData != null) {
      _currentFormData = widget.initialData!;
      if (_currentFormData.coordinates != null) {
        _selectedPosition = _currentFormData.coordinates!;
      }
      // Initialize search controller with existing address
      if (_currentFormData.fullAddress != null) {
        _searchController.text = _currentFormData.fullAddress!;
        _hasValidAddressSelected = true;
      }
      if (!widget.startWithLocationSearch) {
        _currentMode = AddressScreenMode.form;
      }
    } else if (widget.startWithLocationSearch) {
      _currentMode = AddressScreenMode.search;
    } else {
      _currentMode = AddressScreenMode.form;
    }
  }

  Future<void> _autoLocateOrLoadData() async {
    if (widget.initialData?.coordinates != null) {
      setState(() {
        _selectedPosition = widget.initialData!.coordinates!;
        _mapInitialized = true;
      });
      return;
    }

    setState(() {
      _isFetchingCurrentLocation = true;
    });

    try {
      final position = await _geocodingService.getCurrentLocation();
      if (position != null && mounted) {
        setState(() {
          _selectedPosition = position;
          _mapInitialized = true;
          _isFetchingCurrentLocation = false;
        });

        if (_currentMode == AddressScreenMode.form) {
          await _updateFormFromLocation(position);
        } else if (_currentMode == AddressScreenMode.search) {
          // Also populate search field when in search mode
          await _updateSearchFromMapSelection(position);
        }
      }
    } catch (e) {
      setState(() {
        _mapInitialized = true;
        _isFetchingCurrentLocation = false;
      });
    }
  }

  Future<void> _updateFormFromLocation(LatLng position) async {
    try {
      final addressData = await _geocodingService.reverseGeocode(position);
      setState(() {
        _currentFormData = _currentFormData.copyWith(
          fullAddress: addressData.fullAddress,
          street1: addressData.street1,
          street2: addressData.street2,
          city: addressData.city,
          state: addressData.state,
          zipCode: addressData.zipCode,
          coordinates: position,
        );
      });

      // Form will be updated through widget rebuilding
    } catch (e) {
      print('Error updating form from location: $e');
    }
  }

  void _onLocationSelected(LatLng position, [AddressFormData? addressData]) {
    setState(() {
      _selectedPosition = position;
      if (addressData != null) {
        _currentFormData = _currentFormData.copyWith(
          fullAddress: addressData.fullAddress,
          street1: addressData.street1,
          street2: addressData.street2,
          city: addressData.city,
          state: addressData.state,
          zipCode: addressData.zipCode,
          coordinates: position,
        );

        // Update search controller if we have address data
        if (_currentMode == AddressScreenMode.search &&
            addressData.fullAddress != null) {
          _searchController.text = addressData.fullAddress!;
          _hasValidAddressSelected = true;
        }
      } else {
        _currentFormData = _currentFormData.copyWith(coordinates: position);
      }
    });

    // Handle async operations outside setState
    if (addressData == null && _currentMode == AddressScreenMode.search) {
      // If we're in search mode and tapped the map (no addressData), reverse geocode
      _updateSearchFromMapSelection(position);
    }

    if (_currentMode == AddressScreenMode.form && addressData != null) {
      // Form will be updated through widget rebuilding with new _currentFormData
    }
  }

  Future<void> _updateSearchFromMapSelection(LatLng position) async {
    try {
      final addressData = await _geocodingService.reverseGeocode(position);
      if (mounted && addressData.fullAddress != null) {
        setState(() {
          _searchController.text = addressData.fullAddress!;
          _currentFormData = _currentFormData.copyWith(
            fullAddress: addressData.fullAddress,
            street1: addressData.street1,
            street2: addressData.street2,
            city: addressData.city,
            state: addressData.state,
            zipCode: addressData.zipCode,
            coordinates: position,
          );
          // Update continue button state since search field now has text
          _hasValidAddressSelected = true;
        });
      }
    } catch (e) {
      print('Error updating search from map selection: $e');
    }
  }

  void _goToFormMode() {
    setState(() {
      _currentMode = AddressScreenMode.form;
    });
    _updateFormFromLocation(_selectedPosition);
  }

  void _goToSearchMode() {
    setState(() {
      _currentMode = AddressScreenMode.search;
      // Update search controller with current address if available
      if (_currentFormData.fullAddress != null) {
        _searchController.text = _currentFormData.fullAddress!;
        _hasValidAddressSelected = true;
      } else {
        _hasValidAddressSelected = false;
      }
    });
  }

  void _onFormSubmit(AddressFormData formData) {
    final completeData = formData.copyWith(coordinates: _selectedPosition);
    widget.onSubmit(completeData);
  }

  void _updateContinueButtonState() {
    // Button should only be enabled when user types AND we don't have a valid selection
    // This method is called when user types, which invalidates any previous valid selection
    if (_hasValidAddressSelected) {
      setState(() {
        _hasValidAddressSelected = false;
      });
    }
  }

  Widget _buildLoadingState() {
    return Center(
      child: Container(
        padding: EdgeInsets.all(40),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: AppColors.mediumGreen.withOpacity(0.2),
              blurRadius: 20,
              spreadRadius: 5,
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.mediumGreen),
              strokeWidth: 3,
            ),
            SizedBox(height: 20),
            Text(
              _isFetchingCurrentLocation
                  ? 'Getting your current location...'
                  : 'Loading location...',
              style: TextStyle(
                fontSize: 16,
                fontFamily: 'Outfit-Medium',
                color: AppColors.darkGreen,
              ),
            ),
            if (_isFetchingCurrentLocation) ...[
              SizedBox(height: 10),
              Text(
                'Please make sure location services are enabled',
                style: TextStyle(
                  fontSize: 12,
                  fontFamily: 'Outfit-Regular',
                  color: AppColors.darkGreen.withOpacity(0.7),
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildMapBackground() {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).size.height * 0.27,
      ),
      child: ReusableMapWidget(
        initialPosition: _selectedPosition,
        showRadius: widget.config.showRadiusSlider,
        radius: _currentFormData.radius ?? 5.0,
        markerTitle: _currentFormData.addressName ?? 'Selected Location',
        markerSnippet:
            _currentMode == AddressScreenMode.search
                ? (_currentFormData.fullAddress ?? 'Tap to select location')
                : (_currentFormData.fullAddress ?? 'Selected location'),
        onLocationSelected:
            _currentMode == AddressScreenMode.search
                ? (position) => _onLocationSelected(position)
                : (_) {}, // Disable map tapping in form mode
        isLoading: _isLoading,
        scrollGesturesEnabled: _currentMode == AddressScreenMode.search,
        showCurrentLocationButton: _currentMode == AddressScreenMode.search,
        allowLocationChange: _currentMode == AddressScreenMode.search,
      ),
    );
  }

  Widget _buildBackButton() {
    // Show back button when:
    // 1. Explicitly requested via widget.showBackButton (original behavior)
    // 2. In form mode to allow going back to search
    final shouldShowBack =
        widget.showBackButton || _currentMode == AddressScreenMode.form;

    if (!shouldShowBack) return SizedBox.shrink();

    // Determine what happens when back is pressed
    VoidCallback? onBackPressed;
    if (widget.showBackButton) {
      // Original behavior: use provided callback or pop
      onBackPressed = widget.onBackPressed ?? () => Navigator.pop(context);
    } else if (_currentMode == AddressScreenMode.form) {
      // New behavior: go back to search mode
      onBackPressed = _goToSearchMode;
    }

    return Positioned(
      top: 20,
      left: 20,
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          shape: CircleBorder(),
          child: InkWell(
            customBorder: CircleBorder(),
            onTap: onBackPressed,
            child: Icon(Icons.arrow_back, color: AppColors.darkGreen, size: 22),
          ),
        ),
      ),
    );
  }

  Widget _buildSearchModeContent() {
    final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;
    final screenHeight = MediaQuery.of(context).size.height;
    final appBarHeight =
        140.0; // Height from PreferredSize in address-in-cp.dart

    // Calculate safe positioning to avoid hiding behind app bar
    final maxBottomPosition = screenHeight - appBarHeight - 100; // 100px buffer
    final bottomPosition =
        keyboardHeight > 0
            ? (keyboardHeight > maxBottomPosition ? 20.0 : keyboardHeight + 20)
            : 0.0;

    return Positioned(
      bottom: bottomPosition,
      left: 0,
      right: 0,
      top:
          keyboardHeight > 0
              ? appBarHeight + 20
              : null, // Ensure we don't go behind app bar
      child: Container(
        constraints: BoxConstraints(
          maxHeight:
              screenHeight -
              appBarHeight -
              40, // Max height considering app bar
        ),
        child: SingleChildScrollView(
          physics: ClampingScrollPhysics(),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AddressSearchWidget(
                controller: _searchController,
                onLocationSelected: (position, addressData) {
                  _onLocationSelected(position, addressData);
                },
                title: widget.title,
                subtitle: widget.subtitle,
              ),
              // Continue button positioned directly below the search widget
              if (widget.startWithLocationSearch)
                Container(
                  width: double.infinity,
                  margin: EdgeInsets.fromLTRB(24, 16, 24, 24),
                  child: CustomButton(
                    text: 'CONTINUE',
                    onPressed: _hasValidAddressSelected ? _goToFormMode : null,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFormModeContent() {
    return DraggableAddressSheet(
      controller: _sheetController,
      title: widget.title,
      subtitle: widget.subtitle,
      icon: widget.config.showRadiusSlider ? Icons.location_on : Icons.home,
      initialChildSize: 0.95, // Start at maximum size for form mode
      minChildSize: 0.75, // Don't allow it to go too small
      maxChildSize: 0.95,
      snapSizes: [0.75, 0.85, 0.95], // Valid snap sizes within min/max range
      child: Column(
        children: [
          AddressFormWidget(
            config: widget.config,
            initialData: _currentFormData,
            onFormSubmit: _onFormSubmit,
            isLoading: _isLoading,
            submitButtonText: widget.submitButtonText,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      resizeToAvoidBottomInset: false,
      body: SafeArea(
        child: Stack(
          children: [
            if (!_mapInitialized || _isFetchingCurrentLocation)
              _buildLoadingState()
            else
              FadeTransition(
                opacity: _fadeAnimation,
                child: Stack(
                  children: [
                    _buildMapBackground(),
                    _buildBackButton(),

                    if (_currentMode == AddressScreenMode.search)
                      _buildSearchModeContent()
                    else
                      _buildFormModeContent(),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _searchController.dispose();
    _geocodingService.dispose();
    super.dispose();
  }
}
