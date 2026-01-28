import 'dart:io';

import 'package:amplify_flutter/amplify_flutter.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pro_image_editor/modules/main_editor/main_editor.dart';
import 'package:provider/provider.dart';

import '../../app.dart';
import '../../providers/user_provider.dart';

class ImagePreviewScreen extends StatefulWidget {
  final String capturedFilePath;
  final String action;
  //final VoidCallback onClose;
  final String location;

  const ImagePreviewScreen({
    super.key,
    required this.capturedFilePath,
    required this.action,
    //required this.onClose,
    required this.location,
  });

  @override
  _ImagePreviewScreenState createState() => _ImagePreviewScreenState();
}

class _ImagePreviewScreenState extends State<ImagePreviewScreen> {
  bool _isEditing = false;
  bool _isEditingComplete = false;
  bool _isPosting = false;
  late String capturedFilePath;
  final TextEditingController _captionController = TextEditingController();

  @override
  void initState() {
    super.initState();
    capturedFilePath = widget.capturedFilePath;
  }

  Future<String> _saveEditedImage(Uint8List bytes) async {
    final Directory extDir = await getApplicationDocumentsDirectory();
    final String filePath =
        '${extDir.path}/${DateTime.now().millisecondsSinceEpoch}.jpg';
    return compute(_writeImageFile, {'path': filePath, 'bytes': bytes});
  }

  static Future<String> _writeImageFile(Map<String, dynamic> args) async {
    final file = File(args['path'] as String);
    await file.writeAsBytes(args['bytes'] as Uint8List);
    return file.path;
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

    // Upload the file to S3
    final s3Path = await uploadFileToS3(filePath);
    if (s3Path != null) {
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
    final ownerId = Provider.of<UserProvider>(context, listen: false).ownerId;
    final createPostInput = {
      'id': name,
      'owner': ownerId,
      'action': widget.action,
      'caption': caption,
      'location': widget.location,
    };

    try {
      final request = GraphQLRequest<String>(
        document: '''mutation CreatePost(\$input: CreatePostInput!) {
        createPost(input: \$input) {
          id
          owner
          action
          caption
          location
          createdAt
        }
      }''',
        variables: {'input': createPostInput},
        authorizationMode: APIAuthorizationType.userPools,
      );

      final response = await Amplify.API.mutate(request: request).response;
      debugPrint('Mutation Response: ${response.data}');
      if (response.errors.isNotEmpty) {
        debugPrint('Mutation Errors: ${response.errors}');
      }
    } catch (e) {
      debugPrint('Error saving post metadata: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isEditing && !_isEditingComplete) {
      return Scaffold(
        resizeToAvoidBottomInset: false,
        body: ProImageEditor.file(
          File(capturedFilePath),
          onImageEditingComplete: (Uint8List editedBytes) async {
            debugPrint("onImageEditingComplete triggered with edited image.");
            final path = await _saveEditedImage(editedBytes);
            setState(() {
              capturedFilePath = path;
              _isEditingComplete = true;
              _isEditing = false;
            });
          },
          onCloseEditor: () {
            debugPrint("onCloseEditor triggered.");
            setState(() {
              _isEditing = false;
            });
          },
        ),
      );
    }

    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Stack(
        children: [
          if (capturedFilePath.isNotEmpty)
            Center(
              child: ClipRRect(
                borderRadius: BorderRadius.all(Radius.circular(20.0)),
                child: Image.file(
                  File(capturedFilePath),
                  fit: BoxFit.cover,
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
                  MaterialPageRoute(
                      builder: (context) =>
                          App()), // Replace with your HomeScreen
                  (Route<dynamic> route) =>
                      false, // Removes all previous routes
                );
              },
            ),
          ),
          Positioned(
            top: MediaQuery.of(context).padding.top + 10,
            right: 10,
            child: _isPosting
                ? const Padding(
                    padding: EdgeInsets.all(12),
                    child: SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    ),
                  )
                : IconButton(
                    icon: const Icon(Icons.send, color: Colors.white),
                    onPressed: () async {
                      setState(() {
                        _isPosting = true;
                      });

                      await _submitPost();

                      if (!mounted) return;

                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Post shared! Your feed will update soon.'),
                          duration: Duration(seconds: 2),
                        ),
                      );

                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (context) => App()),
                        (Route<dynamic> route) => false,
                      );
                    },
                  ),
          ),
          Positioned(
            top: MediaQuery.of(context).padding.top + 100,
            right: 16,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildIconButton(Icons.edit_outlined, () {
                  setState(() {
                    _isEditing = true;
                    _isEditingComplete = false;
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
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              child: Padding(
                padding: EdgeInsets.only(
                  bottom: MediaQuery.of(context).viewInsets.bottom + 20,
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
                      style: const TextStyle(color: Colors.white),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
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
}
