import 'package:flutter/material.dart';
import 'package:amplify_flutter/amplify_flutter.dart';
import 'dart:convert';
import '../models/feed.dart';
import '../models/ModelProvider.dart';
import 'package:amplify_api/amplify_api.dart';
import 'package:amplify_storage_s3/amplify_storage_s3.dart';
import 'package:cached_network_image/cached_network_image.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool? isLocked; // To track if the home screen should be locked
  List<dynamic>? similarities; // To store the similarities list
  Map<String, String>? signedUrls = {}; // Cache for signed URLs
  bool isFetchingNextPosts =
      false; // To track if fetching the next batch is in progress

  @override
  void initState() {
    super.initState();
    fetchFeedData();
  }

  Future<String?> getCurrentUserId() async {
    try {
      final authUser = await Amplify.Auth.getCurrentUser();
      final username = authUser.username; // Retrieve username.
      final userId = authUser.userId; // Retrieve user ID.
      return "$userId::$username"; // Concatenate with ::username.
    } catch (e) {
      print('Error fetching user ID: $e');
      return null;
    }
  }

  Future<String> getSignedUrl(String key) async {
    try {
      final url =
          await Amplify.Storage.getUrl(path: StoragePath.fromString(key))
              .result;
      return url.url.toString();
    } catch (e) {
      print('Error generating signed URL: $e');
      return '';
    }
  }

  Future<void> fetchSignedUrls(List<dynamic> items) async {
    try {
      final urls = await Future.wait(items.map((item) async {
        final key = "uploads/${item['id']}";
        final url = await getSignedUrl(key);
        return MapEntry(item['id'] as String, url);
      }));
      setState(() {
        signedUrls = Map.fromEntries(urls);
      });
    } catch (e) {
      print('Error fetching signed URLs: $e');
    }
  }

  Future<feed?> fetchFeedData() async {
    try {
      // Fetch the logged-in user's ID
      final ownerId = await getCurrentUserId();
      print("owner: ${ownerId}");
      if (ownerId == null) {
        print('No user is logged in.');
        return null;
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
        final feed = jsonDecode(response.data!); // Use directly if parsed
        setState(() {
          isLocked = !(feed['getFeed']['check'] ?? false);
          similarities = feed['getFeed']['similarities'];
        });

        // Preload signed URLs
        if (similarities != null) {
          await fetchSignedUrls(similarities!);
        }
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

  Future<void> preloadNextBatch(int index) async {
    if (isFetchingNextPosts) return;

    final remainingPostsToPreload = 5;
    final currentFeedLength = similarities?.length ?? 0;
    final nextPostIndex = index + 1;

    if (nextPostIndex < currentFeedLength &&
        signedUrls!.length < currentFeedLength) {
      setState(() {
        isFetchingNextPosts = true;
      });

      final nextBatch = similarities!
          .sublist(nextPostIndex, nextPostIndex + remainingPostsToPreload);
      await fetchSignedUrls(nextBatch);

      setState(() {
        isFetchingNextPosts = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLocked == null) {
      // Show loading indicator while waiting for data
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
          : PageView.builder(
              scrollDirection: Axis.vertical,
              itemCount: similarities?.length ?? 0,
              onPageChanged: (index) {
                if (index + 5 >= similarities!.length) {
                  preloadNextBatch(
                      index); // Preload next batch if nearing the end
                }
              },
              itemBuilder: (context, index) {
                final similarity = similarities![index];
                final url = signedUrls?[similarity['id']];
                if (url == null) {
                  return const Center(child: CircularProgressIndicator());
                }
                return Container(
                  margin: const EdgeInsets.all(8.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(20.0),
                          child: CachedNetworkImage(
                            imageUrl: url,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            placeholder: (context, url) => const Center(
                                child: CircularProgressIndicator()),
                            errorWidget: (context, url, error) =>
                                const Icon(Icons.error),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        similarity['caption'] ?? "No Caption",
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Posted by: ${similarity['owner'] ?? "Unknown"}',
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
