import 'package:chrono/app.dart';
import 'package:flutter/material.dart';
import 'package:amplify_flutter/amplify_flutter.dart';
import 'package:provider/provider.dart';
import '../providers/user_provider.dart';
import 'dart:convert';
import 'package:image_picker/image_picker.dart';
import '../widgets/prof_post_widget.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  _ProfileScreenState createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  List<dynamic>? userPosts = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchUserPosts();
  }

  Future<void> fetchUserPosts() async {
    try {
      // Get ownerId from UserProvider
      final ownerId = Provider.of<UserProvider>(context, listen: false).ownerId;

      if (ownerId == null) {
        throw Exception('Owner ID is null. Unable to fetch posts.');
      }

      // GraphQL query with ownerId filter
      const String query = '''
      query ListPosts(\$owner: String!) {
        listPosts(filter: { owner: { eq: \$owner } }) {
          items {
            id
            caption
            location
            action
          }
        }
      }
      ''';

      final response = await Amplify.API
          .query(
            request: GraphQLRequest<String>(
              document: query,
              variables: {'owner': ownerId},
              authorizationMode: APIAuthorizationType.userPools,
            ),
          )
          .response;

      if (response.data != null) {
        final data = jsonDecode(response.data!);
        setState(() {
          userPosts = data['listPosts']['items'];
          isLoading = false;
        });
      } else {
        throw Exception('No posts found for the user.');
      }
    } catch (e) {
      print('Error fetching user posts: $e');
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> _logout(BuildContext context) async {
    try {
      await Amplify.Auth.signOut();
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const App()),
      );
    } catch (e) {
      print('Error signing out: $e');
    }
  }

  Future<void> _updateProfilePicture(BuildContext context) async {
    final ImagePicker picker = ImagePicker();
    final userProvider = Provider.of<UserProvider>(context, listen: false);

    // Select image from gallery
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);

    if (image == null) {
      return; // User canceled the operation
    }

    try {
      // Upload the image to S3 and update Cognito
      final imageUrl = await userProvider.uploadProfilePicture(image);
      await userProvider.updateUserData({
        CognitoUserAttributeKey.picture: imageUrl,
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Profile picture updated successfully!")),
      );
    } catch (e) {
      print("Error updating profile picture: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Failed to update profile picture.")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);
    final username = userProvider.username ?? 'Unknown User';
    final profilePictureUrl = userProvider.profilePictureUrl;
    final preferredUsername = userProvider.preferredUsername ?? 'Unknown User';
    return Scaffold(
      appBar: AppBar(
        title: Text(
          preferredUsername,
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.black,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: () => _logout(context),
          ),
        ],
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(
                strokeWidth: 2,
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Profile Icon and Username
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      GestureDetector(
                        onTap: () => _updateProfilePicture(context),
                        child: CircleAvatar(
                          radius: 50,
                          backgroundColor: Colors.grey[300],
                          backgroundImage: profilePictureUrl != null
                              ? NetworkImage(profilePictureUrl)
                              : null,
                          child: userProvider.profilePictureUrl == null
                              ? const Icon(Icons.person,
                                  size: 50, color: Colors.white)
                              : null,
                        ),
                      ),
                      const SizedBox(height: 10),
                      // Username
                      Text(
                        username,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(color: Colors.grey),
                // Posts Grid
                Expanded(
                  child: GridView.builder(
                    padding: const EdgeInsets.all(10),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                    ),
                    itemCount: userPosts!.length,
                    itemBuilder: (context, index) {
                      final post = userPosts![index];
                      final thumbnailUrl =
                          "https://d2ucsrukrp6snt.cloudfront.net/uploads/${post["id"]}";
                      //post['action']; // Assuming `action` holds the URL
                      print('Image URL: $thumbnailUrl'); // Debugging the URL
                      return GestureDetector(
                        onTap: () {
                          print(post);
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ProfPostWidget(
                                  key: ValueKey(post!['id']),
                                  data: post!,
                                  username: preferredUsername),
                            ),
                          );
                        },
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8.0),
                          child: Image.network(
                            thumbnailUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                color: Colors.grey,
                                child: const Icon(
                                  Icons.image_not_supported,
                                  color: Colors.white,
                                ),
                              );
                            },
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }
}
