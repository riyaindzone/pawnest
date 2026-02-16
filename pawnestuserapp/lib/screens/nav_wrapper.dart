import 'package:flutter/material.dart';
import 'package:pawnestuserapp/screens/profile/profile_screen.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import '../core/theme.dart';
import 'activity/my_bookings_screen.dart';
import 'search/search_screen.dart';
import 'dashboard/dashboard_screen.dart';


// This is the class your AuthGate is looking for!
class NavWrapper extends StatefulWidget {
  const NavWrapper({super.key});

  @override
  State<NavWrapper> createState() => _NavWrapperState();
}

class _NavWrapperState extends State<NavWrapper> {
  int _selectedIndex = 0;

  // This list defines what each tab displays
  final List<Widget> _screens = [
    const DashboardScreen(),
    const SearchScreen(),
    const MyBookingsScreen(),
    const ProfileScreen()
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true, // Allows content to show behind the floating nav bar
      body: _screens[_selectedIndex],
      bottomNavigationBar: Container(
        margin: const EdgeInsets.fromLTRB(20, 0, 20, 25),
        height: 75,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(35),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 25,
              offset: const Offset(0, 10),
            )
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buildNavItem(PhosphorIcons.house(), 0),
            _buildNavItem(PhosphorIcons.magnifyingGlass(), 1),
            _buildNavItem(PhosphorIcons.calendarCheck(), 2),
            _buildNavItem(PhosphorIcons.user(), 3),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem(IconData icon, int index) {
    bool isSelected = _selectedIndex == index;
    return GestureDetector(
      onTap: () => setState(() => _selectedIndex = index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primaryBlue.withOpacity(0.1) : Colors.transparent,
          shape: BoxShape.circle,
        ),
        child: Icon(
          icon,
          color: isSelected ? AppTheme.primaryBlue : AppTheme.textGrey,
          size: 28,
        ),
      ),
    );
  }
}