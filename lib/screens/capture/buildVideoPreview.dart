import 'dart:io';
import 'package:amplify_flutter/amplify_flutter.dart';
import 'package:better_player/better_player.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
//import 'package:video_editor/video_editor.dart';

import '../../app.dart';

class VideoPreviewScreen extends StatefulWidget {
  final String capturedFilePath;
  final String action;
  //final VoidCallback onClose;
  final String location;

  const VideoPreviewScreen(
      {super.key,
      required this.capturedFilePath,
      required this.action,
      //required this.onClose,
      required this.location});

  @override
  _VideoPreviewScreenState createState() => _VideoPreviewScreenState();
}

class _VideoPreviewScreenState extends State<VideoPreviewScreen> {
  bool _isEditing = false;
  bool _isEditingComplete = false;
  late String capturedFilePath;
  final TextEditingController _captionController = TextEditingController();
  late BetterPlayerController _betterPlayerController;

  static const MethodChannel _channel =
      MethodChannel('com.chrono.video_editor');
  @override
  void initState() {
    super.initState();
    capturedFilePath = widget.capturedFilePath;
    _initializePlayer();
  }

  void _initializePlayer() {
    BetterPlayerDataSource betterPlayerDataSource = BetterPlayerDataSource(
        BetterPlayerDataSourceType.file, widget.capturedFilePath);
    _betterPlayerController = BetterPlayerController(
      BetterPlayerConfiguration(
        aspectRatio: 9 / 16,
        // Set the aspect ratio as per the video's ratio
        fit: BoxFit.fitWidth,
        // Fit horizontally
        autoPlay: true,
        looping: true,
        controlsConfiguration: BetterPlayerControlsConfiguration(
          showControls: false, // Disable controls UI
        ),
      ),
      betterPlayerDataSource: betterPlayerDataSource,
    );
  }

  Future<String?> uploadFileToS3(String filePath) async {
    try {
      final file = File(filePath);
      final fileName = 'uploads/${file.uri.pathSegments.last}';

      final result = await Amplify.Storage.uploadFile(
        localFile: AWSFile.fromPath(file.path),
        path: StoragePath.fromString(fileName),
      ).result;

      return result.uploadedItem.path;
    } on StorageException catch (e) {
      debugPrint('Error uploading file: ${e.message}');
    }
    return null;
  }

  Future<void> _submitPost() async {
    // Use the captured image path (which will now be the edited one if edited)
    final filePath = capturedFilePath;

    // Ensure the file path and caption are available
    if (_captionController.text.isEmpty) return;

    // Upload the file to S3
    final s3Path = await uploadFileToS3(filePath);
    if (s3Path != null) {
      // Save post metadata (caption)
      await savePostMetadata(s3Path, _captionController.text);

      // Clear the variables after submitting
      setState(() {
        capturedFilePath = "";
        _captionController.clear();
        _isEditingComplete = false; // Reset flag after submission
      });
    } else {
      debugPrint('Failed to upload image to S3.');
    }
  }

  Future<void> savePostMetadata(String filePath, String caption) async {
    final name = filePath.split('/').last;
    final createPostInput = {
      'id': name,
      'action': widget.action,
      'caption': caption,
      'location': widget.location,
    };

    try {
      final request = GraphQLRequest<String>(
        document: '''mutation CreatePost(\$input: CreatePostInput!) {
          createPost(input: \$input) {
          id
          action
          caption
          location
          }
        }''',
        variables: {'input': createPostInput},
        authorizationMode: APIAuthorizationType.userPools,
      );

      await Amplify.API.mutate(request: request).response;
    } catch (e) {
      debugPrint('Error saving post metadata: $e');
    }
  }

  Future<void> editVideo(String inputPath) async {
    try {
      final String outputPath = await _channel.invokeMethod(
        'native_android_editVideo',
        {'inputPath': inputPath},
      );
      if (outputPath.isNotEmpty) {
        setState(() {
          capturedFilePath = outputPath;
          _initializePlayer(); // Re-initialize the player with the new video
        });
      }
    } on PlatformException catch (e) {
      debugPrint("Failed to edit video: ${e.message}");
    }
  }

  Widget _buildIconButton(IconData icon, VoidCallback onPressed) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.7),
        shape: BoxShape.circle,
      ),
      child: IconButton(
        icon: Icon(icon, color: Colors.white),
        onPressed: onPressed,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Stack(
        children: [
          if (capturedFilePath.isNotEmpty)
            Center(
              child: Container(
                alignment: Alignment.center,
                child: BetterPlayer(
                  controller: _betterPlayerController,
                ),
              ),
            ),
          Positioned(
            top: MediaQuery.of(context).padding.top + 10,
            left: 10,
            child: IconButton(
              icon: const Icon(Icons.close, color: Colors.white),
              onPressed: () {
                debugPrint("Close button pressed in ImagePreviewScreen.");
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (context) => App()),
                  (Route<dynamic> route) => false,
                );
              },
            ),
          ),

          // Send button at the top-right of the screen
          Positioned(
            top: MediaQuery.of(context).padding.top + 10,
            right: 10,
            child: IconButton(
              icon: const Icon(Icons.send, color: Colors.white),
              onPressed: () async {
                // Call the _submitPost function first
                await _submitPost(); // Ensure the post is submitted before navigating

                // After submitting, navigate back to the home screen
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(
                      builder: (context) =>
                          App()), // Replace with your HomeScreen
                  (Route<dynamic> route) =>
                      false, // Removes all previous routes
                );
              },
            ),
          ),

          // Buttons at the top-left of the screen (edit, redo)

          Positioned(
            top: MediaQuery.of(context).padding.top + 100,
            right: 16,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                /*
                IconButton(
                  icon: const Icon(Icons.edit_outlined, color: Colors.white),
                  onPressed: () async {
                    //await editVideo(capturedFilePath);
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.repeat, color: Colors.white),
                  onPressed: () {
                    setState(() {
                      Navigator.pop(context);
                      capturedFilePath = ''; // Clears the captured video
                      _isEditing = false; // Exit editing mode (if active)
                      _isEditingComplete = false; // Reset editing completion
                    });
                  },
                ),*/
                _buildIconButton(Icons.edit_outlined, () {
                  setState(() {
                    _isEditing = true;
                    _isEditingComplete = false;
                    //await editVideo(capturedFilePath);
                  });
                }),
                const SizedBox(height: 8),
                _buildIconButton(Icons.repeat, () {
                  setState(() {
                    Navigator.pop(context);
                    capturedFilePath = ''; // Clears the captured image
                    _isEditing = false;
                    _isEditingComplete = false;
                  });
                }),
              ],
            ),
          ),

          // Caption text input
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              // Allow dragging to dismiss keyboard
              child: Padding(
                padding: EdgeInsets.only(
                  bottom: MediaQuery.of(context).viewInsets.bottom +
                      20, // Adjust padding based on keyboard height
                  left: 20.0,
                  right: 20.0,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: _captionController,
                      decoration: InputDecoration(
                        hintText: 'Enter your caption here...',
                        hintStyle: const TextStyle(color: Colors.white54),
                        // Hint text color
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8.0),
                          // Rounded edges
                          borderSide: BorderSide(
                              color: Colors.grey), // Default border color
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8.0),
                          // Match the default border
                          borderSide: BorderSide(
                              color: Colors.white), // White border when focused
                        ),
                        filled: true,
                        fillColor: Colors.black26, // Background color
                      ),
                      style: const TextStyle(
                          color: Colors.white), // Input text color
                    ),
                    const SizedBox(height: 16),
                    // Add spacing after the TextField if needed
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
