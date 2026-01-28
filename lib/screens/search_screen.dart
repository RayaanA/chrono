import 'package:flutter/material.dart';
import 'package:amplify_flutter/amplify_flutter.dart';
import 'dart:convert';
import '../widgets/prof_post_widget.dart';
import 'capture/buildActionInput.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  _SearchScreenState createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<dynamic>? _searchResults;
  bool _isLoading = false;
  String? _selectedActivity;
  String? _errorMessage;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _searchPosts({String? action, String? query}) async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      String filterClause = '';
      Map<String, dynamic> variables = {};

      if (action != null && action.isNotEmpty) {
        filterClause = 'filter: { action: { eq: \$action } }';
        variables['action'] = action;
      } else if (query != null && query.isNotEmpty) {
        // Search by caption contains
        filterClause = 'filter: { caption: { contains: \$query } }';
        variables['query'] = query;
      }

      final String graphqlQuery = '''
      query ListPosts${action != null ? '(\$action: String!)' : query != null ? '(\$query: String!)' : ''} {
        listPosts${filterClause.isNotEmpty ? '($filterClause)' : ''} {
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
              document: graphqlQuery,
              variables: variables,
              authorizationMode: APIAuthorizationType.userPools,
            ),
          )
          .response;

      if (response.data != null) {
        final data = jsonDecode(response.data!);
        setState(() {
          _searchResults = data['listPosts']['items'];
          _isLoading = false;
        });
      } else {
        setState(() {
          _searchResults = [];
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('Error searching posts: $e');
      setState(() {
        _errorMessage = 'Failed to search posts';
        _isLoading = false;
      });
    }
  }

  void _onActivityTap(String activity) {
    setState(() {
      _selectedActivity = activity;
      _searchController.clear();
    });
    _searchPosts(action: activity);
  }

  void _clearSearch() {
    setState(() {
      _selectedActivity = null;
      _searchResults = null;
      _searchController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Search',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.black,
        actions: [
          if (_selectedActivity != null || _searchResults != null)
            IconButton(
              icon: const Icon(Icons.clear, color: Colors.white),
              onPressed: _clearSearch,
            ),
        ],
      ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search by caption...',
                prefixIcon: const Icon(Icons.search, color: Colors.grey),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, color: Colors.grey),
                        onPressed: () {
                          _searchController.clear();
                          setState(() {});
                        },
                      )
                    : null,
              ),
              onSubmitted: (value) {
                if (value.isNotEmpty) {
                  setState(() {
                    _selectedActivity = null;
                  });
                  _searchPosts(query: value);
                }
              },
            ),
          ),

          // Activity filter chips
          if (_searchResults == null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Browse by Activity',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: activityLabels.map((activity) {
                      final isSelected = _selectedActivity == activity;
                      return GestureDetector(
                        onTap: () => _onActivityTap(activity),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected ? Colors.white : Colors.grey[900],
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: isSelected ? Colors.white : Colors.grey[700]!,
                            ),
                          ),
                          child: Text(
                            activity,
                            style: TextStyle(
                              color: isSelected ? Colors.black : Colors.white,
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),

          // Results header
          if (_searchResults != null)
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  if (_selectedActivity != null)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            _selectedActivity!,
                            style: const TextStyle(
                              color: Colors.black,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(width: 4),
                          GestureDetector(
                            onTap: _clearSearch,
                            child: const Icon(Icons.close, size: 16, color: Colors.black),
                          ),
                        ],
                      ),
                    ),
                  const Spacer(),
                  Text(
                    '${_searchResults!.length} results',
                    style: TextStyle(color: Colors.grey[400]),
                  ),
                ],
              ),
            ),

          // Loading indicator
          if (_isLoading)
            const Expanded(
              child: Center(
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              ),
            ),

          // Error message
          if (_errorMessage != null)
            Expanded(
              child: Center(
                child: Text(
                  _errorMessage!,
                  style: const TextStyle(color: Colors.red),
                ),
              ),
            ),

          // Search results grid
          if (!_isLoading && _errorMessage == null && _searchResults != null)
            Expanded(
              child: _searchResults!.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.search_off,
                            size: 60,
                            color: Colors.grey[600],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No posts found',
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.grey[400],
                            ),
                          ),
                        ],
                      ),
                    )
                  : GridView.builder(
                      padding: const EdgeInsets.all(10),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        crossAxisSpacing: 10,
                        mainAxisSpacing: 10,
                      ),
                      itemCount: _searchResults!.length,
                      itemBuilder: (context, index) {
                        final post = _searchResults![index];
                        final thumbnailUrl =
                            "https://d2ucsrukrp6snt.cloudfront.net/uploads/${post['id']}";
                        final owner = post['owner'] ?? '';
                        final username = owner.split('::').last;

                        return GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => ProfPostWidget(
                                  key: ValueKey(post['id']),
                                  data: post,
                                  username: username.isNotEmpty ? username : 'Unknown',
                                ),
                              ),
                            );
                          },
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8.0),
                                child: Image.network(
                                  thumbnailUrl,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) {
                                    return Container(
                                      color: Colors.grey[900],
                                      child: const Icon(
                                        Icons.image_not_supported,
                                        color: Colors.white,
                                      ),
                                    );
                                  },
                                ),
                              ),
                              Positioned(
                                bottom: 4,
                                left: 4,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.black.withOpacity(0.7),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    post['action'] ?? '',
                                    style: const TextStyle(
                                      fontSize: 10,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ],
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
