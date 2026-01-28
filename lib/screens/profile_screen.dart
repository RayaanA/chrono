import 'package:flutter/material.dart';
import 'package:amplify_flutter/amplify_flutter.dart';
import 'package:provider/provider.dart';
import 'package:better_player/better_player.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:image_picker/image_picker.dart';
import 'package:preload_page_view/preload_page_view.dart';
import 'package:visibility_detector/visibility_detector.dart';
import 'dart:convert';
import '../app.dart';
import '../providers/user_provider.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  _ProfileScreenState createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  List<dynamic>? userPosts;
  int friendCount = 0;
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    fetchUserPosts();
    fetchFriendCount();
  }

  Future<void> fetchFriendCount() async {
    try {
      final ownerId = Provider.of<UserProvider>(context, listen: false).ownerId;
      if (ownerId == null) return;

      // Get accepted friends where user is initiator
      final sentResponse = await Amplify.API
          .query(
            request: GraphQLRequest<String>(
              document: '''
              query ListFriends(\$userId: ID!) {
                listFriends(filter: { userId: { eq: \$userId }, status: { eq: "accepted" } }) {
                  items { userId }
                }
              }
              ''',
              variables: {'userId': ownerId},
              authorizationMode: APIAuthorizationType.userPools,
            ),
          )
          .response;

      // Get accepted friends where user is receiver
      final receivedResponse = await Amplify.API
          .query(
            request: GraphQLRequest<String>(
              document: '''
              query FriendsByFriendId(\$friendId: ID!) {
                friendsByFriendIdAndStatus(friendId: \$friendId, status: { eq: "accepted" }) {
                  items { userId }
                }
              }
              ''',
              variables: {'friendId': ownerId},
              authorizationMode: APIAuthorizationType.userPools,
            ),
          )
          .response;

      int count = 0;
      if (sentResponse.data != null) {
        final data = jsonDecode(sentResponse.data!);
        count += (data['listFriends']['items'] as List).length;
      }
      if (receivedResponse.data != null) {
        final data = jsonDecode(receivedResponse.data!);
        count += (data['friendsByFriendIdAndStatus']['items'] as List).length;
      }

      setState(() {
        friendCount = count;
      });
    } catch (e) {
      debugPrint('Error fetching friend count: $e');
    }
  }

  Future<void> fetchUserPosts() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final ownerId = Provider.of<UserProvider>(context, listen: false).ownerId;

      if (ownerId == null) {
        throw Exception('Not logged in');
      }

      const String query = '''
      query ListPosts(\$owner: String!) {
        listPosts(filter: { owner: { eq: \$owner } }) {
          items {
            id
            caption
            location
            action
            owner
            createdAt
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
        final posts = data['listPosts']['items'] as List;
        // Sort by createdAt descending (newest first)
        posts.sort((a, b) {
          final aDate = a['createdAt'] ?? '';
          final bDate = b['createdAt'] ?? '';
          return bDate.compareTo(aDate);
        });
        setState(() {
          userPosts = posts;
          isLoading = false;
        });
      } else {
        setState(() {
          userPosts = [];
          isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('Error fetching user posts: $e');
      setState(() {
        errorMessage = 'Failed to load posts';
        isLoading = false;
      });
    }
  }

  Future<void> _logout(BuildContext context) async {
    try {
      await Amplify.Auth.signOut();
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const App()),
        (route) => false,
      );
    } catch (e) {
      debugPrint('Error signing out: $e');
    }
  }

  Future<void> _updateProfilePicture(BuildContext context) async {
    final ImagePicker picker = ImagePicker();
    final userProvider = Provider.of<UserProvider>(context, listen: false);

    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    if (image == null) return;

    try {
      final imageUrl = await userProvider.uploadProfilePicture(image);
      await userProvider.updateUserData({
        CognitoUserAttributeKey.picture: imageUrl,
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Profile picture updated!")),
      );
    } catch (e) {
      debugPrint("Error updating profile picture: $e");
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Failed to update profile picture")),
      );
    }
  }

  void _openPostViewer(int initialIndex) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProfilePostViewer(
          posts: userPosts!,
          initialIndex: initialIndex,
          username: Provider.of<UserProvider>(context, listen: false).preferredUsername ?? 'User',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);
    final username = userProvider.username ?? 'Unknown';
    final profilePictureUrl = userProvider.profilePictureUrl;
    final preferredUsername = userProvider.preferredUsername ?? username;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          preferredUsername,
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.black,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: () => _logout(context),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: fetchUserPosts,
        color: Colors.white,
        backgroundColor: Colors.black,
        child: CustomScrollView(
          slivers: [
            // Profile Header
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    // Avatar and Stats Row
                    Row(
                      children: [
                        // Profile Picture
                        GestureDetector(
                          onTap: () => _updateProfilePicture(context),
                          child: Stack(
                            children: [
                              CircleAvatar(
                                radius: 45,
                                backgroundColor: Colors.grey[800],
                                backgroundImage: profilePictureUrl != null
                                    ? NetworkImage(profilePictureUrl)
                                    : null,
                                child: profilePictureUrl == null
                                    ? const Icon(Icons.person, size: 45, color: Colors.white)
                                    : null,
                              ),
                              Positioned(
                                bottom: 0,
                                right: 0,
                                child: Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.edit, size: 14, color: Colors.black),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 24),
                        // Stats
                        Expanded(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              _buildStatColumn(userPosts?.length.toString() ?? '0', 'Posts'),
                              _buildStatColumn(friendCount.toString(), 'Friends'),
                              _buildStatColumn('0', 'Likes'),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    // Username
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        '@$username',
                        style: TextStyle(
                          color: Colors.grey[400],
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Divider
            const SliverToBoxAdapter(
              child: Divider(color: Colors.grey, height: 1),
            ),

            // Posts Grid
            if (isLoading)
              const SliverFillRemaining(
                child: Center(
                  child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                ),
              )
            else if (errorMessage != null)
              SliverFillRemaining(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.error_outline, size: 48, color: Colors.grey[600]),
                      const SizedBox(height: 16),
                      Text(errorMessage!, style: TextStyle(color: Colors.grey[400])),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: fetchUserPosts,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              )
            else if (userPosts == null || userPosts!.isEmpty)
              SliverFillRemaining(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.camera_alt_outlined, size: 64, color: Colors.grey[600]),
                      const SizedBox(height: 16),
                      const Text(
                        'No posts yet',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Share your first moment!',
                        style: TextStyle(color: Colors.grey[400]),
                      ),
                    ],
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.all(2),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 2,
                    mainAxisSpacing: 2,
                    childAspectRatio: 9 / 16,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final post = userPosts![index];
                      final thumbnailUrl = "https://d2ucsrukrp6snt.cloudfront.net/uploads/${post['id']}";
                      final isVideo = post['id'].toString().endsWith('.mp4');

                      return GestureDetector(
                        onTap: () => _openPostViewer(index),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            CachedNetworkImage(
                              imageUrl: thumbnailUrl,
                              fit: BoxFit.cover,
                              placeholder: (context, url) => Container(
                                color: Colors.grey[900],
                                child: const Center(
                                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                ),
                              ),
                              errorWidget: (context, url, error) => Container(
                                color: Colors.grey[900],
                                child: const Icon(Icons.image_not_supported, color: Colors.white),
                              ),
                            ),
                            // Video indicator
                            if (isVideo)
                              Positioned(
                                top: 8,
                                right: 8,
                                child: Icon(Icons.play_circle_outline, color: Colors.white, size: 24),
                              ),
                            // Activity label
                            Positioned(
                              bottom: 8,
                              left: 8,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: Colors.black.withOpacity(0.7),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  post['action'] ?? '',
                                  style: const TextStyle(fontSize: 10, color: Colors.white),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                    childCount: userPosts!.length,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatColumn(String count, String label) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          count,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[400],
          ),
        ),
      ],
    );
  }
}


/// Full-screen TikTok-style post viewer for profile
class ProfilePostViewer extends StatefulWidget {
  final List<dynamic> posts;
  final int initialIndex;
  final String username;

  const ProfilePostViewer({
    super.key,
    required this.posts,
    required this.initialIndex,
    required this.username,
  });

  @override
  _ProfilePostViewerState createState() => _ProfilePostViewerState();
}

class _ProfilePostViewerState extends State<ProfilePostViewer> {
  late PreloadPageController _pageController;
  late int currentIndex;

  @override
  void initState() {
    super.initState();
    currentIndex = widget.initialIndex;
    _pageController = PreloadPageController(initialPage: widget.initialIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          '${currentIndex + 1} / ${widget.posts.length}',
          style: const TextStyle(color: Colors.white, fontSize: 14),
        ),
        centerTitle: true,
      ),
      body: PreloadPageView.builder(
        controller: _pageController,
        preloadPagesCount: 2,
        scrollDirection: Axis.vertical,
        itemCount: widget.posts.length,
        onPageChanged: (index) {
          setState(() {
            currentIndex = index;
          });
        },
        itemBuilder: (context, index) {
          return ProfilePostItem(
            key: ValueKey(widget.posts[index]['id']),
            data: widget.posts[index],
            username: widget.username,
          );
        },
      ),
    );
  }
}


/// Individual post item in the profile viewer
class ProfilePostItem extends StatefulWidget {
  final dynamic data;
  final String username;

  const ProfilePostItem({
    super.key,
    required this.data,
    required this.username,
  });

  @override
  _ProfilePostItemState createState() => _ProfilePostItemState();
}

class _ProfilePostItemState extends State<ProfilePostItem> {
  BetterPlayerController? _videoController;
  bool _isVideo = false;

  @override
  void initState() {
    super.initState();
    final url = "https://d2ucsrukrp6snt.cloudfront.net/uploads/${widget.data['id']}";
    _isVideo = url.endsWith('.mp4');

    if (_isVideo) {
      _initializeVideo(url);
    }
  }

  void _initializeVideo(String url) {
    final config = BetterPlayerConfiguration(
      autoPlay: false,
      looping: true,
      aspectRatio: 9 / 16,
      fit: BoxFit.contain,
      controlsConfiguration: const BetterPlayerControlsConfiguration(
        showControls: false,
      ),
    );

    final dataSource = BetterPlayerDataSource(
      BetterPlayerDataSourceType.network,
      url,
      cacheConfiguration: BetterPlayerCacheConfiguration(
        useCache: true,
        maxCacheSize: 100 * 1024 * 1024,
        maxCacheFileSize: 20 * 1024 * 1024,
      ),
    );

    _videoController = BetterPlayerController(config, betterPlayerDataSource: dataSource);
  }

  @override
  void dispose() {
    _videoController?.dispose();
    super.dispose();
  }

  void _onVisibilityChanged(VisibilityInfo info) {
    if (_videoController == null) return;

    if (info.visibleFraction > 0.5) {
      _videoController!.play();
      _videoController!.setVolume(1.0);
    } else {
      _videoController!.pause();
      _videoController!.setVolume(0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final url = "https://d2ucsrukrp6snt.cloudfront.net/uploads/${widget.data['id']}";

    return VisibilityDetector(
      key: Key(widget.data['id']),
      onVisibilityChanged: _onVisibilityChanged,
      child: Container(
        color: Colors.black,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Media
            Center(
              child: AspectRatio(
                aspectRatio: 9 / 16,
                child: _isVideo
                    ? (_videoController != null
                        ? BetterPlayer(controller: _videoController!)
                        : const Center(child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)))
                    : CachedNetworkImage(
                        imageUrl: url,
                        fit: BoxFit.contain,
                        placeholder: (context, url) => const Center(
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                        ),
                        errorWidget: (context, url, error) => const Icon(Icons.error, color: Colors.white),
                      ),
              ),
            ),

            // Bottom overlay with caption and action
            Positioned(
              bottom: 80,
              left: 16,
              right: 80,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '@${widget.username}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      shadows: [Shadow(offset: Offset(1, 1), blurRadius: 3, color: Colors.black)],
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (widget.data['caption'] != null && widget.data['caption'].isNotEmpty)
                    Text(
                      widget.data['caption'],
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        shadows: [Shadow(offset: Offset(1, 1), blurRadius: 3, color: Colors.black)],
                      ),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                  const SizedBox(height: 8),
                  if (widget.data['action'] != null)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        widget.data['action'],
                        style: const TextStyle(color: Colors.white, fontSize: 12),
                      ),
                    ),
                ],
              ),
            ),

            // Right side actions
            Positioned(
              bottom: 100,
              right: 16,
              child: Column(
                children: [
                  _buildActionButton(Icons.favorite_border, '0'),
                  const SizedBox(height: 20),
                  _buildActionButton(Icons.chat_bubble_outline, '0'),
                  const SizedBox(height: 20),
                  _buildActionButton(Icons.share, ''),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton(IconData icon, String label) {
    return Column(
      children: [
        Icon(icon, color: Colors.white, size: 32),
        if (label.isNotEmpty)
          Text(
            label,
            style: const TextStyle(color: Colors.white, fontSize: 12),
          ),
      ],
    );
  }
}
