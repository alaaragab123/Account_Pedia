import 'dart:developer';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import 'get_location_state.dart';

class GetLocationCubit extends Cubit<GetLocationState> {
  GetLocationCubit() : super(GetLocationInitial());

  final MapController mapController = MapController();
  Position? currentLocation;
  LatLng selectedLocation = const LatLng(29.378586, 47.990341);
  String locationInfo = "Tap on the map to select a location";
  List<Marker> markers = [];



  /// Get current location and add marker
  Future<void> getCurrentLocation(BuildContext context) async {
    emit(GetLocationLoading());
    try {
      Position userLocation = await determinePosition(context);
      currentLocation = userLocation;
      selectedLocation = LatLng(userLocation.latitude, userLocation.longitude);
      markers = [
        Marker(
          point: selectedLocation,
          alignment: Alignment.center,
          child: GestureDetector(
            onTap: () {
              log("Current Location Marker: $locationInfo");
            },
            child: Icon(
              CupertinoIcons.pin_fill,
              color: Colors.red,
              size: 30,
            ),
          ),
        ),
      ];
      mapController.move(selectedLocation, 13);
      locationInfo = await _getLocationName(selectedLocation);
      emit(GetLocationSuccess(selectedLocation, locationInfo, markers));
    } catch (e) {
      emit(GetLocationError(e.toString()));
    }
  }

  /// Handle map tap - Add marker and fetch address
  Future<void> onMapTap(LatLng position) async {
    selectedLocation = position;

    markers = [
      Marker(
        point: position,
        alignment: Alignment.center,
        child: GestureDetector(
          onTap: () {
            log("Marker tapped: $locationInfo");
          },
          child: Icon(
            CupertinoIcons.pin_fill,
            color: Colors.red,
            size: 30,
          ),
        ),
      ),
    ];
    locationInfo = await _getLocationName(position);
    emit(GetLocationSuccess(position, locationInfo, markers));
  }

  /// Fetch location info (Address) from coordinates
  Future<String> _getLocationName(LatLng position) async {
    try {
      final placemarks =
          await placemarkFromCoordinates(position.latitude, position.longitude);
      if (placemarks.isNotEmpty) {
        return "${placemarks.first.street}, ${placemarks.first.locality}, ${placemarks.first.country}";
      }
    } catch (e) {
      log("Failed to fetch address: $e");
    }
    return "العوان غير معروف";
  }
}

/// Determines user location with permissions handling
Future<Position> determinePosition(BuildContext context) async {
  bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
  if (!serviceEnabled) {
    return Future.error('Location services are disabled.');
  }

  LocationPermission permission = await Geolocator.checkPermission();
  if (permission == LocationPermission.denied) {
    permission = await Geolocator.requestPermission();
  }

/*  if (permission == LocationPermission.deniedForever) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Location Permission Required"),
        content: const Text(
            "Location access is permanently denied. Please enable it in app settings."),
        actions: [
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await Geolocator.openAppSettings();
            },
            child: const Text("Open Settings"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
        ],
      ),
    );
    return Future.error('Location permissions are permanently denied.');
  }*/

  return await Geolocator.getCurrentPosition();
}
