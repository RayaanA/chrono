import 'package:chrono/screens/auth_screen.dart';
import 'package:flutter/material.dart';
import 'screens/home_screen.dart';
import 'screens/friends_screen.dart';
import 'screens/capture/capture_screen.dart';
import 'screens/search_screen.dart';
import 'screens/profile_screen.dart';
import 'widgets/bottom_navigation_bar.dart';
import 'amplifyconfiguration.dart';
import 'package:amplify_flutter/amplify_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'providers/location_provider.dart';
import 'providers/user_provider.dart';
import 'package:provider/provider.dart';

class App extends StatefulWidget {
  const App({super.key});

  @override
  _AppState createState() => _AppState();
}

class _AppState extends State<App> {
  int selectedIndex = 0;
  bool? isSignedIn;
  Position? currPos;
  bool isLocationFetched = false; // To track whether location is fetched
  Key homeScreenKey = UniqueKey(); // Key for HomeScreen to trigger a rebuild
  // Fetch the location in FutureBuilder rather than initState
  Future<Position?> _fetchCurrentLocation() async {
    try {
      final position = await _getCurrentLocation();
      return position;
    } catch (e) {
      print('Error fetching location: $e');
      return null;
    }
  }

  Future<void> _checkAuthStatus() async {
    try {
      print("rechecking auth status");
      final session = await Amplify.Auth.fetchAuthSession();
      setState(() {
        isSignedIn = session.isSignedIn;
      });
    } on AuthException catch (e) {
      print('Error fetching auth session: ${e.message}');
      setState(() {
        isSignedIn = false;
      });
    }
  }

  Future<void> _loadUserData() async {
    if (isSignedIn == true) {
      final userProvider = Provider.of<UserProvider>(context, listen: false);
      await userProvider.loadUserDataFromLocalStorage();

      // If user data is not present in local storage or ownerId is missing, fetch it from Cognito
      if (userProvider.email == null || userProvider.ownerId == null || userProvider.ownerId!.isEmpty) {
        print('DEBUG: Fetching user data from Cognito (email=${userProvider.email}, ownerId=${userProvider.ownerId})');
        await userProvider.fetchUserData();
      }
      print('DEBUG: User loaded - ownerId: ${userProvider.ownerId}');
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

  void resetToHomeScreen() {
    debugPrint("Resetting to HomeScreen");
    setState(() {
      selectedIndex = 0; // HomeScreen index
    });
  }

  Future<void> _fetchLocation() async {
    try {
      await Provider.of<LocationProvider>(context, listen: false)
          .fetchLocation();
      setState(() {
        isLocationFetched = true; // Set location fetched flag to true
      });
    } catch (e) {
      print('Error fetching location: $e');
    }
  }

  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    await _checkAuthStatus();
    await _loadUserData();
    // Call fetchLocation when the app initializes
    await _fetchLocation();
  }

  void _onNavBarTap(int index) {
    if (selectedIndex == index && index == 0) {
      // Refresh HomeScreen if already on it
      setState(() {
        homeScreenKey = UniqueKey(); // Update the key to force rebuild
      });
    } else {
      setState(() {
        selectedIndex = index;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    //currPos = Provider.of<LocationProvider>(context).currentPosition;
    if (isSignedIn == null) {
      return const Center(child: CircularProgressIndicator());
    } else if (!isSignedIn!) {
      return AuthPage();
    }

    if (!isLocationFetched) {
      return const Center(
          child: CircularProgressIndicator(
        color: Colors.white,
        strokeWidth: 2,
      )); // Wait for location
    }

    // Define the screens
    final List<Widget> screens = [
      HomeScreen(key: homeScreenKey),
      const SearchScreen(),
      const CaptureScreen(),
      const FriendsScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: IndexedStack(
        index: selectedIndex,
        children: screens,
      ),
      bottomNavigationBar: BottomNavigationBarWidget(
        selectedIndex: selectedIndex,
        onTap: _onNavBarTap,
      ),
    );
  }
}
