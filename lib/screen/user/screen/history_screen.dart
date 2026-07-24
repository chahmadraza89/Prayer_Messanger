// lib/screen/prayer_history_screen.dart
// ignore_for_file: deprecated_member_use

import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:prayer_message/firebase/model/prayer_history.dart';
import 'package:prayer_message/controllers/prayer_history_controller.dart';
import 'package:prayer_message/screen/user/widget/prayer_card_history.dart';
import 'package:table_calendar/table_calendar.dart';

class HistoryScreen extends StatefulWidget {
  final TabController? tabController;
  const HistoryScreen({super.key, this.tabController});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen>
    with TickerProviderStateMixin { // Changed from SingleTickerProviderStateMixin to TickerProviderStateMixin
  TabController? _internalTabController;
  late AnimationController _fadeController;
  final prayerHistoryController = Get.find<PrayerHistoryController>();
  final _calendarFormat = CalendarFormat.month.obs;
  final _focusedDay = DateTime.now().obs;
  final _selectedDay = DateTime.now().obs;

  // Enhanced Color Palette
  static const Color primaryGreen = Color(0xFF1B5E20);
  static const Color lightGreen = Color(0xFF4CAF50);
  static const Color paleGreen = Color(0xFFE8F5E8);
  static const Color mintGreen = Color(0xFFF1F8E9);
  static const Color pureWhite = Color(0xFFFFFFFF);
  static const Color accentGold = Color(0xFFFFB300);
  static const Color cardShadow = Color(0x1A000000);

  // Get the appropriate tab controller
  TabController get _tabController => widget.tabController ?? _internalTabController!;

  @override
  void initState() {
    super.initState();
    // Only create internal tab controller if none is provided
    if (widget.tabController == null) {
      _internalTabController = TabController(length: 2, vsync: this);
    }
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    _loadPrayersForDay(_selectedDay.value);
    _fadeController.forward();
  }

  void _loadPrayersForDay(DateTime day) async {
    _fadeController.reset();
    final prayers = await prayerHistoryController.getHistoryForDate(day);
    prayerHistoryController.updateSelectedDayPrayers(prayers);
    _fadeController.forward();
  }

  @override
  void dispose() {
    // Only dispose internal tab controller if we created it
    _internalTabController?.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FBF8),
      body: CustomScrollView(
        slivers: [
          _buildSliverAppBar(),
          SliverToBoxAdapter(
            child: Obx(() {
              if (prayerHistoryController.isLoading) {
                return _buildLoadingState();
              }

              if (prayerHistoryController.errorMessage != null) {
                return _buildErrorState();
              }

              return Column(
                children: [_buildEnhancedCalendar(), _buildTabSection()],
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildSliverAppBar() {
    return SliverAppBar(
      expandedHeight: 120,
      floating: false,
      pinned: true,
      elevation: 0,
      backgroundColor: pureWhite,
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                primaryGreen.withOpacity(0.1),
                lightGreen.withOpacity(0.05),
              ],
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: primaryGreen.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(
                      Icons.calendar_month_rounded,
                      color: primaryGreen,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Prayer History',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: primaryGreen,
                            letterSpacing: -0.5,
                          ),
                        ),
                        Text(
                          'Track your spiritual journey',
                          style: TextStyle(
                            fontSize: 14,
                            color: primaryGreen.withOpacity(0.7),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingState() {
    return SizedBox(
      height: 400,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: pureWhite,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: cardShadow,
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(primaryGreen),
                strokeWidth: 3,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Loading your prayers...',
              style: TextStyle(
                color: primaryGreen.withOpacity(0.7),
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState() {
    return Container(
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: pureWhite,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.red.withOpacity(0.2)),
        boxShadow: [
          BoxShadow(
            color: cardShadow,
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.red.withOpacity(0.1),
              borderRadius: BorderRadius.circular(50),
            ),
            child: Icon(
              Icons.error_outline_rounded,
              color: Colors.red,
              size: 32,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Oops! Something went wrong',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.red.shade700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            prayerHistoryController.errorMessage!,
            style: TextStyle(color: Colors.red.shade600, fontSize: 14),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: () => _loadInitialData(),
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Try Again'),
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryGreen,
              foregroundColor: pureWhite,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEnhancedCalendar() {
    return AnimatedBuilder(
      animation: _fadeController,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, (1 - _fadeController.value) * 50),
          child: Opacity(
            opacity: _fadeController.value,
            child: Container(
              margin: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.lightGreen,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: cardShadow,
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        GestureDetector(
                          onTap: () {
                            final previousMonth = DateTime(
                              _focusedDay.value.year,
                              _focusedDay.value.month - 1,
                            );
                            setState(() {
                              _focusedDay.value = previousMonth;
                            });
                          },
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: primaryGreen.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: primaryGreen.withOpacity(0.2),
                              ),
                            ),
                            child: Icon(
                              Icons.chevron_left_rounded,
                              color: primaryGreen,
                              size: 20,
                            ),
                          ),
                        ),
                        Column(
                          children: [
                            Text(
                              _getMonthName(_focusedDay.value.month),
                              style: TextStyle(
                                color: primaryGreen,
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                letterSpacing: -0.5,
                              ),
                            ),
                            Text(
                              _focusedDay.value.year.toString(),
                              style: TextStyle(
                                color: primaryGreen.withOpacity(0.7),
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                        GestureDetector(
                          onTap: () {
                            final nextMonth = DateTime(
                              _focusedDay.value.year,
                              _focusedDay.value.month + 1,
                            );
                            setState(() {
                              _focusedDay.value = nextMonth;
                            });
                          },
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: primaryGreen.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: primaryGreen.withOpacity(0.2),
                              ),
                            ),
                            child: Icon(
                              Icons.chevron_right_rounded,
                              color: primaryGreen,
                              size: 20,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  TableCalendar(
                    firstDay: DateTime.utc(2024, 1, 1),
                    lastDay: DateTime.utc(2025, 12, 31),
                    focusedDay: _focusedDay.value,
                    calendarFormat: _calendarFormat.value,
                    selectedDayPredicate: (day) {
                      return isSameDay(_selectedDay.value, day);
                    },
                    onDaySelected: (selectedDay, focusedDay) {
                      setState(() {
                        _selectedDay.value = selectedDay;
                        _focusedDay.value = focusedDay;
                      });
                      _loadPrayersForDay(selectedDay);
                    },
                    onFormatChanged: (format) {
                      setState(() {
                        _calendarFormat.value = format;
                      });
                    },
                    onPageChanged: (focusedDay) {
                      _focusedDay.value = focusedDay;
                    },
                    calendarStyle: CalendarStyle(
                      selectedDecoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [primaryGreen, lightGreen],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: primaryGreen.withOpacity(0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      todayDecoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            accentGold.withOpacity(0.3),
                            accentGold.withOpacity(0.1),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        border: Border.all(color: accentGold, width: 2),
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: accentGold.withOpacity(0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      defaultDecoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        color: Colors.transparent,
                      ),
                      weekendDecoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        color: Colors.red.withOpacity(0.05),
                      ),
                      holidayDecoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      weekendTextStyle: TextStyle(
                        color: Colors.red.shade400,
                        fontWeight: FontWeight.w600,
                      ),
                      selectedTextStyle: const TextStyle(
                        color: pureWhite,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  String _getMonthName(int month) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return months[month - 1];
  }

  Widget _buildTabSection() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: pureWhite,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: cardShadow,
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildEnhancedTabBar(),
          SizedBox(
            height: 500,
            child: TabBarView(
              controller: _tabController,
              children: [_buildPrayerList(), _buildStatistics()],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEnhancedTabBar() {
    return Container(
      margin: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: paleGreen.withOpacity(0.5),
        borderRadius: BorderRadius.circular(16),
      ),
      child: TabBar(
        controller: _tabController,
        indicator: BoxDecoration(
          gradient: LinearGradient(
            colors: [primaryGreen, lightGreen],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: primaryGreen.withOpacity(0.3),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        labelColor: pureWhite,
        unselectedLabelColor: primaryGreen.withOpacity(0.7),
        labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        unselectedLabelStyle: const TextStyle(
          fontWeight: FontWeight.w500,
          fontSize: 14,
        ),
        tabs: [
          Tab(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.list_alt_rounded, size: 18),
                const SizedBox(width: 8),
                Text('Prayers'),
              ],
            ),
          ),
          Tab(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.analytics_rounded, size: 18),
                const SizedBox(width: 8),
                Text('Stats'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPrayerList() {
    return AnimatedBuilder(
      animation: _fadeController,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset((1 - _fadeController.value) * 100, 0),
          child: Opacity(
            opacity: _fadeController.value,
            child: Obx(() {
              final prayers = prayerHistoryController.selectedDayPrayers;
              if (prayers.isEmpty) {
                return _buildEnhancedEmptyState();
              }

              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: prayers.length,
                itemBuilder: (context, index) {
                  final prayer = prayers[index];
                  return _buildEnhancedPrayerCard(prayer, index);
                },
              );
            }),
          ),
        );
      },
    );
  }

  Widget _buildEnhancedEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [paleGreen, mintGreen],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(50),
            ),
            child: Icon(
              Icons.mosque_outlined,
              size: 48,
              color: primaryGreen,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'No prayers found',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: primaryGreen,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Start your spiritual journey today',
            style: TextStyle(
              fontSize: 14,
              color: primaryGreen.withOpacity(0.7),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEnhancedPrayerCard(PrayerHistoryModel prayer, int index) {
    return TweenAnimationBuilder<double>(
      duration: Duration(milliseconds: 300 + (index * 100)),
      tween: Tween(begin: 0.0, end: 1.0),
      builder: (context, value, child) {
        return Transform.translate(
          offset: Offset(0, (1 - value) * 50),
          child: Opacity(
            opacity: value,
            child: Container(
              margin: const EdgeInsets.only(bottom: 12),
              child: buildEnhancedPrayerCard(prayer, index),
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatistics() {
    return AnimatedBuilder(
      animation: _fadeController,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, (1 - _fadeController.value) * 50),
          child: Opacity(
            opacity: _fadeController.value,
            child: Obx(() {
              final selectedPrayers = prayerHistoryController.selectedDayPrayers;
              final completedPrayers = selectedPrayers.where((p) => p.completed).length;
              final totalPrayers = selectedPrayers.length;
              final missedPrayers = totalPrayers - completedPrayers;
              return SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildStatsHeader(),
                    const SizedBox(height: 20),
                    _buildStatsGrid(
                      completedPrayers.toDouble(),
                      totalPrayers.toDouble(),
                      missedPrayers.toDouble(),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              );
            }),
          ),
        );
      },
    );
  }

  Widget _buildStatsHeader() {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                primaryGreen.withOpacity(0.1),
                lightGreen.withOpacity(0.1),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Icon(Icons.analytics_rounded, color: primaryGreen, size: 24),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Daily Statistics',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: primaryGreen,
                  letterSpacing: -0.5,
                ),
              ),
              Text(
                'Your prayer performance today',
                style: TextStyle(
                  fontSize: 12,
                  color: primaryGreen.withOpacity(0.7),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStatsGrid(double completed, double total, double missed) {
    return Row(
      children: [
        Expanded(
          child: _buildEnhancedStatCard(
            completed,
            'Completed',
            Icons.check_circle_rounded,
            [lightGreen, primaryGreen],
            0,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildEnhancedStatCard(
            total,
            'Total',
            Icons.calendar_today_rounded,
            [primaryGreen, primaryGreen.withOpacity(0.8)],
            100,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildEnhancedStatCard(
            missed,
            'Missed',
            Icons.cancel_rounded,
            [Colors.red.shade400, Colors.red.shade600],
            200,
          ),
        ),
      ],
    );
  }

  Widget _buildEnhancedStatCard(
    double value,
    String label,
    IconData icon,
    List<Color> gradientColors,
    int delay,
  ) {
    return TweenAnimationBuilder<double>(
      duration: Duration(milliseconds: 600 + delay),
      tween: Tween(begin: 0.0, end: 1.0),
      builder: (context, animValue, child) {
        return Transform.scale(
          scale: 0.8 + (animValue * 0.2),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: gradientColors.map((c) => c.withOpacity(0.1)).toList(),
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: gradientColors.first.withOpacity(0.2),
                width: 1,
              ),
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: gradientColors,
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: pureWhite, size: 20),
                ),
                const SizedBox(height: 12),
                TweenAnimationBuilder<int>(
                  duration: Duration(milliseconds: 800 + delay),
                  tween: IntTween(begin: 0, end: value.toInt()),
                  builder: (context, animatedValue, child) {
                    return Text(
                      animatedValue.toString(),
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: gradientColors.first,
                      ),
                    );
                  },
                ),
                const SizedBox(height: 4),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: gradientColors.first.withOpacity(0.8),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}