// ignore_for_file: deprecated_member_use, library_prefixes

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:prayer_message/controllers/user_controller.dart';

import 'package:prayer_message/firebase/model/prayer_history.dart';
import 'package:prayer_message/firebase/service/prayer_history.dart'as PrayerHistoryService;
import 'package:prayer_message/screen/user/widget/prayer_card_history.dart'
    as PrayerCardHistory;
import 'package:prayer_message/screen/user/widget/prayer_history_empty.dart'
    as PrayerHistoryEmpty;
import 'package:prayer_message/screen/user/widget/status_history.dart'
    as StatusHistory;
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';
import 'dart:developer';

// Helper class for User Dropdown
class _AppUser {
  final String id;
  final String email;
  final String displayName;

  _AppUser({required this.id, required this.email, required this.displayName});

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is _AppUser && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}

class UserPrayerStatsScreen extends StatefulWidget {
  const UserPrayerStatsScreen({super.key});

  @override
  State<UserPrayerStatsScreen> createState() => _UserPrayerStatsScreenState();
}

class _UserPrayerStatsScreenState extends State<UserPrayerStatsScreen>
    with TickerProviderStateMixin {
  // Firestore instance
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  _AppUser? _selectedUser;
  List<_AppUser> _users = [];
  late DateTime _selectedDay;
  late DateTime _focusedDay;
  List<PrayerHistoryModel> _prayerHistoryForSelectedUser = [];
  bool _duaReadStatusForSelectedUser = false;
  bool _isLoadingData = false;
  bool _isLoadingUsers = true;

  late AnimationController _fadeController;
  late AnimationController _slideController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  // Color constants (consistent with AdminPanelScreen)
  static const Color primaryBlue = Color(0xFF1565C0);
  static const Color textDark = Color(0xFF263238);
  static const Color textLight = Color(0xFF546E7A);
  static const Color cardWhite = Colors.white;
  static const Color backgroundGray = Color(0xFFF8F9FA);
  static const Color errorRed = Color(0xFFF44336);
  // static const Color successGreen = Color(0xFF4CAF50); // From user history theme

  // Colors from user history screen for cards/stats

  @override
  void initState() {
    super.initState();
    _selectedDay = DateTime.now();
    _focusedDay = DateTime.now();

    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut),
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0.0, 0.3),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _slideController, curve: Curves.easeOutCubic),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchUsers();
    });
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = Get.find<UserController>();

    if (userProvider.isLoading) {
      return Container(
        color: backgroundGray,
        child: const Center(
          child: CircularProgressIndicator(color: primaryBlue),
        ),
      );
    }

    // Check for admin role and valid admin ID
    if (userProvider.currentUserRole != 'admin' ||
        userProvider.currentAdminId == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Container(
            color: backgroundGray,
            child: Text(
              'Access Denied. Admin privileges required or Admin ID not found.',
              style: GoogleFonts.inter(color: textLight, fontSize: 16),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }

    return Container(
      color: backgroundGray,
      padding: const EdgeInsets.only(
        top: 8.0,
      ), // Add padding to avoid app bar overlap
      child:
          _isLoadingUsers
              ? const Center(
                child: CircularProgressIndicator(color: primaryBlue),
              )
              : _users.isEmpty
              ? Center(
                child: Text(
                  "No users found.",
                  style: GoogleFonts.inter(color: textLight),
                ),
              )
              : Column(
                children: [
                  _buildUserSelector(),
                  Expanded(
                    child:
                        _selectedUser == null
                            ? Center(
                              child: Text(
                                "Select a user to view their history.",
                                style: GoogleFonts.inter(color: textLight),
                              ),
                            )
                            : CustomScrollView(
                              slivers: [
                                SliverToBoxAdapter(child: _buildCalendar()),
                                SliverToBoxAdapter(
                                  child: FadeTransition(
                                    opacity: _fadeAnimation,
                                    child: SlideTransition(
                                      position: _slideAnimation,
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 16.0,
                                          vertical: 8.0,
                                        ),
                                        child: _buildStatsAndDuaSection(),
                                      ),
                                    ),
                                  ),
                                ),
                                if (!_isLoadingData &&
                                    _prayerHistoryForSelectedUser.isNotEmpty)
                                  SliverToBoxAdapter(
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 16.0,
                                        vertical: 8.0,
                                      ),
                                      child: Text(
                                        "Prayer Records for ${_selectedUser!.displayName}",
                                        style: GoogleFonts.inter(
                                          fontSize: 18,
                                          fontWeight: FontWeight.w600,
                                          color: textDark,
                                        ),
                                      ),
                                    ),
                                  ),
                                _isLoadingData
                                    ? SliverFillRemaining(
                                      child: Center(
                                        child: CircularProgressIndicator(
                                          color: Color(0xFF1976D2),
                                        ),
                                      ),
                                    )
                                    : _prayerHistoryForSelectedUser.isEmpty
                                    ? SliverFillRemaining(
                                      child: Center(
                                        child:
                                            PrayerHistoryEmpty.buildEmptyState(),
                                      ),
                                    )
                                    : SliverList(
                                      delegate: SliverChildBuilderDelegate(
                                        (context, index) => FadeTransition(
                                          opacity: _fadeAnimation,
                                          child: SlideTransition(
                                            position: _slideAnimation,
                                            child: Container(
                                              margin: const EdgeInsets.only(
                                                left: 16,
                                                right: 16,
                                                bottom: 12,
                                              ),
                                              child: PrayerCardHistory.buildEnhancedPrayerCard(
                                                _prayerHistoryForSelectedUser[index],
                                                index,
                                              ),
                                            ),
                                          ),
                                        ),
                                        childCount:
                                            _prayerHistoryForSelectedUser
                                                .length,
                                      ),
                                    ),
                                const SliverToBoxAdapter(
                                  child: SizedBox(height: 20),
                                ),
                              ],
                            ),
                  ),
                ],
              ),
    );
  }

  Future<void> _fetchUsers() async {
    setState(() => _isLoadingUsers = true);
    final userProvider = Get.find<UserController>();
    if (userProvider.currentAdminId == null) {
      log("Admin ID is null, cannot fetch users.");
      setState(() => _isLoadingUsers = false);
      return;
    }
    try {
      final snapshot =
          await _firestore
              .collection('admin')
              .doc(userProvider.currentAdminId!)
              .collection('users')
              .orderBy('email')
              .get();

      final fetchedUsers =
          snapshot.docs.map((doc) {
            final data = doc.data();
            final email = data['email'] as String? ?? 'No Email';
            return _AppUser(
              id: doc.id,
              email: email,
              displayName: email.split('@')[0],
            );
          }).toList();

      setState(() {
        _users = fetchedUsers;
        if (_users.isNotEmpty) {
          _selectedUser = _users.first;
          loadDataForSelectedUserAndDay();
        }
        _isLoadingUsers = false;
      });
    } catch (e) {
      log("Error fetching users: $e");
      setState(() => _isLoadingUsers = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Error fetching users: $e"),
            backgroundColor: errorRed,
          ),
        );
      }
    }
  }

  Future<void> loadDataForSelectedUserAndDay() async {
    if (_selectedUser == null) return;
    setState(() => _isLoadingData = true);
    try {
      final prayerHistory = await PrayerHistoryService
          .PrayerHistoryService.getHistoryForUserAndDate(
        _selectedUser!.id,
        _selectedDay,
      );
      final duaStatus = await PrayerHistoryService
          .PrayerHistoryService.getDuaReadStatusForUser(
        _selectedUser!.id,
        _selectedDay,
      );
      if (mounted) {
        setState(() {
          _prayerHistoryForSelectedUser = prayerHistory;
          _duaReadStatusForSelectedUser = duaStatus;
          _isLoadingData = false;
        });
        _fadeController.reset();
        _slideController.reset();
        _fadeController.forward();
        _slideController.forward();
      }
    } catch (e) {
      log("Error loading data for user ${_selectedUser!.id}: $e");
      if (mounted) {
        setState(() => _isLoadingData = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Error loading data: $e"),
            backgroundColor: errorRed,
          ),
        );
      }
    }
  }

  Widget _buildUserSelector() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Select User',
            style: GoogleFonts.inter(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: textDark,
            ),
          ),
          const SizedBox(height: 8),
          Stack(
            children: [
              Container(
                height: 60,
                decoration: BoxDecoration(
                  color: cardWhite,
                  borderRadius: BorderRadius.circular(12.0),
                  border: Border.all(
                    color: primaryBlue.withOpacity(0.3),
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: DropdownButtonFormField<_AppUser>(
                  decoration: InputDecoration(
                    hintText: 'Choose a user prayer history',
                    hintStyle: GoogleFonts.inter(
                      color: textLight,
                      fontSize: 14,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.0),
                      borderSide: BorderSide.none,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.0),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.0),
                      borderSide: BorderSide(color: primaryBlue, width: 2),
                    ),
                    filled: true,
                    fillColor: Colors.transparent,
                    contentPadding: const EdgeInsets.only(
                      left: 60,
                      right: 40,
                      top: 18,
                      bottom: 18,
                    ),
                  ),
                  value: _selectedUser,
                  hint: Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      'Choose a user prayer history',
                      style: GoogleFonts.inter(color: textLight, fontSize: 14),
                    ),
                  ),
                  selectedItemBuilder: (BuildContext context) {
                    return _users.map<Widget>((user) {
                      return Align(
                        alignment: Alignment.centerLeft,
                        child: Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Text(
                            user.displayName,
                            style: GoogleFonts.inter(
                              color: textDark,
                              fontWeight: FontWeight.w500,
                              fontSize: 15,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      );
                    }).toList();
                  },
                  items:
                      _users.map((user) {
                        return DropdownMenuItem<_AppUser>(
                          value: user,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 16,
                                  backgroundColor: primaryBlue.withOpacity(0.1),
                                  child: Text(
                                    user.displayName.isNotEmpty
                                        ? user.displayName[0].toUpperCase()
                                        : 'U',
                                    style: GoogleFonts.inter(
                                      color: primaryBlue,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        user.displayName,
                                        style: GoogleFonts.inter(
                                          color: textDark,
                                          fontWeight: FontWeight.w500,
                                          fontSize: 14,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                        maxLines: 1,
                                      ),
                                      if (user.email.isNotEmpty) ...[
                                        const SizedBox(height: 2),
                                        Text(
                                          user.email,
                                          style: GoogleFonts.inter(
                                            color: textLight,
                                            fontSize: 11,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                          maxLines: 1,
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                  onChanged: (user) {
                    if (user != null) {
                      setState(() {
                        _selectedUser = user;
                      });
                      loadDataForSelectedUserAndDay();
                    }
                  },
                  isExpanded: true,
                  icon: const SizedBox.shrink(),
                  dropdownColor: cardWhite,
                  borderRadius: BorderRadius.circular(12),
                  menuMaxHeight: 280,
                  style: GoogleFonts.inter(color: textDark, fontSize: 15),
                ),
              ),
              // Custom positioned icon
              Positioned(
                left: 16,
                top: 0,
                bottom: 0,
                child: Icon(
                  Icons.person_outline_rounded,
                  color: primaryBlue,
                  size: 24,
                ),
              ),
              // Custom positioned dropdown arrow
              Positioned(
                right: 12,
                top: 0,
                bottom: 0,
                child: Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: primaryBlue,
                  size: 24,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCalendar() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      padding: const EdgeInsets.all(8.0),
      decoration: BoxDecoration(
        color: Colors.lightBlueAccent,
        borderRadius: BorderRadius.circular(12.0),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 5,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: TableCalendar(
        firstDay: DateTime.utc(2020, 1, 1),
        lastDay: DateTime.now().add(
          const Duration(days: 30),
        ), // Allow viewing future if needed, or cap at today
        focusedDay: _focusedDay,
        selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
        onDaySelected: (selectedDay, focusedDay) {
          setState(() {
            _selectedDay = selectedDay;
            _focusedDay = focusedDay;
          });
          loadDataForSelectedUserAndDay();
        },
        calendarStyle: CalendarStyle(
          todayDecoration: BoxDecoration(
            color: primaryBlue.withOpacity(0.7),
            shape: BoxShape.circle,
          ),
          selectedDecoration: BoxDecoration(
            color: primaryBlue,
            shape: BoxShape.circle,
          ),
          markerDecoration: BoxDecoration(
            color: Color(0xFF1976D2),
            shape: BoxShape.circle,
          ),
        ),
        headerStyle: HeaderStyle(
          formatButtonVisible: false,
          titleCentered: true,
          titleTextStyle: GoogleFonts.inter(
            fontSize: 16.0,
            fontWeight: FontWeight.w600,
            color: textDark,
          ),
          leftChevronIcon: Icon(Icons.chevron_left, color: primaryBlue),
          rightChevronIcon: Icon(Icons.chevron_right, color: primaryBlue),
        ),
        daysOfWeekStyle: DaysOfWeekStyle(
          weekdayStyle: GoogleFonts.inter(
            color: textLight,
            fontWeight: FontWeight.w500,
          ),
          weekendStyle: GoogleFonts.inter(
            color: primaryBlue,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _buildStatsAndDuaSection() {
    if (_isLoadingData) return SizedBox.shrink();

    int completed =
        _prayerHistoryForSelectedUser.where((p) => p.completed).length;
    int missed =
        _prayerHistoryForSelectedUser.where((p) => !p.completed).length;
    int total = _prayerHistoryForSelectedUser.length;
    double completionRate = total > 0 ? (completed / total) : 0.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Prayer Stats (using user history's style)
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color:
                PrayerCardHistory
                    .pureWhite, // Use pureWhite for card background
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.lightBlue, width: 1),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 5,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            children: [
              Text(
                "Prayer Stats for ${DateFormat('MMMM d, yyyy').format(_selectedDay)}",
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1976D2),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  StatusHistory.buildEnhancedStatItem(
                    completed,
                    "Completed",
                    Icons.check_circle_rounded,
                    Color(0xFF1976D2),
                  ),
                  StatusHistory.buildEnhancedStatItem(
                    missed,
                    "Missed",
                    Icons.cancel_rounded,
                    Colors.red.shade600,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              if (total > 0) ...[
                LinearProgressIndicator(
                  value: completionRate,
                  backgroundColor: Colors.red.shade100,
                  valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF1976D2)),
                  minHeight: 10,
                ),
                SizedBox(height: 4),
                Text(
                  "${(completionRate * 100).toStringAsFixed(0)}% Prayers Completed",
                  style: GoogleFonts.inter(
                    color: Color(0xFF1976D2),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),
        // Dua Status
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.lightBlueAccent,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color:
                  _duaReadStatusForSelectedUser
                      ? Color(0xFF1976D2).withOpacity(0.5)
                      : errorRed.withOpacity(0.3),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 5,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              Icon(
                _duaReadStatusForSelectedUser
                    ? Icons.task_alt
                    : Icons.highlight_off,
                color:
                    _duaReadStatusForSelectedUser
                        ? Color(0xFF1976D2)
                        : errorRed,
                size: 24,
              ),
              const SizedBox(width: 12),
              Text(
                "Daily Dua Read: ",
                style: GoogleFonts.inter(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: Colors.black,
                ),
              ),
              Text(
                _duaReadStatusForSelectedUser ? "Yes" : "No",
                style: GoogleFonts.inter(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color:
                      _duaReadStatusForSelectedUser
                          ? Color(0xFF1976D2)
                          : errorRed,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
