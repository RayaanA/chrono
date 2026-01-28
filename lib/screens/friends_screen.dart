import 'package:flutter/material.dart';
import 'package:amplify_flutter/amplify_flutter.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'dart:convert';
import '../providers/user_provider.dart';
import 'friend_feed_screen.dart';

class FriendsScreen extends StatefulWidget {
  const FriendsScreen({super.key});

  @override
  _FriendsScreenState createState() => _FriendsScreenState();
}

class _FriendsScreenState extends State<FriendsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();

  List<dynamic> _searchResults = [];
  List<dynamic> _friends = [];
  List<dynamic> _pendingRequests = [];
  List<dynamic> _sentRequests = [];

  bool _isSearching = false;
  bool _isLoadingFriends = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadFriendData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadFriendData() async {
    setState(() {
      _isLoadingFriends = true;
      _errorMessage = null;
    });

    try {
      final ownerId = Provider.of<UserProvider>(context, listen: false).ownerId;
      if (ownerId == null) return;

      // Get friends where current user is the initiator
      final sentResponse = await Amplify.API
          .query(
            request: GraphQLRequest<String>(
              document: '''
              query ListFriends(\$userId: ID!) {
                listFriends(filter: { userId: { eq: \$userId } }) {
                  items {
                    userId
                    friendId
                    status
                    createdAt
                  }
                }
              }
              ''',
              variables: {'userId': ownerId},
              authorizationMode: APIAuthorizationType.userPools,
            ),
          )
          .response;

      // Get friends where current user is the receiver
      final receivedResponse = await Amplify.API
          .query(
            request: GraphQLRequest<String>(
              document: '''
              query FriendsByFriendId(\$friendId: ID!) {
                friendsByFriendIdAndStatus(friendId: \$friendId) {
                  items {
                    userId
                    friendId
                    status
                    createdAt
                  }
                }
              }
              ''',
              variables: {'friendId': ownerId},
              authorizationMode: APIAuthorizationType.userPools,
            ),
          )
          .response;

      List<dynamic> sent = [];
      List<dynamic> received = [];

      if (sentResponse.data != null) {
        final data = jsonDecode(sentResponse.data!);
        sent = data['listFriends']['items'] ?? [];
      }

      if (receivedResponse.data != null) {
        final data = jsonDecode(receivedResponse.data!);
        received = data['friendsByFriendIdAndStatus']['items'] ?? [];
      }

      // Categorize friends
      final List<dynamic> acceptedFriends = [];
      final List<dynamic> pendingReceived = [];
      final List<dynamic> pendingSent = [];

      for (final f in sent) {
        if (f['status'] == 'accepted') {
          acceptedFriends.add({'id': f['friendId'], 'type': 'sent'});
        } else if (f['status'] == 'pending') {
          pendingSent.add(f);
        }
      }

      for (final f in received) {
        if (f['status'] == 'accepted') {
          // Avoid duplicates
          if (!acceptedFriends.any((a) => a['id'] == f['userId'])) {
            acceptedFriends.add({'id': f['userId'], 'type': 'received'});
          }
        } else if (f['status'] == 'pending') {
          pendingReceived.add(f);
        }
      }

      // Fetch user details for friends
      final friendsWithDetails = await _fetchUserDetails(acceptedFriends.map((f) => f['id'] as String).toList());
      final pendingWithDetails = await _fetchUserDetails(pendingReceived.map((f) => f['userId'] as String).toList());
      final sentWithDetails = await _fetchUserDetails(pendingSent.map((f) => f['friendId'] as String).toList());

      setState(() {
        _friends = friendsWithDetails;
        _pendingRequests = pendingWithDetails;
        _sentRequests = sentWithDetails;
        _isLoadingFriends = false;
      });
    } catch (e) {
      debugPrint('Error loading friends: $e');
      setState(() {
        _errorMessage = 'Failed to load friends';
        _isLoadingFriends = false;
      });
    }
  }

  Future<List<dynamic>> _fetchUserDetails(List<String> userIds) async {
    if (userIds.isEmpty) return [];

    List<dynamic> users = [];
    for (final userId in userIds) {
      try {
        final response = await Amplify.API
            .query(
              request: GraphQLRequest<String>(
                document: '''
                query GetUser(\$id: ID!) {
                  getUser(id: \$id) {
                    id
                    username
                    email
                    profilePictureUrl
                    preferredUsername
                  }
                }
                ''',
                variables: {'id': userId},
                authorizationMode: APIAuthorizationType.userPools,
              ),
            )
            .response;

        if (response.data != null) {
          final data = jsonDecode(response.data!);
          if (data['getUser'] != null) {
            users.add(data['getUser']);
          }
        }
      } catch (e) {
        debugPrint('Error fetching user $userId: $e');
      }
    }
    return users;
  }

  Future<void> _searchUsers(String query) async {
    if (query.isEmpty) {
      setState(() {
        _searchResults = [];
        _isSearching = false;
      });
      return;
    }

    setState(() {
      _isSearching = true;
    });

    try {
      final response = await Amplify.API
          .query(
            request: GraphQLRequest<String>(
              document: '''
              query ListUsers(\$filter: ModelUserFilterInput) {
                listUsers(filter: \$filter) {
                  items {
                    id
                    username
                    email
                    profilePictureUrl
                    preferredUsername
                  }
                }
              }
              ''',
              variables: {
                'filter': {
                  'or': [
                    {'username': {'contains': query.toLowerCase()}},
                    {'preferredUsername': {'contains': query}},
                  ]
                }
              },
              authorizationMode: APIAuthorizationType.userPools,
            ),
          )
          .response;

      if (response.data != null) {
        final data = jsonDecode(response.data!);
        final users = data['listUsers']['items'] as List;

        // Filter out current user
        final ownerId = Provider.of<UserProvider>(context, listen: false).ownerId;
        final filtered = users.where((u) => u['id'] != ownerId).toList();

        setState(() {
          _searchResults = filtered;
          _isSearching = false;
        });
      }
    } catch (e) {
      debugPrint('Error searching users: $e');
      setState(() {
        _isSearching = false;
      });
    }
  }

  Future<void> _sendFriendRequest(String friendId) async {
    try {
      final ownerId = Provider.of<UserProvider>(context, listen: false).ownerId;
      if (ownerId == null) return;

      await Amplify.API
          .mutate(
            request: GraphQLRequest<String>(
              document: '''
              mutation CreateFriend(\$input: CreateFriendInput!) {
                createFriend(input: \$input) {
                  userId
                  friendId
                  status
                }
              }
              ''',
              variables: {
                'input': {
                  'userId': ownerId,
                  'friendId': friendId,
                  'status': 'pending',
                }
              },
              authorizationMode: APIAuthorizationType.userPools,
            ),
          )
          .response;

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Friend request sent!')),
      );
      _loadFriendData();
    } catch (e) {
      debugPrint('Error sending friend request: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to send request')),
      );
    }
  }

  Future<void> _acceptFriendRequest(String requesterId) async {
    try {
      final ownerId = Provider.of<UserProvider>(context, listen: false).ownerId;
      if (ownerId == null) return;

      await Amplify.API
          .mutate(
            request: GraphQLRequest<String>(
              document: '''
              mutation UpdateFriend(\$input: UpdateFriendInput!) {
                updateFriend(input: \$input) {
                  userId
                  friendId
                  status
                }
              }
              ''',
              variables: {
                'input': {
                  'userId': requesterId,
                  'friendId': ownerId,
                  'status': 'accepted',
                }
              },
              authorizationMode: APIAuthorizationType.userPools,
            ),
          )
          .response;

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Friend request accepted!')),
      );
      _loadFriendData();
    } catch (e) {
      debugPrint('Error accepting friend request: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to accept request')),
      );
    }
  }

  Future<void> _rejectFriendRequest(String requesterId) async {
    try {
      final ownerId = Provider.of<UserProvider>(context, listen: false).ownerId;
      if (ownerId == null) return;

      await Amplify.API
          .mutate(
            request: GraphQLRequest<String>(
              document: '''
              mutation DeleteFriend(\$input: DeleteFriendInput!) {
                deleteFriend(input: \$input) {
                  userId
                  friendId
                }
              }
              ''',
              variables: {
                'input': {
                  'userId': requesterId,
                  'friendId': ownerId,
                }
              },
              authorizationMode: APIAuthorizationType.userPools,
            ),
          )
          .response;

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Friend request rejected')),
      );
      _loadFriendData();
    } catch (e) {
      debugPrint('Error rejecting friend request: $e');
    }
  }

  bool _isFriend(String userId) {
    return _friends.any((f) => f['id'] == userId);
  }

  bool _hasPendingRequest(String userId) {
    return _sentRequests.any((f) => f['id'] == userId) ||
           _pendingRequests.any((f) => f['id'] == userId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Friends', style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.black,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.grey,
          tabs: [
            Tab(text: 'Friends (${_friends.length})'),
            Tab(text: 'Requests (${_pendingRequests.length})'),
            const Tab(text: 'Search'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildFriendsTab(),
          _buildRequestsTab(),
          _buildSearchTab(),
        ],
      ),
    );
  }

  Widget _buildFriendsTab() {
    if (_isLoadingFriends) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(_errorMessage!, style: TextStyle(color: Colors.grey[400])),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadFriendData,
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (_friends.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.people_outline, size: 64, color: Colors.grey[600]),
            const SizedBox(height: 16),
            const Text(
              'No friends yet',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            const SizedBox(height: 8),
            Text(
              'Search for users to add friends',
              style: TextStyle(color: Colors.grey[400]),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () => _tabController.animateTo(2),
              icon: const Icon(Icons.search),
              label: const Text('Find Friends'),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadFriendData,
      color: Colors.white,
      backgroundColor: Colors.black,
      child: ListView.builder(
        itemCount: _friends.length,
        itemBuilder: (context, index) {
          final friend = _friends[index];
          return _buildUserTile(
            friend,
            trailing: IconButton(
              icon: const Icon(Icons.play_circle_outline, color: Colors.white),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => FriendFeedScreen(
                      friendId: friend['id'],
                      friendUsername: friend['preferredUsername'] ?? friend['username'],
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildRequestsTab() {
    if (_pendingRequests.isEmpty && _sentRequests.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.mail_outline, size: 64, color: Colors.grey[600]),
            const SizedBox(height: 16),
            const Text(
              'No pending requests',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadFriendData,
      color: Colors.white,
      backgroundColor: Colors.black,
      child: ListView(
        children: [
          if (_pendingRequests.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'Received Requests',
                style: TextStyle(color: Colors.grey[400], fontWeight: FontWeight.bold),
              ),
            ),
            ..._pendingRequests.map((user) => _buildUserTile(
              user,
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.check_circle, color: Colors.green),
                    onPressed: () => _acceptFriendRequest(user['id']),
                  ),
                  IconButton(
                    icon: const Icon(Icons.cancel, color: Colors.red),
                    onPressed: () => _rejectFriendRequest(user['id']),
                  ),
                ],
              ),
            )),
          ],
          if (_sentRequests.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'Sent Requests',
                style: TextStyle(color: Colors.grey[400], fontWeight: FontWeight.bold),
              ),
            ),
            ..._sentRequests.map((user) => _buildUserTile(
              user,
              trailing: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.grey[800],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text('Pending', style: TextStyle(color: Colors.grey, fontSize: 12)),
              ),
            )),
          ],
        ],
      ),
    );
  }

  Widget _buildSearchTab() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Search by username...',
              prefixIcon: const Icon(Icons.search, color: Colors.grey),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear, color: Colors.grey),
                      onPressed: () {
                        _searchController.clear();
                        _searchUsers('');
                      },
                    )
                  : null,
            ),
            onChanged: (value) {
              if (value.length >= 2) {
                _searchUsers(value);
              } else {
                setState(() {
                  _searchResults = [];
                });
              }
            },
          ),
        ),
        if (_isSearching)
          const Padding(
            padding: EdgeInsets.all(16),
            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
          )
        else if (_searchResults.isEmpty && _searchController.text.isNotEmpty)
          Expanded(
            child: Center(
              child: Text(
                'No users found',
                style: TextStyle(color: Colors.grey[400]),
              ),
            ),
          )
        else
          Expanded(
            child: ListView.builder(
              itemCount: _searchResults.length,
              itemBuilder: (context, index) {
                final user = _searchResults[index];
                final isFriend = _isFriend(user['id']);
                final hasPending = _hasPendingRequest(user['id']);

                return _buildUserTile(
                  user,
                  trailing: isFriend
                      ? Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.green.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Text('Friend', style: TextStyle(color: Colors.green, fontSize: 12)),
                        )
                      : hasPending
                          ? Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: Colors.grey[800],
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Text('Pending', style: TextStyle(color: Colors.grey, fontSize: 12)),
                            )
                          : IconButton(
                              icon: const Icon(Icons.person_add, color: Colors.white),
                              onPressed: () => _sendFriendRequest(user['id']),
                            ),
                );
              },
            ),
          ),
      ],
    );
  }

  Widget _buildUserTile(dynamic user, {Widget? trailing}) {
    final username = user['preferredUsername'] ?? user['username'] ?? 'Unknown';
    final profilePic = user['profilePictureUrl'];

    return ListTile(
      leading: CircleAvatar(
        backgroundColor: Colors.grey[800],
        backgroundImage: profilePic != null ? NetworkImage(profilePic) : null,
        child: profilePic == null ? const Icon(Icons.person, color: Colors.white) : null,
      ),
      title: Text(
        username,
        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
      ),
      subtitle: Text(
        '@${user['username'] ?? ''}',
        style: TextStyle(color: Colors.grey[400], fontSize: 12),
      ),
      trailing: trailing,
    );
  }
}
