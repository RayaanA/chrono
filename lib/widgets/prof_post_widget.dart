import 'package:better_player/better_player.dart';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:visibility_detector/visibility_detector.dart';
import 'package:geocoding/geocoding.dart';
import 'package:provider/provider.dart';
import '../providers/location_provider.dart';

class ProfPostWidget extends StatefulWidget {
  final dynamic data;
  final String? username;
  const ProfPostWidget({
    Key? key,
    required this.data,
    required this.username,
  }) : super(key: key);

  @override
  _PostWidgetState createState() => _PostWidgetState();
}

class _PostWidgetState extends State<ProfPostWidget> {
  BetterPlayerController? _betterPlayerController;
  BetterPlayerDataSource?
      _betterPlayerDataSource; // Keep a reference to the data source
  String? profilePictureUrl;
  String _verbalLocation = "Resolving location...";
  @override
  void initState() {
    super.initState();
    final key = "uploads/${widget.data['id']}";
    final url = "https://d2ucsrukrp6snt.cloudfront.net/$key";
    final isVideo = url.endsWith('.mp4');
    _resolveLocation(widget.data['location']);
    print(url);
    if (isVideo) {
      final betterPlayerConfiguration = BetterPlayerConfiguration(
        autoPlay: false, //FIX THIS MAKE FALSE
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
      // Handle both "lat,lng" and "lat, lng" formats
      final parts = location.replaceAll(' ', '').split(',');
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
    if (isVideo) {
      final controllerInitialized =
          _betterPlayerController?.isVideoInitialized() ?? false;
      print('BetterPlayerController initialized: $controllerInitialized');
    }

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
          mainAxisAlignment: MainAxisAlignment.center,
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
                          widget.username ?? "Unknown User",
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            decoration: TextDecoration.none,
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
                            decoration: TextDecoration.none,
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
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () {
                        Navigator.of(context)
                            .pop(); // This will pop the current screen and go back to the previous screen
                      },
                      iconSize: 30, // Adjust size as needed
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
                              decoration: TextDecoration.none,
                              /*
                              shadows: [
                                Shadow(
                                  offset: Offset(1.0, 1.0),
                                  blurRadius: 3.0,
                                  color: Colors.black,
                                ),
                              ],*/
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
