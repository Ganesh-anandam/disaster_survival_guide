// lib/core/providers/compass_provider.dart
// ============================================================
// Provider for offline GPS-based safe zone compass navigation.
// Uses geolocator for live location and calculates bearing + distance.
// ============================================================

import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_compass/flutter_compass.dart';
import 'package:geolocator/geolocator.dart';
import '../models/first_aid_model.dart';
import '../services/location_service.dart';

class CompassProvider extends ChangeNotifier {
  List<SafeZone> _safeZones = [];
  SafeZone? _selectedZone;
  Position? _currentPosition;
  double? _bearing; // degrees from North (0-360)
  double? _distanceMeters;
  bool _isLoading = false;
  String _errorMessage = '';
  double? _heading;
  StreamSubscription<CompassEvent>? _compassSubscription;
  StreamSubscription<Position>? _positionSubscription;

  List<SafeZone> get safeZones => _safeZones;
  SafeZone? get selectedZone => _selectedZone;
  Position? get currentPosition => _currentPosition;
  double? get bearing => _bearing;
  double? get heading => _heading;
  double get relativeBearing => ((_bearing ?? 0) - (_heading ?? 0) + 360) % 360;
  double? get distanceMeters => _distanceMeters;
  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;
  bool get hasLocation => _currentPosition != null;

  String get distanceLabel {
    if (_distanceMeters == null) return '--';
    if (_distanceMeters! < 1000) {
      return '${_distanceMeters!.toStringAsFixed(0)} m';
    }
    return '${(_distanceMeters! / 1000).toStringAsFixed(1)} km';
  }

  Future<void> loadSafeZones() async {
    _isLoading = true;
    notifyListeners();
    try {
      // Safe zones must be based on the user's current area. The old database
      // seed contained fixed sample coordinates and could show false distances.
      _safeZones = [];
      _selectedZone = null;
    } catch (e) {
      _errorMessage = 'Error loading safe zones';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> startTracking() async {
    _errorMessage = '';
    _isLoading = true;
    notifyListeners();
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      _errorMessage =
          'Location services are disabled. Enable GPS to use safe route.';
      _isLoading = false;
      notifyListeners();
      return;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.deniedForever) {
      _errorMessage = 'Location permission denied. Enable in settings.';
      _isLoading = false;
      notifyListeners();
      return;
    }

    try {
      _currentPosition = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.best,
          timeLimit: Duration(seconds: 15),
        ),
      );
      await _loadNearbyPlaces();
      _calculateBearingAndDistance();
    } catch (e) {
      _errorMessage = 'Unable to get a GPS fix. Turn on Location and retry.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }

    await _positionSubscription?.cancel();

    _positionSubscription = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.best,
        distanceFilter: 5, // update every 5 meters
      ),
    ).listen(
      (Position position) {
        _currentPosition = position;
        _calculateBearingAndDistance();
        notifyListeners();
      },
      onError: (e) {
        _errorMessage = 'GPS error. Make sure GPS is enabled.';
        notifyListeners();
      },
    );

    await _compassSubscription?.cancel();
    _compassSubscription = FlutterCompass.events?.listen((event) {
      _heading = event.heading;
      notifyListeners();
    });
  }

  Future<void> _loadNearbyPlaces() async {
    if (_currentPosition == null) return;
    try {
      _safeZones = await LocationService.findNearbyEmergencyPlaces(
        _currentPosition!,
      );
      if (_safeZones.isNotEmpty) {
        _selectedZone = _safeZones.first;
      } else {
        _errorMessage = 'No verified emergency facilities found within 10 km.';
      }
    } catch (_) {
      _errorMessage = 'Nearby emergency facilities are unavailable offline.';
    }
  }

  void selectZone(SafeZone zone) {
    _selectedZone = zone;
    _calculateBearingAndDistance();
    notifyListeners();
  }

  void _calculateBearingAndDistance() {
    if (_currentPosition == null || _selectedZone == null) return;

    final lat1 = _toRadians(_currentPosition!.latitude);
    final lon1 = _toRadians(_currentPosition!.longitude);
    final lat2 = _toRadians(_selectedZone!.latitude);
    final lon2 = _toRadians(_selectedZone!.longitude);

    // Bearing formula
    final dLon = lon2 - lon1;
    final y = math.sin(dLon) * math.cos(lat2);
    final x = math.cos(lat1) * math.sin(lat2) -
        math.sin(lat1) * math.cos(lat2) * math.cos(dLon);
    _bearing = (_toDegrees(math.atan2(y, x)) + 360) % 360;

    // Haversine distance formula
    _distanceMeters = Geolocator.distanceBetween(
      _currentPosition!.latitude,
      _currentPosition!.longitude,
      _selectedZone!.latitude,
      _selectedZone!.longitude,
    );
  }

  double _toRadians(double degrees) => degrees * math.pi / 180;
  double _toDegrees(double radians) => radians * 180 / math.pi;

  void stopTracking() {
    _positionSubscription?.cancel();
    _positionSubscription = null;
    _compassSubscription?.cancel();
    _compassSubscription = null;
  }

  @override
  void dispose() {
    stopTracking();
    super.dispose();
  }
}
