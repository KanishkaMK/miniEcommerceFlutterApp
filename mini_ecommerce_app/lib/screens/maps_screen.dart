import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:location/location.dart';

// This is a new screen for your app to display the map.
// You can navigate to this screen from your app's main flow.
class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  // Use a Completer to get the GoogleMapController once the map is created.
  final Completer<GoogleMapController> _controller =
      Completer<GoogleMapController>();

  // Use a Location instance to get the user's current location.
  final Location _location = Location();

  // Initial camera position for the map. This will be updated to the user's
  // location once it's retrieved.
  static const CameraPosition _initialCameraPosition = CameraPosition(
    target: LatLng(37.422, -122.084), // Default to a Google office location
    zoom: 14.0,
  );

  // A set of markers to display on the map. We'll add the user's location
  // as a marker. You can also add markers for nearby stores here.
  final Set<Marker> _markers = {};

  @override
  void initState() {
    super.initState();
    _getUserLocation();
  }

  // Asynchronously gets the user's current location and updates the map.
  Future<void> _getUserLocation() async {
    // Check and request location permission.
    bool serviceEnabled;
    PermissionStatus permissionGranted;

    serviceEnabled = await _location.serviceEnabled();
    if (!serviceEnabled) {
      serviceEnabled = await _location.requestService();
      if (!serviceEnabled) {
        return;
      }
    }

    permissionGranted = await _location.hasPermission();
    if (permissionGranted == PermissionStatus.denied) {
      permissionGranted = await _location.requestPermission();
      if (permissionGranted != PermissionStatus.granted) {
        return;
      }
    }

    // Get the user's location data.
    final locationData = await _location.getLocation();
    final LatLng userLocation =
        LatLng(locationData.latitude!, locationData.longitude!);

    // Update the camera position to center on the user's location.
    final GoogleMapController controller = await _controller.future;
    await controller.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(
          target: userLocation,
          zoom: 16.0,
        ),
      ),
    );

    // Add a marker for the user's location.
    setState(() {
      _markers.add(
        Marker(
          markerId: const MarkerId('user_location'),
          position: userLocation,
          infoWindow: const InfoWindow(title: 'Your Location'),
        ),
      );

      // You can add more markers for nearby stores here. For example:
      // _markers.add(
      //   Marker(
      //     markerId: const MarkerId('nearby_store_1'),
      //     position: const LatLng(37.423, -122.085),
      //     infoWindow: const InfoWindow(title: 'Nearby Store'),
      //   ),
      // );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nearby Stores'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: GoogleMap(
        mapType: MapType.normal,
        initialCameraPosition: _initialCameraPosition,
        onMapCreated: (GoogleMapController controller) {
          _controller.complete(controller);
        },
        // Enable the built-in "My Location" button and blue dot.
        myLocationEnabled: true,
        myLocationButtonEnabled: true,
        markers: _markers,
      ),
    );
  }
}
