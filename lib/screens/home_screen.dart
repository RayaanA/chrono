import 'package:better_player/better_player.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:preload_page_view/preload_page_view.dart';
import 'package:amplify_flutter/amplify_flutter.dart';
import 'dart:convert';
import '../models/feed.dart';
import '../models/ModelProvider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:cached_video_player_plus/cached_video_player_plus.dart';
import 'package:visibility_detector/visibility_detector.dart';
import 'package:amplify_api/amplify_api.dart';
import '../amplifyconfiguration.dart';
import 'package:geocoding/geocoding.dart';
import 'package:provider/provider.dart';
import '../providers/user_provider.dart';
import '../providers/location_provider.dart';

class PostWidget extends StatefulWidget {
  final dynamic data;
  final Position? location;
  const PostWidget({
    Key? key,
    required this.data,
    required this.location,
  }) : super(key: key);

  @override
  _PostWidgetState createState() => _PostWidgetState();
}

class _PostWidgetState extends State<PostWidget> {
  BetterPlayerController? _betterPlayerController;
  BetterPlayerDataSource?
      _betterPlayerDataSource; // Keep a reference to the data source
  String? profilePictureUrl;
  String _verbalLocation = "Resolving location...";
  int distance = -1;
  @override
  void initState() {
    super.initState();
    //final String id = "${widget.data['id']}";
    final key = "uploads/${widget.data['id']}";
    final url = "https://d2ucsrukrp6snt.cloudfront.net/$key";
    final isVideo = url.endsWith('.mp4');
    // Resolve location
    Position? userLocation = widget.location; /////HERERERE
    final String postLocation = widget.data['location'];
    //_resolveLocation(widget.data['location']);
    //print(widget.location);
    if (userLocation != null && postLocation.isNotEmpty) {
      distance =
          (calculateDistance(userLocation, postLocation) / 1609.344).toInt();
      _verbalLocation =
          "Distance: ${distance} miles"; // Update the verbal location
    } else {
      _verbalLocation = "Location unavailable";
    }
    if (isVideo) {
      final betterPlayerConfiguration = BetterPlayerConfiguration(
        autoPlay: false,
        looping: true,
        aspectRatio: 9 / 16,
        fit: BoxFit.contain,
        autoDispose: true,
        controlsConfiguration: BetterPlayerControlsConfiguration(
          showControls: false,
        ),
      );
      _betterPlayerDataSource = BetterPlayerDataSource(
        BetterPlayerDataSourceType.network,
        url,
        cacheConfiguration: BetterPlayerCacheConfiguration(
          useCache: true,
          preCacheSize: 10 * 1024 * 1024, // Preload first 10 MB
          maxCacheSize: 200 * 1024 * 1024, // 100 MB
          maxCacheFileSize: 15 * 1024 * 1024, // 10 MB per file
          key: "videoID_${widget.key}",
        ),
      );
      //_betterPlayerController!.preCache(_betterPlayerDataSource!);
      _betterPlayerController = BetterPlayerController(
        betterPlayerConfiguration,
        betterPlayerDataSource: _betterPlayerDataSource,
      );
    }
  }

  @override
  void dispose() {
    print("Disposing PostWidget with ID: ${widget.data['id']}");
    if (_betterPlayerController != null) {
      try {
        if (_betterPlayerDataSource != null) {
          //_betterPlayerController!.stopPreCache(_betterPlayerDataSource!);
        }
      } catch (e) {
        debugPrint("Error stopping pre-caching: $e");
      }
      _betterPlayerController!.dispose();
    }
    super.dispose();
  }

  String _abbreviateAdministrativeArea(String area) {
    // Full list of U.S. states and their abbreviations
    const abbreviations = {
      "Alabama": "AL",
      "Alaska": "AK",
      "Arizona": "AZ",
      "Arkansas": "AR",
      "California": "CA",
      "Colorado": "CO",
      "Connecticut": "CT",
      "Delaware": "DE",
      "Florida": "FL",
      "Georgia": "GA",
      "Hawaii": "HI",
      "Idaho": "ID",
      "Illinois": "IL",
      "Indiana": "IN",
      "Iowa": "IA",
      "Kansas": "KS",
      "Kentucky": "KY",
      "Louisiana": "LA",
      "Maine": "ME",
      "Maryland": "MD",
      "Massachusetts": "MA",
      "Michigan": "MI",
      "Minnesota": "MN",
      "Mississippi": "MS",
      "Missouri": "MO",
      "Montana": "MT",
      "Nebraska": "NE",
      "Nevada": "NV",
      "New Hampshire": "NH",
      "New Jersey": "NJ",
      "New Mexico": "NM",
      "New York": "NY",
      "North Carolina": "NC",
      "North Dakota": "ND",
      "Ohio": "OH",
      "Oklahoma": "OK",
      "Oregon": "OR",
      "Pennsylvania": "PA",
      "Rhode Island": "RI",
      "South Carolina": "SC",
      "South Dakota": "SD",
      "Tennessee": "TN",
      "Texas": "TX",
      "Utah": "UT",
      "Vermont": "VT",
      "Virginia": "VA",
      "Washington": "WA",
      "West Virginia": "WV",
      "Wisconsin": "WI",
      "Wyoming": "WY",
    };

    return abbreviations[area] ?? area; // Use abbreviation if available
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
          String? locality = placemark.locality;
          String? administrativeArea = placemark.administrativeArea;
          // Remove "Township" from locality if present
          if (locality != null && locality.endsWith("Township")) {
            locality = locality.replaceAll(RegExp(r"\s*Township$"), "").trim();
          }

          // Abbreviate administrative area if possible
          if (administrativeArea != null && administrativeArea.length > 2) {
            administrativeArea =
                _abbreviateAdministrativeArea(administrativeArea);
          }

          if (locality != null && administrativeArea != null) {
            // If locality and administrative area are available
            verbalLocation = '$locality, $administrativeArea';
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

  double calculateDistance(Position userPosition, String targetCoordinates) {
    try {
      // Parse the targetCoordinates string into latitude and longitude
      final parts = targetCoordinates.split(',');
      if (parts.length != 2) {
        throw FormatException(
            'Invalid target coordinates format. Expected "latitude,longitude".');
      }

      final double targetLatitude = double.parse(parts[0].trim());
      final double targetLongitude = double.parse(parts[1].trim());
      // Debug: Print parsed target coordinates
      //print('Target coordinates: Latitude: $targetLatitude, Longitude: $targetLongitude');

      // Debug: Print user's coordinates
      //print('User coordinates: Latitude: ${userPosition.latitude}, Longitude: ${userPosition.longitude}');

      // Calculate the distance using Geolocator's distanceBetween method
      return Geolocator.distanceBetween(
        userPosition.latitude,
        userPosition.longitude,
        targetLatitude,
        targetLongitude,
      );
    } catch (e) {
      print('Error calculating distance: $e');
      return -1; // Return -1 to indicate an error
    }
  }

  Future<void> fetchUserData() async {
    try {
      final ownerId = widget.data['owner'].split('::').first;
      if (ownerId == null) {
        print('No user is logged in.');
        return;
      }
      print(ownerId);
      const String query = '''
      query GetUser(\$id: ID!) {
        getUser(id: \$id) {
          profilePictureUrl
        }
      }
      ''';

      final response = await Amplify.API
          .query(
            request: GraphQLRequest<String>(
              document: query,
              variables: {'id': ownerId},
              authorizationMode: APIAuthorizationType.userPools,
            ),
          )
          .response;
      if (response.data != null) {
        final url = jsonDecode(response.data!);
        print(response.data);
        setState(() {
          profilePictureUrl = url['getUser']['profilePictureUrl'];
        });
      } else {
        throw Exception('No feed record found for the user.');
      }
    } catch (e) {
      print('Error fetching feed data: $e');
    }
  }

  void _handleVisibilityChangedPauseandPlay(bool isVisible) {
    if (isVisible &&
        _betterPlayerController != null &&
        _betterPlayerController!.isVideoInitialized() != null) {
      _betterPlayerController!.play();
    } else {
      _betterPlayerController?.pause();
    }
  }

  void _handleVisibilityChangedAudio(bool isVisible) {
    if (isVisible &&
        _betterPlayerController != null &&
        _betterPlayerController!.isVideoInitialized() != null) {
      _betterPlayerController!.setVolume(1.0);
    } else {
      _betterPlayerController?.setVolume(0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final key = "uploads/${widget.data['id']}";
    final url = "https://d2ucsrukrp6snt.cloudfront.net/$key";
    final isVideo = url.endsWith('.mp4');
    return VisibilityDetector(
      key: widget.key!,
      onVisibilityChanged: (info) {
        _handleVisibilityChangedPauseandPlay(info.visibleFraction > 0.4);
        _handleVisibilityChangedAudio(info.visibleFraction > 0.6);
      },
      child: Container(
        width: double.infinity,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            // Media (video or image)
            AspectRatio(
              aspectRatio: 9 / 16,
              child: Stack(
                children: [
                  // Media content
                  isVideo
                      ? (_betterPlayerController != null &&
                              _betterPlayerController!.isVideoInitialized() ==
                                  true)
                          ? BetterPlayer(controller: _betterPlayerController!)
                          : const Center(
                              child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ))
                      : CachedNetworkImage(
                          imageUrl: url,
                          width: double.infinity,
                          fit: BoxFit.contain,
                          placeholder: (context, url) => const Center(
                              child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          )),
                          errorWidget: (context, url, error) =>
                              const Icon(Icons.error),
                        ),
                  // Caption and owner overlay
                  Positioned(
                    bottom: 10,
                    left: 10,
                    right: 10,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.data['owner']?.split('::').last ?? "Unknown",
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            shadows: [
                              Shadow(
                                offset: Offset(1.0, 1.0),
                                blurRadius: 3.0,
                                color: Colors.black,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(
                            height: 4.0), // Space between name and caption
                        Text(
                          widget.data['caption'] ?? "No Caption",
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.white,
                            shadows: [
                              Shadow(
                                offset: Offset(1.0, 1.0),
                                blurRadius: 3.0,
                                color: Colors.black,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    top: 10,
                    left: 10,
                    //right: 10,
                    child: CircleAvatar(
                      radius: 20, // Adjust the size as needed
                      backgroundImage: profilePictureUrl != null
                          ? NetworkImage(profilePictureUrl!)
                          : null,
                      backgroundColor: Colors.grey, // Fallback background color
                      child: profilePictureUrl == null
                          ? const Icon(
                              Icons.person,
                              color: Colors.white,
                            )
                          : null,
                    ),
                  ),
                  Positioned(
                      top: 10,
                      left: 10,
                      right: 10,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            _verbalLocation,
                            style: const TextStyle(
                              fontSize: 14,
                              color: Colors.white,
                              shadows: [
                                Shadow(
                                  offset: Offset(1.0, 1.0),
                                  blurRadius: 3.0,
                                  color: Colors.black,
                                ),
                              ],
                            ),
                          ),
                        ],
                      )),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class HomeScreen extends StatefulWidget {
  //final Position? location;
  const HomeScreen({super.key});

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<dynamic>? similarities;
  bool? isLocked;
  int currentIndex = 0;
  @override
  void initState() {
    super.initState();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Fetch feed data only once when dependencies change
    fetchFeedData();
  }

  Future<String?> getCurrentUserId() async {
    try {
      final authUser = await Amplify.Auth.getCurrentUser();
      //print(authUser);
      return "${authUser.userId}::${authUser.username}";
    } catch (e) {
      print('Error fetching user ID: \$e');
      return null;
    }
  }

  Future<void> fetchCurrentUserAttributes() async {
    try {
      final result = await Amplify.Auth.fetchUserAttributes();
      for (final element in result) {
        safePrint('key: ${element.userAttributeKey}; value: ${element.value}');
      }
    } on AuthException catch (e) {
      safePrint('Error fetching user attributes: ${e.message}');
    }
  }

  Future<void> fetchFeedData() async {
    try {
      //final ownerId = await getCurrentUserId();
      final ownerId = Provider.of<UserProvider>(context, listen: false).ownerId;
      print('DEBUG: Fetching feed for ownerId: $ownerId');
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
              authorizationMode: APIAuthorizationType.userPools,
            ),
          )
          .response;
      print('DEBUG: Feed response.data: ${response.data}');
      print('DEBUG: Feed response.errors: ${response.errors}');
      if (response.data != null) {
        final feed = jsonDecode(response.data!);
        final feedData = feed['getFeed'];
        print('DEBUG: feedData: $feedData');
        if (feedData == null) {
          print('DEBUG: getFeed returned null - no feed record found');
          setState(() {
            isLocked = true;
            similarities = [];
          });
          return;
        }
        setState(() {
          isLocked = !(feedData['check'] ?? false);
          similarities = feedData['similarities'];
          print('DEBUG: isLocked=$isLocked, similarities count=${similarities?.length}');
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

  Future<void> refreshFeed() async {
    await fetchFeedData();
  }

  @override
  Widget build(BuildContext context) {
    final location = Provider.of<LocationProvider>(context).currentPosition;
    if (isLocked == null) {
      return const Scaffold(
        body: Center(
            child: CircularProgressIndicator(
          //color: Colors.white,
          strokeWidth: 2,
        )),
      );
    }

    return Scaffold(
      body: RefreshIndicator(
        color: Colors.white,
        backgroundColor: Colors.transparent,
        strokeWidth: 2,
        onRefresh: refreshFeed,
        child: isLocked!
            ? ListView(
                children: [
                  SizedBox(
                    height: MediaQuery.of(context).size.height * 0.8,
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.lock_outline,
                            size: 100,
                            color: Colors.grey,
                          ),
                          const SizedBox(height: 24),
                          const Text(
                            'Feed Locked',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 40),
                            child: Text(
                              'Post something today to unlock your feed and discover what others are doing!',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey[400],
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                          const SizedBox(height: 32),
                          ElevatedButton.icon(
                            onPressed: () {
                              // Navigate to capture screen (index 2)
                              final appState = context.findAncestorStateOfType<State>();
                            },
                            icon: const Icon(Icons.add_a_photo, color: Colors.black),
                            label: const Text('Create Post'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: Colors.black,
                              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              )
            : (similarities == null || similarities!.isEmpty)
                ? ListView(
                    children: [
                      SizedBox(
                        height: MediaQuery.of(context).size.height * 0.8,
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.explore_outlined,
                                size: 80,
                                color: Colors.grey[600],
                              ),
                              const SizedBox(height: 16),
                              const Text(
                                'No posts yet',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Be the first to post and discover others!',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey[400],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  )
                : PreloadPageView.builder(
                    preloadPagesCount: 2,
                    scrollDirection: Axis.vertical,
                    itemCount: similarities?.length ?? 0,
                    onPageChanged: (index) {
                      setState(() {
                        currentIndex = index;
                      });
                    },
                    itemBuilder: (context, index) {
                      return PostWidget(
                        key: ValueKey(similarities![index]['id']),
                        data: similarities![index],
                        location: location,
                      );
                    },
                  ),
      ),
    );
  }
}
