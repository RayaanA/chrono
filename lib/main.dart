import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'app.dart';
import 'providers/app_state.dart';
import 'providers/location_provider.dart';
import 'package:amplify_flutter/amplify_flutter.dart';
import 'package:amplify_storage_s3/amplify_storage_s3.dart';
import 'package:amplify_api/amplify_api.dart';
import 'package:amplify_auth_cognito/amplify_auth_cognito.dart';
import 'amplifyconfiguration.dart';
import 'models/ModelProvider.dart';
import 'package:geolocator/geolocator.dart';
import 'providers/user_provider.dart';

void main() async {
  WidgetsFlutterBinding
      .ensureInitialized(); // Ensures widgets are properly initialized

  // Initialize Amplify before app startup
  await configureAmplify();
  // Fetch location once in main method
  //final Position currentPosition = await fetchLocation();
  runApp(MyApp());
}

// Fetch location method
/*
Future<Position> fetchLocation() async {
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
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      //create: (context) => AppState(),
      providers: [
        ChangeNotifierProvider(create: (context) => AppState()),
        ChangeNotifierProvider(
            create: (context) => LocationProvider() //..fetchLocation()
            ),
        ChangeNotifierProvider(
          create: (context) => UserProvider(),
        ),
      ],
      child: MaterialApp(
        title: 'chrono',
        theme: ThemeData(
            useMaterial3: true,
            //colorScheme: ColorScheme.fromSeed(seedColor: Colors.black),
            canvasColor: Colors.black, // Black background for canvas
            //cardColor: Colors.black, // Black background for cards
            //dialogBackgroundColor: Colors.black, // Black dialog background
            disabledColor:
                Colors.grey.shade600, // Dark gray for disabled elements
            dividerColor: Colors.grey.shade700, // Gray divider lines
            focusColor: Colors.white, // White focus indicator
            highlightColor: Colors.grey.shade800, // Dark gray for highlight
            hintColor: Colors.grey.shade500, // Light gray for hint text
            hoverColor: Colors.grey.shade700, // Dark gray for hover effects
            indicatorColor: Colors.white, // White indicator color
            primaryColor: Colors.white, // Black primary color
            //primarySwatch: Colors.grey, // Gray primary swatch
            scaffoldBackgroundColor:
                Colors.black, // Black background for scaffold
            secondaryHeaderColor:
                Colors.grey.shade700, // Dark gray for secondary headers
            shadowColor: Colors.grey.shade800, // Dark gray for shadows
            splashColor: Colors.transparent, // No splash effect
            unselectedWidgetColor:
                Colors.grey.shade600, // Gray unselected widget color
            textTheme: TextTheme(
              displayLarge:
                  TextStyle(color: Colors.white), // Large display text
              displayMedium:
                  TextStyle(color: Colors.white), // Medium display text
              displaySmall:
                  TextStyle(color: Colors.white), // Small display text
              headlineLarge:
                  TextStyle(color: Colors.white), // Large headline text
              headlineMedium:
                  TextStyle(color: Colors.white), // Medium headline text
              headlineSmall:
                  TextStyle(color: Colors.white), // Small headline text
              titleLarge: TextStyle(color: Colors.white), // Large title text
              titleMedium: TextStyle(color: Colors.white), // Medium title text
              titleSmall: TextStyle(color: Colors.white), // Small title text
              bodyLarge: TextStyle(color: Colors.white), // Large body text
              bodyMedium: TextStyle(color: Colors.white), // Medium body text
              bodySmall: TextStyle(color: Colors.white), // Small body text
              labelLarge: TextStyle(color: Colors.white), // Large label text
              labelMedium: TextStyle(color: Colors.white), // Medium label text
              labelSmall: TextStyle(color: Colors.white), // Small label text
            ),
            inputDecorationTheme: InputDecorationTheme(
              hintStyle: const TextStyle(color: Colors.white54),
              labelStyle: const TextStyle(color: Colors.white),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8.0),
                borderSide: BorderSide(color: Colors.grey),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8.0),
                borderSide: BorderSide(color: Colors.white),
              ),
              filled: true,
              fillColor: Colors.transparent,
            ),
            buttonTheme: ButtonThemeData(
              textTheme:
                  ButtonTextTheme.primary, // Ensure the text remains white
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8.0),
                side: BorderSide(
                    color: Colors.white, width: 2.0), // White border initially
              ),
              buttonColor: Colors.transparent, // Transparent button background
              focusColor: Colors.transparent, // White border when focused
              hoverColor: Colors.transparent, // Gray border when hovered
              splashColor: Colors.transparent, // No splash effect
            ),
            iconTheme: IconThemeData(
              color: Colors.white, // Icon color
            ),
            progressIndicatorTheme: ProgressIndicatorThemeData(
              color: Colors.white,
            )),

        home: App(), // Main app screen
      ),
    );
  }
}

Future<void> configureAmplify() async {
  try {
    // Add Amplify plugins for Auth, Storage (S3), and API (GraphQL)
    final auth = AmplifyAuthCognito();
    final storage = AmplifyStorageS3();
    final api = AmplifyAPI(
      options: APIPluginOptions(modelProvider: ModelProvider.instance),
    );
    await Amplify.addPlugins([auth, storage, api]);
    await Amplify.configure(amplifyconfig);
    print("Amplify configured successfully");
  } catch (e) {
    // Handle any errors during the configuration process
    print("Error configuring Amplify: $e");
  }
}
