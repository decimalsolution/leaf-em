import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/utils/geocoding_service.dart';

class ReusableMapWidget extends StatefulWidget {
  final LatLng initialPosition;
  final bool showRadius;
  final double radius; // in miles
  final String markerTitle;
  final String markerSnippet;
  final Function(LatLng) onLocationSelected;
  final Function(GoogleMapController)? onMapCreated;
  final bool scrollGesturesEnabled;
  final bool showCurrentLocationButton;
  final bool isLoading;
  final bool allowLocationChange;

  const ReusableMapWidget({
    super.key,
    required this.initialPosition,
    required this.onLocationSelected,
    this.showRadius = false,
    this.radius = 5.0,
    this.markerTitle = 'Selected Location',
    this.markerSnippet = 'Tap to select location',
    this.onMapCreated,
    this.scrollGesturesEnabled = true,
    this.showCurrentLocationButton = true,
    this.isLoading = false,
    this.allowLocationChange = true,
  });

  @override
  State<ReusableMapWidget> createState() => _ReusableMapWidgetState();
}

class _ReusableMapWidgetState extends State<ReusableMapWidget> {
  GoogleMapController? _mapController;
  LatLng? _currentPosition;
  bool _isLocating = false;
  final GeocodingService _geocodingService = GeocodingService();

  // Cache for markers and circles to avoid recreation
  Set<Marker>? _cachedMarkers;
  Set<Circle>? _cachedCircles;

  @override
  void initState() {
    super.initState();
    _currentPosition = widget.initialPosition;
  }

  @override
  void didUpdateWidget(ReusableMapWidget oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Clear cache if significant properties changed
    if (oldWidget.markerTitle != widget.markerTitle ||
        oldWidget.markerSnippet != widget.markerSnippet ||
        oldWidget.allowLocationChange != widget.allowLocationChange ||
        oldWidget.showRadius != widget.showRadius ||
        oldWidget.radius != widget.radius) {
      _cachedMarkers = null;
      _cachedCircles = null;
    }

    if (oldWidget.initialPosition != widget.initialPosition) {
      setState(() {
        _currentPosition = widget.initialPosition;
      });

      // Clear position-dependent cache
      _cachedMarkers = null;
      _cachedCircles = null;

      // Animate to new position if map is ready
      if (_mapController != null) {
        _mapController!.animateCamera(
          CameraUpdate.newCameraPosition(
            CameraPosition(target: widget.initialPosition, zoom: 15),
          ),
        );
      }
    }
  }

  Future<void> _getCurrentLocation() async {
    if (_isLocating) return;

    setState(() {
      _isLocating = true;
    });

    try {
      final position = await _geocodingService.getCurrentLocation();
      if (position != null && mounted) {
        await _updatePosition(position, animateCamera: true);
        _showSuccessMessage('Location updated successfully!');
      }
    } catch (e) {
      if (mounted) {
        _showErrorMessage(e.toString());
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLocating = false;
        });
      }
    }
  }

  Future<void> _updatePosition(
    LatLng position, {
    bool animateCamera = false,
  }) async {
    // Only update if position actually changed
    if (_currentPosition == position) return;

    setState(() {
      _currentPosition = position;
      // Clear position-dependent cache
      _cachedMarkers = null;
      _cachedCircles = null;
    });

    widget.onLocationSelected(position);

    // Smoothly animate camera to new position if requested
    if (animateCamera && _mapController != null) {
      await _mapController!.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(target: position, zoom: 15),
        ),
      );
    }
  }

  void _showSuccessMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppColors.lightGreen,
        content: Text(
          message,
          style: TextStyle(
            fontSize: 16,
            color: Colors.white,
            fontFamily: 'Outfit-Medium',
          ),
        ),
        duration: Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  void _showErrorMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppColors.coral,
        content: Text(
          message,
          style: TextStyle(
            fontSize: 16,
            color: Colors.white,
            fontFamily: 'Outfit-Medium',
          ),
        ),
        duration: Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  Set<Marker> _buildMarkers() {
    if (_currentPosition == null) return {};

    // Check if we need to rebuild markers
    if (_cachedMarkers != null) {
      final existingMarker = _cachedMarkers!.first;
      if (existingMarker.position == _currentPosition! &&
          existingMarker.infoWindow.title == widget.markerTitle &&
          existingMarker.infoWindow.snippet == widget.markerSnippet &&
          existingMarker.draggable == widget.allowLocationChange) {
        return _cachedMarkers!;
      }
    }

    // Rebuild markers only when necessary
    _cachedMarkers = {
      Marker(
        markerId: MarkerId('selectedLocation'),
        position: _currentPosition!,
        infoWindow: InfoWindow(
          title: widget.markerTitle,
          snippet: widget.markerSnippet,
        ),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
        draggable: widget.allowLocationChange,
        onDragEnd:
            widget.allowLocationChange
                ? (LatLng newPosition) {
                  _updatePosition(newPosition);
                }
                : null,
      ),
    };

    return _cachedMarkers!;
  }

  Set<Circle> _buildCircles() {
    if (!widget.showRadius || _currentPosition == null) return {};

    // Check if we need to rebuild circles
    if (_cachedCircles != null) {
      final existingCircle = _cachedCircles!.first;
      if (existingCircle.center == _currentPosition! &&
          existingCircle.radius ==
              GeocodingService.milesToMeters(widget.radius)) {
        return _cachedCircles!;
      }
    }

    // Rebuild circles only when necessary
    _cachedCircles = {
      Circle(
        circleId: CircleId('serviceArea'),
        center: _currentPosition!,
        radius: GeocodingService.milesToMeters(widget.radius),
        fillColor: AppColors.lightGreen.withOpacity(0.3),
        strokeWidth: 2,
        strokeColor: AppColors.darkGreen,
      ),
    };

    return _cachedCircles!;
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        GoogleMap(
          scrollGesturesEnabled: widget.scrollGesturesEnabled,
          initialCameraPosition: CameraPosition(
            target: widget.initialPosition,
            zoom: 14,
          ),
          markers: _buildMarkers(),
          circles: _buildCircles(),
          onMapCreated: (GoogleMapController controller) {
            _mapController = controller;
            widget.onMapCreated?.call(controller);
          },
          onTap:
              widget.allowLocationChange
                  ? (LatLng position) {
                    _updatePosition(position);
                  }
                  : null,
          myLocationEnabled: true,
          myLocationButtonEnabled: false,
          gestureRecognizers: <Factory<OneSequenceGestureRecognizer>>{
            Factory<OneSequenceGestureRecognizer>(
              () => EagerGestureRecognizer(),
            ),
          },
        ),

        // Custom Locate Me Button
        if (widget.showCurrentLocationButton)
          Positioned(top: 20, right: 20, child: _buildLocateButton()),
      ],
    );
  }

  Widget _buildLocateButton() {
    return Container(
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
          onTap: (_isLocating || widget.isLoading) ? null : _getCurrentLocation,
          child: Container(
            child: Center(
              child:
                  (_isLocating || widget.isLoading)
                      ? SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            AppColors.darkGreen,
                          ),
                        ),
                      )
                      : Icon(
                        Icons.my_location,
                        color: AppColors.darkGreen,
                        size: 22,
                      ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _geocodingService.dispose();
    _cachedMarkers = null;
    _cachedCircles = null;
    super.dispose();
  }
}
