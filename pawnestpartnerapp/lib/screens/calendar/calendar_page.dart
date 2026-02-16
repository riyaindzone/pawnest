import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';

class CalendarPage extends StatefulWidget {
  const CalendarPage({super.key});

  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  List<DateTime> _blockedDates = [];
  final String uid = FirebaseAuth.instance.currentUser!.uid;
  bool _isLoading = true;

  // Midnight Theme Colors
  final Color midnightBg = const Color(0xFF0D1B2A);
  final Color primaryBlue = const Color(0xFF1A73E8);
  final Color accentOrange = const Color(0xFFFF9F1C);
  final Color glassWhite = Colors.white.withOpacity(0.05);

  @override
  void initState() {
    super.initState();
    _fetchBlockedDates();
  }

  Future<void> _fetchBlockedDates() async {
    try {
      DocumentSnapshot doc = await FirebaseFirestore.instance.collection('partners').doc(uid).get();
      if (doc.exists && doc.data() != null) {
        List<dynamic> dates = doc.get('blockedDates') ?? [];
        setState(() {
          _blockedDates = dates.map((timestamp) => (timestamp as Timestamp).toDate()).toList();
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _toggleDateStatus(DateTime date) async {
    DateTime normalizedDate = DateTime(date.year, date.month, date.day);
    bool isCurrentlyBlocked = _blockedDates.any((d) => isSameDay(d, normalizedDate));

    setState(() {
      if (isCurrentlyBlocked) {
        _blockedDates.removeWhere((d) => isSameDay(d, normalizedDate));
      } else {
        _blockedDates.add(normalizedDate);
      }
    });

    try {
      await FirebaseFirestore.instance.collection('partners').doc(uid).update({
        'blockedDates': isCurrentlyBlocked
            ? FieldValue.arrayRemove([Timestamp.fromDate(normalizedDate)])
            : FieldValue.arrayUnion([Timestamp.fromDate(normalizedDate)])
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Sync failed: $e")));
    }
  }

  @override
  Widget build(BuildContext context) {
    bool isSelectedDateBlocked = _selectedDay != null &&
        _blockedDates.any((d) => isSameDay(d, _selectedDay));

    return Scaffold(
      backgroundColor: midnightBg,
      body: Stack(
        children: [
          // Background accents
          Positioned(top: -50, right: -50, child: _buildGlow(250, primaryBlue.withOpacity(0.1))),

          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(),

                _isLoading
                    ? const Expanded(child: Center(child: CircularProgressIndicator(color: Colors.white)))
                    : Expanded(
                  child: Column(
                    children: [
                      _buildCalendarCard(),
                      _buildLegend(),
                      const Spacer(),
                      if (_selectedDay != null) _buildActionButton(isSelectedDateBlocked),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Availability",
            style: GoogleFonts.plusJakartaSans(
                fontSize: 32, fontWeight: FontWeight.w800, color: Colors.white
            ),
          ),
          Text(
            "Manage your hostel's open dates",
            style: GoogleFonts.plusJakartaSans(color: Colors.white54, fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildCalendarCard() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.only(bottom: 15),
      decoration: BoxDecoration(
        color: glassWhite,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white10),
      ),
      child: TableCalendar(
        firstDay: DateTime.now().subtract(const Duration(days: 30)),
        lastDay: DateTime.now().add(const Duration(days: 365)),
        focusedDay: _focusedDay,
        calendarFormat: _calendarFormat,
        startingDayOfWeek: StartingDayOfWeek.monday,
        headerStyle: HeaderStyle(
          formatButtonVisible: false,
          titleCentered: true,
          titleTextStyle: GoogleFonts.plusJakartaSans(color: Colors.white, fontWeight: FontWeight.bold),
          leftChevronIcon: const Icon(Icons.chevron_left, color: Colors.white),
          rightChevronIcon: const Icon(Icons.chevron_right, color: Colors.white),
        ),
        daysOfWeekStyle: DaysOfWeekStyle(
          weekdayStyle: GoogleFonts.plusJakartaSans(color: Colors.white54, fontSize: 12),
          weekendStyle: GoogleFonts.plusJakartaSans(color: accentOrange.withOpacity(0.7), fontSize: 12),
        ),
        calendarStyle: CalendarStyle(
          defaultTextStyle: const TextStyle(color: Colors.white),
          weekendTextStyle: const TextStyle(color: Colors.white70),
          todayDecoration: BoxDecoration(color: primaryBlue.withOpacity(0.3), shape: BoxShape.circle),
          selectedDecoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [BoxShadow(color: Colors.white.withOpacity(0.3), blurRadius: 10)]
          ),
          selectedTextStyle: TextStyle(color: midnightBg, fontWeight: FontWeight.bold),
        ),
        selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
        onDaySelected: (selectedDay, focusedDay) {
          setState(() {
            _selectedDay = selectedDay;
            _focusedDay = focusedDay;
          });
        },
        calendarBuilders: CalendarBuilders(
          defaultBuilder: (context, day, focusedDay) {
            if (_blockedDates.any((d) => isSameDay(d, day))) {
              return Container(
                margin: const EdgeInsets.all(6),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                    color: accentOrange.withOpacity(0.15),
                    shape: BoxShape.circle,
                    border: Border.all(color: accentOrange.withOpacity(0.5), width: 1.5)
                ),
                child: Text('${day.day}',
                    style: GoogleFonts.plusJakartaSans(color: accentOrange, fontWeight: FontWeight.bold)
                ),
              );
            }
            return null;
          },
        ),
      ),
    );
  }

  Widget _buildLegend() {
    return Padding(
      padding: const EdgeInsets.all(25.0),
      child: Row(
        children: [
          _legendItem(accentOrange, "Fully Booked / Blocked"),
          const SizedBox(width: 20),
          _legendItem(Colors.white54, "Available"),
        ],
      ),
    );
  }

  Widget _legendItem(Color color, String label) {
    return Row(
      children: [
        Container(
          width: 8, height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Text(label, style: GoogleFonts.plusJakartaSans(color: Colors.white54, fontSize: 12)),
      ],
    );
  }

  Widget _buildActionButton(bool isBlocked) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: GestureDetector(
        onTap: () => _toggleDateStatus(_selectedDay!),
        child: Container(
          height: 65,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            color: isBlocked ? Colors.white : accentOrange,
            boxShadow: [
              BoxShadow(
                  color: (isBlocked ? Colors.white : accentOrange).withOpacity(0.2),
                  blurRadius: 20, offset: const Offset(0, 10)
              )
            ],
          ),
          child: Center(
            child: Text(
              isBlocked ? "OPEN FOR BOOKINGS" : "BLOCK THIS DATE",
              style: GoogleFonts.plusJakartaSans(
                  color: midnightBg, fontWeight: FontWeight.w800, fontSize: 15, letterSpacing: 1
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGlow(double size, Color color) {
    return Container(
      width: size, height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
      child: BackdropFilter(filter: ImageFilter.blur(sigmaX: 70, sigmaY: 70), child: Container(color: Colors.transparent)),
    );
  }
}