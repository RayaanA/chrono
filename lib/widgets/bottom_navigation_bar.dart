import 'package:flutter/material.dart';

class BottomNavigationBarWidget extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onTap;

  const BottomNavigationBarWidget({
    super.key,
    required this.selectedIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        border: Border(
          top: BorderSide(color: Colors.grey, width: 0.5), // Thin divider
        ),
      ),
      child: NavigationBarTheme(
        data: NavigationBarThemeData(
          labelTextStyle: WidgetStateProperty.resolveWith(
            (states) => TextStyle(
              color: states.contains(WidgetState.selected)
                  ? Colors.white
                  : Colors.grey,
            ),
          ),
          iconTheme: WidgetStateProperty.resolveWith(
            (states) => IconThemeData(
              color: states.contains(WidgetState.selected)
                  ? Colors.white
                  : Colors.grey,
            ),
          ),
        ),
        child: NavigationBar(
          height: 50, // Set a fixed height for the bar
          backgroundColor: Colors.black,
          indicatorColor: Colors.transparent, // No indicator
          labelBehavior: NavigationDestinationLabelBehavior.alwaysHide,
          animationDuration: Duration.zero, // Disable animation
          selectedIndex: selectedIndex,
          onDestinationSelected: onTap,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home),
              label: 'Home',
              tooltip: '',
            ),
            NavigationDestination(
              icon: Icon(Icons.search),
              label: 'Search',
              tooltip: '',
            ),
            NavigationDestination(
              icon: Icon(Icons.add),
              label: 'Capture',
              tooltip: '',
            ),
            NavigationDestination(
              icon: Icon(Icons.people),
              label: 'Friends',
              tooltip: '',
            ),
            NavigationDestination(
              icon: Icon(Icons.person),
              label: 'Profile',
              tooltip: '',
            ),
          ],
        ),
      ),
    );
  }
}
