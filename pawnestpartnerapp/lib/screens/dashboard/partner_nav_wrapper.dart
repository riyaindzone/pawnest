import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'dashboard_screen.dart';
import '../calendar/calendar_page.dart';
import '../upload/update_parent_page.dart';
import '../facility/edit_facility_page.dart';
import '../requests/booking_requests_page.dart';

class PartnerNavWrapper extends StatefulWidget {
  const PartnerNavWrapper({super.key});

  @override
  State<PartnerNavWrapper> createState() => _PartnerNavWrapperState();
}

class _PartnerNavWrapperState extends State<PartnerNavWrapper> {
  int _currentIndex = 0;

  final Color midnightBg = const Color(0xFF0D1B2A);
  final Color primaryBlue = const Color(0xFF1A73E8);

  final List<Widget> _pages = [
    const DashboardScreen(),
    const CalendarPage(),
    const UpdateParentPage(),
    const BookingRequestsPage(),
    const EditFacilityPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: midnightBg,
      // Extend body behind the nav bar for the blur effect
      extendBody: true,
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildBottomNav() {
    return Container(
      height: 90,
      margin: const EdgeInsets.fromLTRB(15, 0, 15, 20), // Floating effect
      child: ClipRRect(
        borderRadius: BorderRadius.circular(30),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.06), // Ultra-light glass
              borderRadius: BorderRadius.circular(30),
              border: Border.all(
                color: Colors.white.withOpacity(0.1),
                width: 1,
              ),
            ),
            child: BottomNavigationBar(
              currentIndex: _currentIndex,
              onTap: (index) {
                setState(() {
                  _currentIndex = index;
                });
              },
              type: BottomNavigationBarType.fixed,
              backgroundColor: Colors.transparent, // Important for glass look
              elevation: 0,
              selectedItemColor: primaryBlue,
              unselectedItemColor: Colors.white.withOpacity(0.4),
              showSelectedLabels: true,
              showUnselectedLabels: false, // Cleaner look
              selectedLabelStyle: const TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 11,
                letterSpacing: 0.5,
              ),
              items: [
                _navItem(PhosphorIcons.house(), 'Home', 0),
                _navItem(PhosphorIcons.calendar(), 'Calendar', 1),
                _navItem(PhosphorIcons.camera(), 'Updates', 2),
                _navItem(PhosphorIcons.clipboardText(), 'Requests', 3),
                _navItem(PhosphorIcons.storefront(), 'Facility', 4),
              ],
            ),
          ),
        ),
      ),
    );
  }

  BottomNavigationBarItem _navItem(IconData icon, String label, int index) {
    bool isSelected = _currentIndex == index;
    return BottomNavigationBarItem(
      icon: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        decoration: BoxDecoration(
          color: isSelected ? primaryBlue.withOpacity(0.15) : Colors.transparent,
          borderRadius: BorderRadius.circular(15),
        ),
        child: Icon(
          isSelected ? icon : icon, // Could use .fill variant here if preferred
          size: 24,
        ),
      ),
      label: label,
    );
  }
}