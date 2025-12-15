import 'package:chrono/screens/auth_screen.dart';
import 'package:flutter/material.dart';
import 'screens/home_screen.dart';
import 'screens/inbox_screen.dart';
import 'screens/capture/capture_screen.dart';
import 'screens/search_screen.dart';
import 'screens/profile_screen.dart';
import 'widgets/bottom_navigation_bar.dart';
import 'amplifyconfiguration.dart';
import 'package:amplify_flutter/amplify_flutter.dart';
import 'package:geolocator/geolocator.dart';

class App extends StatefulWidget {
  const App({super.key});

  @override
  _AppState createState() => _AppState();
}

class _AppState extends State<App> {
  int selectedIndex = 0; // Define the selectedIndex variable
  bool? isSignedIn;
  Position? currPos;
  @override
  void initState() {
    _initializeApp();
    super.initState();

    //_checkAuthStatus();
  }

  Future<void> _initializeApp() async {
    await _checkAuthStatus();
    await _fetchCurrentLocation();
    //print("YO $currPos");
  }

  Future<void> _checkAuthStatus() async {
    try {
      final session = await Amplify.Auth.fetchAuthSession();
      setState(() {
        isSignedIn = session.isSignedIn;
      });
    } on AuthException catch (e) {
      print('Error fetching auth session: ${e.message}');
      setState(() {
        isSignedIn = false; // Default to not signed in in case of an error
      });
    }
  }

  // Method to reset the selectedIndex to HomeScreen (index 0)
  void resetToHomeScreen() {
    debugPrint("Resetting to HomeScreen");
    setState(() {
      selectedIndex = 0; // HomeScreen index
    });
  }

  void _onSignInSuccess() {
    setState(() {
      isSignedIn = true; // Update state to reflect successful sign-in
      selectedIndex = 0; // Navigate to the Home screen
    });
  }

  Future<void> _fetchCurrentLocation() async {
    try {
      final position = await _getCurrentLocation();
      setState(() {
        currPos = position;
      });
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

  /*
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
*/
  @override
  Widget build(BuildContext context) {
    if (isSignedIn == null) {
      return const Center(child: CircularProgressIndicator());
    } else if (!isSignedIn!) {
      return AuthPage();
    }
    // If the location is not yet fetched, show a loading indicator
    if (currPos == null) {
      return const Center(
          child: CircularProgressIndicator()); // Waiting for location
    }
    final List<Widget> screens = [
      HomeScreen(
          //location: currPos
          ),
      SearchScreen(),
      CaptureScreen(
          //onClose: resetToHomeScreen,
          //location: currPos
          ), // Capture screen with onClose
      InboxScreen(),
      ProfileScreen(),
    ];

    return Scaffold(
        resizeToAvoidBottomInset: false,
        body: screens[selectedIndex],
        bottomNavigationBar: BottomNavigationBarWidget(
          selectedIndex: selectedIndex,
          onTap: (index) {
            setState(() {
              selectedIndex = index;
            });
          },
        ));
  }
}
