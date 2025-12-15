import 'package:flutter/material.dart';
import 'package:tiktoklikescroller/tiktoklikescroller.dart';
import 'package:amplify_flutter/amplify_flutter.dart';
import 'dart:convert';
/*import '../models/feed.dart';
import '../models/ModelProvider.dart';
*/
import 'package:cached_network_image/cached_network_image.dart';
import 'package:better_player/better_player.dart';

class PostWidget extends StatelessWidget {
  final dynamic data;
  final BetterPlayerController playerController;

  const PostWidget({
    Key? key,
    required this.data,
    required this.playerController,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final key = "uploads/${data['id']}";
    final url = "https://d2ucsrukrp6snt.cloudfront.net/$key";
    final isVideo = url.endsWith('.mp4');

    if (isVideo) {
      playerController.setupDataSource(
        BetterPlayerDataSource(
          BetterPlayerDataSourceType.network,
          url,
          cacheConfiguration: BetterPlayerCacheConfiguration(
            useCache: true,
            preCacheSize: 10 * 1024 * 1024, // Preload 10 MB of video
            maxCacheSize: 100 * 1024 * 1024, // Max cache size per video
            maxCacheFileSize: 50 * 1024 * 1024, // Max cache file size
            key: data['id'], // Unique cache key for each video
          ),
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.all(8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20.0),
              child: isVideo
                  ? BetterPlayer(controller: playerController)
                  : CachedNetworkImage(
                      imageUrl: url,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      placeholder: (context, url) =>
                          const Center(child: CircularProgressIndicator()),
                      errorWidget: (context, url, error) =>
                          const Icon(Icons.error),
                    ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            data['caption'] ?? "No Caption",
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          Text(
            'Posted by: ${data['owner'] ?? "Unknown"}',
            style: const TextStyle(fontSize: 14, color: Colors.grey),
          ),
        ],
      ),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Controller swipecontroller;
  bool? isLocked;
  List<dynamic>? similarities;
  late List<BetterPlayerController> playerControllers = List.generate(
    5,
    (_) => BetterPlayerController(
      BetterPlayerConfiguration(
        autoPlay: true, /////****** */
        looping: true,
        aspectRatio: 9 / 16,
        fit: BoxFit.cover,
        autoDispose: false,
        controlsConfiguration: BetterPlayerControlsConfiguration(
          showControls: false,
        ),
      ),
    ),
  );
  int currentIndex = 0;
  final Map<int, Widget> _preloadedWidgets = {};
  @override
  void initState() {
    super.initState();
    swipecontroller = Controller()
      ..addListener((event) => _handleScrollEvent(event));
    fetchFeedData();
  }

  @override
  void dispose() {
    for (var controller in playerControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<String?> getCurrentUserId() async {
    try {
      final authUser = await Amplify.Auth.getCurrentUser();
      return "${authUser.userId}::${authUser.username}";
    } catch (e) {
      print('Error fetching user ID: $e');
      return null;
    }
  }

  Future<void> fetchFeedData() async {
    try {
      final ownerId = await getCurrentUserId();
      if (ownerId == null) {
        print('No user is logged in.');
        return;
      }

      const String query = '''
      query GetFeed(\$id: ID!) {
        getFeed(id: \$id) {
          check
          similarities {
            id
            similarity
            caption
            link
            location
            owner
          }
        }
      }
      ''';

      final response = await Amplify.API
          .query(
            request: GraphQLRequest<String>(
              document: query,
              variables: {'id': ownerId},
            ),
          )
          .response;

      if (response.data != null) {
        final feed = jsonDecode(response.data!);
        setState(() {
          isLocked = !(feed['getFeed']['check'] ?? false);
          similarities = feed['getFeed']['similarities'];
        });
      } else {
        throw Exception('No feed record found for the user.');
      }
    } catch (e) {
      print('Error fetching feed data: $e');
      setState(() {
        isLocked = true;
        similarities = [];
      });
    }
  }

  void _handleScrollEvent(ScrollEvent event) {
    if (event is ScrollSuccess && event.pageNo != null) {
      int currentPage = event.pageNo!;
      _updateActiveAndPreloadPosts(currentPage);
      setState(() {}); // Ensure changes are reflected in the UI
    }
  }

  void _updateActiveAndPreloadPosts(int newPage) {
    if (similarities == null || similarities!.isEmpty) return;

    // Define preload range
    int start = newPage - 2;
    int end = newPage + 2;

    // Handle controllers and preloaded widgets
    for (int i = 0; i < similarities!.length; i++) {
      final controllerIndex = i % 5;

      if (i < start || i > end) {
        // Out of range - pause controller and disconnect data source
        if (_preloadedWidgets.containsKey(i)) {
          playerControllers[controllerIndex].pause();

          // Disconnect data source
          playerControllers[controllerIndex].setupDataSource(
            BetterPlayerDataSource(
              BetterPlayerDataSourceType.memory, // Dummy data source
              '',
            ),
          );
          _preloadedWidgets.remove(i);
        }
      } else if (!_preloadedWidgets.containsKey(i)) {
        // In range - preload post and assign controller
        final data = similarities![i];
        final url =
            "https://d2ucsrukrp6snt.cloudfront.net/uploads/${data['id']}";
        final dataSource = BetterPlayerDataSource(
          BetterPlayerDataSourceType.network,
          url,
          cacheConfiguration: BetterPlayerCacheConfiguration(
            useCache: true,
            preCacheSize: 10 * 1024 * 1024,
            maxCacheSize: 100 * 1024 * 1024,
            maxCacheFileSize: 50 * 1024 * 1024,
            key: data['id'],
          ),
        );

        playerControllers[controllerIndex].setupDataSource(dataSource);

        _preloadedWidgets[i] = PostWidget(
          data: data,
          playerController: playerControllers[controllerIndex],
        );
      }
    }

    // Pause the previously active controller
    int oldControllerIndex = currentIndex % 5;
    if (playerControllers[oldControllerIndex].isPlaying() == true) {
      playerControllers[oldControllerIndex].pause();
    }

    // Play the new active controller
    int newControllerIndex = newPage % 5;
    playerControllers[newControllerIndex].play();

    // Update the current active index
    currentIndex = newPage;
  }

  void clearAllCache() async {
    for (var controller in playerControllers) {
      await controller.clearCache();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLocked == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Home Screen',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.black,
      ),
      body: isLocked!
          ? Center(
              child: Icon(
                Icons.lock,
                size: 150,
                color: Colors.grey,
              ),
            )
          : TikTokStyleFullPageScroller(
              contentSize: similarities?.length ?? 0,
              controller: swipecontroller,
              swipePositionThreshold: 0.2,
              swipeVelocityThreshold: 2000,
              animationDuration: const Duration(milliseconds: 400),
              builder: (context, index) {
                return _preloadedWidgets[index] ??
                    PostWidget(
                      data: similarities![index],
                      playerController: playerControllers[index % 5],
                    );
              },
            ),
    );
  }
}
