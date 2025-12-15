import 'dart:io';

import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:path_provider/path_provider.dart';
import 'buildImagePreview.dart';
import 'buildVideoPreview.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:provider/provider.dart';
import '../../providers/location_provider.dart';

class CameraScreen extends StatefulWidget {
  final String action;
  //final VoidCallback onClose;
  final String location;

  const CameraScreen(
      {super.key,
      required this.action,
      //required this.onClose,
      required this.location});

  @override
  _CameraScreenState createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  CameraController? _cameraController;
  //VideoPlayerController? _videoPlayerController; // Add video player controller
  Future<void>? _initializeControllerFuture;
  bool _isCameraInitialized = false;
  final bool _isVideoInitialized =
      false; // Flag to check if video is initialized
  int _selectedCameraIndex = 0;
  double _currentZoom = 1.0;
  String? capturedFilePath;
  final bool _isEditingComplete = false; // Boolean flag for editing completion
  bool _isRecording = false;
  String _verbalLocation = "Resolving location...";

  @override
  void initState() {
    super.initState();
    _initializeCamera();
    //_resolveLocation(widget.location);
  }

  Future<void> _initializeCamera([int cameraIndex = 0]) async {
    final cameras = await availableCameras();
    if (cameras.isEmpty) {
      debugPrint('No cameras available.');
      return;
    }

    _cameraController = CameraController(
      cameras[cameraIndex],
      ResolutionPreset.veryHigh, // Use medium for smoother previews
      enableAudio: true,
    );

    try {
      _initializeControllerFuture = _cameraController!.initialize();
      await _initializeControllerFuture;

      if (!mounted) return;
      setState(() {
        _isCameraInitialized = true;
        _selectedCameraIndex = cameraIndex;
      });
      // Add debug statement to check camera resolution
      final cameraResolution = _cameraController!.value.previewSize;
      debugPrint(
          'Camera resolution: $cameraResolution'); // This will give you the resolution of the camera
    } catch (e) {
      debugPrint('Error initializing camera: $e');
    }
  }

  Future<void> _resolveLocation(String location) async {
    try {
      final parts = location.split(', ');
      if (parts.length == 2) {
        double latitude = double.parse(parts[0]);
        double longitude = double.parse(parts[1]);
        List<Placemark> placemarks =
            await placemarkFromCoordinates(latitude, longitude);
        if (placemarks.isNotEmpty) {
          final placemark = placemarks.first;
          String verbalLocation;

          if (placemark.locality != null &&
              placemark.administrativeArea != null) {
            // If locality and administrative area are available
            verbalLocation =
                '${placemark.locality}, ${placemark.administrativeArea}';
          } else if (placemark.administrativeArea != null &&
              placemark.country != null) {
            // If administrative area and country are available
            verbalLocation =
                '${placemark.administrativeArea}, ${placemark.country}';
          } else if (placemark.locality != null && placemark.country != null) {
            // If locality and country are available
            verbalLocation = '${placemark.locality}, ${placemark.country}';
          } else if (placemark.country != null) {
            // If only country is available
            verbalLocation = placemark.country!;
          } else {
            // Fallback if no data is available
            verbalLocation = "Unknown location";
          }

          setState(() {
            _verbalLocation = verbalLocation;
          });
        }
      } else {
        setState(() {
          _verbalLocation = "Invalid location format";
        });
      }
    } catch (e) {
      debugPrint('Error resolving location: $e');
      setState(() {
        _verbalLocation = "Location unavailable";
      });
    }
  }

  void _changeZoom(double zoom) {
    if (_cameraController != null) {
      _cameraController!.setZoomLevel(zoom).then((_) {
        setState(() {
          _currentZoom = zoom;
        });
      }).catchError((e) {
        debugPrint('Error changing zoom: $e');
      });
    }
  }

  Future<void> _flipCamera() async {
    final cameras = await availableCameras();
    if (cameras.length > 1) {
      final newIndex = (_selectedCameraIndex + 1) % cameras.length;
      await _initializeCamera(newIndex);
    }
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    super.dispose();
  }

  Future<void> _capturePhoto() async {
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      return;
    }

    try {
      final Directory extDir = await getTemporaryDirectory();
      final String filePath =
          '${extDir.path}/${DateTime.now().millisecondsSinceEpoch}.jpg';

      // Capture the photo and save it to the specified path
      final XFile file = await _cameraController!.takePicture();

      // Save the file to the new path
      final File savedFile = File(filePath);
      await File(file.path).copy(savedFile.path);

      // Navigate to ImagePreviewScreen with the captured file path
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ImagePreviewScreen(
            capturedFilePath: savedFile.path, // Pass the saved file path
            action:
                widget.action, // Assuming `action` is a property of the widget
            //onClose: widget.onClose,
            location: widget.location, // Pass location data
          ),
        ),
      );
    } catch (e) {
      debugPrint('Error capturing photo: $e');
    }
  }

  Future<void> _toggleRecording() async {
    if (!_isCameraInitialized) return;

    try {
      final Directory extDir = await getTemporaryDirectory();
      final String filePath =
          '${extDir.path}/${DateTime.now().millisecondsSinceEpoch}.mp4';
      if (_isRecording) {
        final file = await _cameraController!.stopVideoRecording();
        final savedFile = File(file.path);
        await savedFile.copy(filePath);
        setState(() {
          capturedFilePath = filePath;
          _isRecording = false;
        });
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => VideoPreviewScreen(
              capturedFilePath: capturedFilePath!,
              action: widget.action,
              //onClose: widget.onClose,
              location: widget.location,
            ),
          ),
        );
      } else {
        await _cameraController!.startVideoRecording();
        setState(() {
          _isRecording = true;
        });
      }
    } catch (e) {
      debugPrint('Error toggling recording: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        resizeToAvoidBottomInset: false,
        body: Stack(
          children: [
            if (_isCameraInitialized)
              Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.all(Radius.circular(20.0)),
                  child: Stack(
                    children: [
                      AspectRatio(
                        aspectRatio: 1 / _cameraController!.value.aspectRatio,
                        child: CameraPreview(_cameraController!),
                      ),
                      Positioned(
                        top:
                            10, // 10 pixels padding from the top of the preview
                        right: 10,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.location_on,
                                color: Colors.grey, size: 12),
                            const SizedBox(width: 2),
                            Text(
                              Provider.of<LocationProvider>(context)
                                  .verbalLocation,
                              style: const TextStyle(
                                color: Colors.grey,
                                decoration: TextDecoration.underline,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            Positioned(
              top: MediaQuery.of(context).padding.top + 10,
              left: 10,
              child: IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white),
                onPressed: () {
                  setState(() {
                    Navigator.pop(context);
                  });
                },
              ),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Row(
                      children: [
                        const Icon(Icons.zoom_out, color: Colors.white),
                        Expanded(
                          child: Slider(
                            value: _currentZoom,
                            min: 1.0,
                            max: 10.0,
                            divisions: 10,
                            label: '${_currentZoom.toStringAsFixed(1)}x',
                            onChanged: _changeZoom,
                          ),
                        ),
                        const Icon(Icons.zoom_in, color: Colors.white),
                      ],
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      IconButton(
                        onPressed: _flipCamera,
                        icon: const Icon(Icons.switch_camera,
                            color: Colors.white),
                      ),
                      IconButton(
                        onPressed: _capturePhoto,
                        icon: const Icon(Icons.camera_alt, color: Colors.white),
                      ),
                      IconButton(
                        onPressed: () async {
                          await _toggleRecording();
                          if (_isRecording) {
                            Future.delayed(const Duration(minutes: 2),
                                () async {
                              if (_isRecording) {
                                await _toggleRecording();
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                        'Recording stopped after 2 minutes.'),
                                  ),
                                );
                              }
                            });
                          }
                        },
                        icon: Icon(
                          _isRecording
                              ? Icons.stop_circle
                              : Icons.fiber_manual_record,
                          color: _isRecording ? Colors.red : Colors.white,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ));
  }
}
