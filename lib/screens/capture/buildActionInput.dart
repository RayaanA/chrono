import 'package:flutter/material.dart';
import 'buildCameraScreen.dart';
import 'package:geolocator/geolocator.dart';

class ActionInputScreen extends StatefulWidget {
  const ActionInputScreen({
    super.key,
  });

  @override
  _ActionInputScreenState createState() => _ActionInputScreenState();
}

class _ActionInputScreenState extends State<ActionInputScreen> {
  final TextEditingController _actionController = TextEditingController();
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

  @override
  void dispose() {
    _actionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'In one word, what are you doing?',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _actionController,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: 'E.g., Reading, Hiking, etc.',
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () async {
                  if (_actionController.text.isNotEmpty) {
                    final Position pos = await _getCurrentLocation();
                    String loc = '${pos.latitude}, ${pos.longitude}';
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => CameraScreen(
                          action: _actionController.text.trim(),
                          //onClose: widget.onClose,
                          location: loc,
                        ),
                      ),
                    );
                  }
                },
                child: const Text('Next'),
              ),
              const SizedBox(height: 30),
              const Text(
                'For a better experience, please allow location permissions.',
                style: TextStyle(fontSize: 12, color: Colors.grey),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
