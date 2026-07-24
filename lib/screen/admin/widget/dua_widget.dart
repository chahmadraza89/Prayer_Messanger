
//   import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:table_calendar/table_calendar.dart';

// Widget _buildCalendar() {
//     return Container(
//       margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
//       padding: const EdgeInsets.all(8.0),
//       decoration: BoxDecoration(
//         color: cardWhite,
//         borderRadius: BorderRadius.circular(12.0),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.1),
//             blurRadius: 5,
//             offset: Offset(0, 2),
//           ),
//         ],
//       ),
//       child: TableCalendar(
//         firstDay: DateTime.utc(2020, 1, 1),
//         lastDay: DateTime.now().add(
//           const Duration(days: 30),
//         ), // Allow viewing future if needed, or cap at today
//         focusedDay: _focusedDay,
//         selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
//         onDaySelected: (selectedDay, focusedDay) {
//           setState(() {
//             _selectedDay = selectedDay;
//             _focusedDay = focusedDay;
//           });
//           loadDataForSelectedUserAndDay();
//         },
//         calendarStyle: CalendarStyle(
//           todayDecoration: BoxDecoration(
//             color: primaryBlue.withOpacity(0.7),
//             shape: BoxShape.circle,
//           ),
//           selectedDecoration: BoxDecoration(
//             color: primaryBlue,
//             shape: BoxShape.circle,
//           ),
//           markerDecoration: BoxDecoration(
//             color: Color(0xFF1976D2),
//             shape: BoxShape.circle,
//           ),
//         ),
//         headerStyle: HeaderStyle(
//           formatButtonVisible: false,
//           titleCentered: true,
//           titleTextStyle: GoogleFonts.inter(
//             fontSize: 16.0,
//             fontWeight: FontWeight.w600,
//             color: textDark,
//           ),
//           leftChevronIcon: Icon(Icons.chevron_left, color: primaryBlue),
//           rightChevronIcon: Icon(Icons.chevron_right, color: primaryBlue),
//         ),
//         daysOfWeekStyle: DaysOfWeekStyle(
//           weekdayStyle: GoogleFonts.inter(
//             color: textLight,
//             fontWeight: FontWeight.w500,
//           ),
//           weekendStyle: GoogleFonts.inter(
//             color: primaryBlue,
//             fontWeight: FontWeight.w500,
//           ),
//         ),
//       ),
//     );
//   }