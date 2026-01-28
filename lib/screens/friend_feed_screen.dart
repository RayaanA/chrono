import 'package:flutter/material.dart';
import 'package:amplify_flutter/amplify_flutter.dart';
import 'package:better_player/better_player.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:preload_page_view/preload_page_view.dart';
import 'package:visibility_detector/visibility_detector.dart';
import 'dart:convert';

class FriendFeedScreen extends StatefulWidget {
  final String friendId;
  final String friendUsername;

  const FriendFeedScreen({
    super.key,
    required this.friendId,
    required this.friendUsername,
  });

  @override
  _FriendFeedScreenState createState() => _FriendFeedScreenState();
}

class _FriendFeedScreenState extends State<FriendFeedScreen> {
  List<dynamic>? posts;
  bool isLoading = true;
  String? errorMessage;
  int currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _fetchFriendPosts();
  }

  Future<void> _fetchFriendPosts() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      // The friendId from Friend model is the owner (userId::username format)
      // But we need to query by the actual owner field which includes both

      // First try to get posts where owner contains the friendId
      final response = await Amplify.API
          .query(
            request: GraphQLRequest<String>(
              document: '''
              query ListPosts {
                listPosts(filter: { owner: { contains: "${widget.friendId}" } }) {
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
              ''',
              authorizationMode: APIAuthorizationType.userPools,
            ),
          )
          .response;

      if (response.data != null) {
        final data = jsonDecode(response.data!);
        final items = data['listPosts']['items'] as List;
        // Sort by createdAt descending
        items.sort((a, b) {
          final aDate = a['createdAt'] ?? '';
          final bDate = b['createdAt'] ?? '';
          return bDate.compareTo(aDate);
        });

        setState(() {
          posts = items;
          isLoading = false;
        });
      } else {
        setState(() {
          posts = [];
          isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('Error fetching friend posts: $e');
      setState(() {
        errorMessage = 'Failed to load posts';
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.black.withOpacity(0.5),
        elevation: 0,
        title: Text(
          '@${widget.friendUsername}',
          style: const TextStyle(color: Colors.white),
        ),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
          : errorMessage != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(errorMessage!, style: TextStyle(color: Colors.grey[400])),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _fetchFriendPosts,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                )
              : posts == null || posts!.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.camera_alt_outlined, size: 64, color: Colors.grey[600]),
                          const SizedBox(height: 16),
                          Text(
                            '${widget.friendUsername} hasn\'t posted yet',
                            style: const TextStyle(color: Colors.white, fontSize: 16),
                          ),
                        ],
                      ),
                    )
                  : PreloadPageView.builder(
                      preloadPagesCount: 2,
                      scrollDirection: Axis.vertical,
                      itemCount: posts!.length,
                      onPageChanged: (index) {
                        setState(() {
                          currentIndex = index;
                        });
                      },
                      itemBuilder: (context, index) {
                        return FriendPostItem(
                          key: ValueKey(posts![index]['id']),
                          data: posts![index],
                          username: widget.friendUsername,
                        );
                      },
                    ),
    );
  }
}

class FriendPostItem extends StatefulWidget {
  final dynamic data;
  final String username;

  const FriendPostItem({
    super.key,
    required this.data,
    required this.username,
  });

  @override
  _FriendPostItemState createState() => _FriendPostItemState();
}

class _FriendPostItemState extends State<FriendPostItem> {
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

            // Bottom overlay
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
