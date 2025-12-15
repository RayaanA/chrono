import 'package:flutter/material.dart';

class NavigationRailWidget extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onTap;

  const NavigationRailWidget({
    super.key,
    required this.selectedIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.black,
        border: Border(
          right: BorderSide(
            color: Colors.grey, // Grey line to separate
            width: 0.5, // Thickness of the line
          ),
        ),
      ),
      child: NavigationRailTheme(
        data: NavigationRailThemeData(
          backgroundColor: Colors.black,
          indicatorColor: Colors.transparent, // No selection indicator
          selectedIconTheme: IconThemeData(color: Colors.white),
          unselectedIconTheme: IconThemeData(color: Colors.grey),
          selectedLabelTextStyle: TextStyle(color: Colors.white),
          unselectedLabelTextStyle: TextStyle(color: Colors.grey),
        ),
        child: NavigationRail(
          extended:
              true, // Expands the NavigationRail to show labels with icons
          minExtendedWidth: 200,
          destinations: const [
            NavigationRailDestination(
                icon: Icon(Icons.home), label: Text('Home')),
            NavigationRailDestination(
                icon: Icon(Icons.search), label: Text('Search')),
            NavigationRailDestination(
                icon: Icon(Icons.add), label: Text('Capture')),
            NavigationRailDestination(
                icon: Icon(Icons.inbox), label: Text('Inbox')),
            NavigationRailDestination(
                icon: Icon(Icons.person), label: Text('Profile')),
          ],
          selectedIndex: selectedIndex,
          onDestinationSelected: onTap,
        ),
      ),
    );
  }
}
