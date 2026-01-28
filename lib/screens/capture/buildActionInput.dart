import 'package:flutter/material.dart';
import 'buildCameraScreen.dart';
import 'package:geolocator/geolocator.dart';

// Predefined list of activity labels for manual tagging
const List<String> activityLabels = [
  'Running',
  'Hiking',
  'Reading',
  'Cooking',
  'Working',
  'Traveling',
  'Gaming',
  'Shopping',
  'Eating',
  'Studying',
  'Exercising',
  'Relaxing',
  'Socializing',
  'Creating',
  'Exploring',
  'Commuting',
  'Volunteering',
  'Celebrating',
  'Learning',
  'Other',
];

class ActionInputScreen extends StatefulWidget {
  const ActionInputScreen({
    super.key,
  });

  @override
  _ActionInputScreenState createState() => _ActionInputScreenState();
}

class _ActionInputScreenState extends State<ActionInputScreen> {
  String? _selectedAction;
  bool _isLoading = false;
  String? _errorMessage;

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

  Future<void> _handleNext() async {
    if (_selectedAction == null) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final Position pos = await _getCurrentLocation();
      String loc = '${pos.latitude},${pos.longitude}';
      if (!mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => CameraScreen(
            action: _selectedAction!,
            location: loc,
          ),
        ),
      );
    } catch (e) {
      setState(() {
        _errorMessage = e.toString().replaceAll('Exception: ', '');
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: AppBar(
        title: const Text('New Post', style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.black,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'What are you doing?',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'Select an activity to tag your post',
                style: TextStyle(fontSize: 14, color: Colors.grey),
              ),
              const SizedBox(height: 24),
              Container(
                height: 300,
                child: GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                    childAspectRatio: 2.5,
                  ),
                  itemCount: activityLabels.length,
                  itemBuilder: (context, index) {
                    final activity = activityLabels[index];
                    final isSelected = _selectedAction == activity;
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedAction = activity;
                        });
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          color: isSelected ? Colors.white : Colors.grey[900],
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: isSelected ? Colors.white : Colors.grey[700]!,
                            width: isSelected ? 2 : 1,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          activity,
                          style: TextStyle(
                            color: isSelected ? Colors.black : Colors.white,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 24),
              if (_errorMessage != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Text(
                    _errorMessage!,
                    style: const TextStyle(color: Colors.red, fontSize: 12),
                    textAlign: TextAlign.center,
                  ),
                ),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _selectedAction != null && !_isLoading ? _handleNext : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _selectedAction != null ? Colors.white : Colors.grey[800],
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.black,
                          ),
                        )
                      : const Text('Next'),
                ),
              ),
              const SizedBox(height: 30),
              const Text(
                'Location permission is required to tag where you are.',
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
