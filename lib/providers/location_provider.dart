import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

class LocationProvider extends ChangeNotifier {
  Position? _currentPosition;
  String _verbalLocation = "Unknown Location";

  Position? get currentPosition => _currentPosition;
  String get verbalLocation => _verbalLocation;
  // Constructor to initialize with the fetched location
  //LocationProvider({required Position currentPosition}): _currentPosition = currentPosition;

  // Method to update the location if needed
  void updateLocation(Position newPosition) {
    _currentPosition = newPosition;
    notifyListeners(); // Notify all listeners of the change
  }

  Future<void> fetchLocation() async {
    try {
      final position = await _getCurrentLocation();
      await resolveLocation(position);
      _currentPosition = position;
      notifyListeners(); // Notify listeners when the location is updated
    } catch (e) {
      print('Error fetching location: $e');
    }
  }

  Future<Position> _getCurrentLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    // Check if location services are enabled
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw Exception('Location services are disabled.');
    }

    // Request location permission
    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw Exception('Location permissions are denied.');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw Exception('Location permissions are permanently denied.');
    }

    // Get the current location
    return await Geolocator.getCurrentPosition();
  }

  /// Abbreviates U.S. state names to their standard two-letter codes.
  String _abbreviateAdministrativeArea(String area) {
    const abbreviations = {
      "Alabama": "AL",
      "Alaska": "AK",
      "Arizona": "AZ",
      "Arkansas": "AR",
      "California": "CA",
      "Colorado": "CO",
      "Connecticut": "CT",
      "Delaware": "DE",
      "Florida": "FL",
      "Georgia": "GA",
      "Hawaii": "HI",
      "Idaho": "ID",
      "Illinois": "IL",
      "Indiana": "IN",
      "Iowa": "IA",
      "Kansas": "KS",
      "Kentucky": "KY",
      "Louisiana": "LA",
      "Maine": "ME",
      "Maryland": "MD",
      "Massachusetts": "MA",
      "Michigan": "MI",
      "Minnesota": "MN",
      "Mississippi": "MS",
      "Missouri": "MO",
      "Montana": "MT",
      "Nebraska": "NE",
      "Nevada": "NV",
      "New Hampshire": "NH",
      "New Jersey": "NJ",
      "New Mexico": "NM",
      "New York": "NY",
      "North Carolina": "NC",
      "North Dakota": "ND",
      "Ohio": "OH",
      "Oklahoma": "OK",
      "Oregon": "OR",
      "Pennsylvania": "PA",
      "Rhode Island": "RI",
      "South Carolina": "SC",
      "South Dakota": "SD",
      "Tennessee": "TN",
      "Texas": "TX",
      "Utah": "UT",
      "Vermont": "VT",
      "Virginia": "VA",
      "Washington": "WA",
      "West Virginia": "WV",
      "Wisconsin": "WI",
      "Wyoming": "WY",
    };

    return abbreviations[area] ?? area;
  }

  /// Resolves a latitude and longitude to a verbal location description.
  Future<void> resolveLocation(Position location) async {
    try {
      //final parts = location.split(', ');
      //if (parts.length == 2) {
      double latitude = location.latitude; //double.parse(parts[0]);
      double longitude = location.longitude; //double.parse(parts[1]);
      List<Placemark> placemarks =
          await placemarkFromCoordinates(latitude, longitude);

      if (placemarks.isNotEmpty) {
        final placemark = placemarks.first;
        String verbalLocation;
        String? locality = placemark.locality;
        String? administrativeArea = placemark.administrativeArea;

        // Remove "Township" from locality
        if (locality != null && locality.endsWith("Township")) {
          locality = locality.replaceAll(RegExp(r"\s*Township$"), "").trim();
        }

        // Abbreviate the administrative area
        if (administrativeArea != null && administrativeArea.length > 2) {
          administrativeArea =
              _abbreviateAdministrativeArea(administrativeArea);
        }

        // Construct verbal location
        if (locality != null && administrativeArea != null) {
          verbalLocation = '$locality, $administrativeArea';
        } else if (placemark.administrativeArea != null &&
            placemark.country != null) {
          verbalLocation =
              '${placemark.administrativeArea}, ${placemark.country}';
        } else if (placemark.locality != null && placemark.country != null) {
          verbalLocation = '${placemark.locality}, ${placemark.country}';
        } else if (placemark.country != null) {
          verbalLocation = placemark.country!;
        } else {
          verbalLocation = "Unknown location";
        }

        _verbalLocation = verbalLocation;
      } else {
        _verbalLocation = "Unknown location";
      }
      //}
      //else {
      //  _verbalLocation = "Invalid location format";
      //}
    } catch (e) {
      debugPrint('Error resolving location: $e');
      _verbalLocation = "Location unavailable";
    }

    // Notify listeners about the updated location
    notifyListeners();
  }
}
