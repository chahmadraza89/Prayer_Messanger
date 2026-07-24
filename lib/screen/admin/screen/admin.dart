// ignore_for_file: deprecated_member_use, use_build_context_synchronously
import 'package:prayer_message/screen/admin/widget/common_widget.dart' as status_card;

import '../../../export/import.dart';

class AdminPanelScreen extends StatefulWidget {
  const AdminPanelScreen({super.key});

  @override
  State<AdminPanelScreen> createState() => _AdminPanelScreenState();
}

class _AdminPanelScreenState extends State<AdminPanelScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Professional color scheme
  static const Color primaryBlue = Color(0xFF1565C0);
  static const Color lightBlue = Color(0xFF42A5F5);
  static const Color darkBlue = Color(0xFF0D47A1);
  static const Color accentBlue = Color(0xFF2196F3);
  static const Color backgroundGray = Color(0xFFF8F9FA);
  static const Color cardWhite = Colors.white;
  static const Color textDark = Color(0xFF263238);
  static const Color textLight = Color(0xFF546E7A);
  static const Color successGreen = Color(0xFF4CAF50);
  static const Color warningOrange = Color(0xFFFF9800);
  static const Color errorRed = Color(0xFFF44336);

  Future<void> _updateUserRole(String userId, String currentRole) async {
    final newRole = currentRole == 'admin' ? 'user' : 'admin';
    try {
      await _firestore
          .collection('admin')
          .doc(FirebaseAuth.instance.currentUser!.uid)
          .collection('users')
          .doc(userId)
          .update({'role': newRole, 'updatedAt': FieldValue.serverTimestamp()});
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(Icons.check_circle, color: Colors.white, size: 20),
              SizedBox(width: 8),
              Text(
                'User role updated to $newRole', // Fixed: Using GoogleFonts.inter
                style: GoogleFonts.inter(fontWeight: FontWeight.w500),
              ),
            ],
          ),
          backgroundColor: successGreen,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(Icons.error, color: Colors.white, size: 20),
              SizedBox(width: 8),
              Flexible(
                child: Text(
                  'Failed to update user role: $e',
                  style: GoogleFonts.inter(fontWeight: FontWeight.w500), // Fixed: Using GoogleFonts.inter
                ),
              ),
            ],
          ),
          backgroundColor: errorRed,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
    }
  }

  @override
  void initState() {
    _tabController = TabController(length: 3, vsync: this);
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _animationController.forward();
    super.initState();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _deleteUser(String userId, String email) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: Row(
              children: [
                Icon(Icons.warning, color: warningOrange, size: 24),
                SizedBox(width: 8),
                Text(
                  'Delete User',
                  style: GoogleFonts.inter(
                    fontWeight: FontWeight.w600, // Fixed: Using GoogleFonts.inter
                    color: textDark,
                  ),
                ),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'This action cannot be undone.',
                  style: GoogleFonts.inter(
                    color: errorRed,
                    fontWeight: FontWeight.w500, // Fixed: Using GoogleFonts.inter
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Are you sure you want to delete user: $email?',
                  style: GoogleFonts.inter(color: textLight),
                ), // Fixed: Using GoogleFonts.inter
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                style: TextButton.styleFrom(
                  foregroundColor: textLight,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(
                  'Cancel', // Fixed: Using GoogleFonts.inter
                  style: GoogleFonts.inter(fontWeight: FontWeight.w500),
                ),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(context, true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: errorRed,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  elevation: 0,
                ),
                child: Text( // Fixed: Using GoogleFonts.inter
                  'Delete',
                  style: GoogleFonts.inter(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
    );

    if (confirmed == true) {
      try {
        await _firestore
            .collection('admin')
            .doc(FirebaseAuth.instance.currentUser!.uid)
            .collection('users')
            .doc(userId)
            .delete();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Icon(Icons.delete_sweep, color: Colors.white, size: 20),
                SizedBox(width: 8),
                Text(
                  'User deleted successfully', // Fixed: Using GoogleFonts.inter
                  style: GoogleFonts.inter(fontWeight: FontWeight.w500),
                ),
              ],
            ),
            backgroundColor: successGreen,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Icon(Icons.error, color: Colors.white, size: 20),
                SizedBox(width: 8),
                Flexible(
                  child: Text(
                    'Failed to delete user: $e',
                    style: GoogleFonts.inter(fontWeight: FontWeight.w500), // Fixed: Using GoogleFonts.inter
                  ),
                ),
              ],
            ),
            backgroundColor: errorRed,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final userController = Get.find<UserController>();

    if (userController.isLoading ||
        userController.currentUserRole != 'admin' ||
        userController.currentUser == null) {
      return Scaffold(
        backgroundColor: backgroundGray,
        body: Center(
          child:
              userController.isLoading
                  ? Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircularProgressIndicator(
                        color: primaryBlue,
                        strokeWidth: 3,
                      ),
                      SizedBox(height: 20),
                      Text(
                        'Loading Admin Panel...',
                        style: GoogleFonts.inter( // Fixed: Using GoogleFonts.inter
                          fontSize: 16,
                          color: textLight,
                        ),
                      ),
                    ],
                  )
                  : Container(
                    padding: EdgeInsets.all(24),
                    margin: EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: cardWhite,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 10,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.lock, color: errorRed, size: 48),
                        SizedBox(height: 16),
                        Text(
                          'Access Denied',
                          style: GoogleFonts.inter( // Fixed: Using GoogleFonts.inter
                            fontSize: 24,
                            fontWeight: FontWeight.w600,
                            color: textDark,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Admin privileges required',
                          style: GoogleFonts.inter( // Fixed: Using GoogleFonts.inter
                            fontSize: 16,
                            color: textLight,
                          ),
                        ),
                      ],
                    ),
                  ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: backgroundGray,
      appBar: AppBar(
        backgroundColor: cardWhite,
        elevation: 0,
        shadowColor: Colors.black.withOpacity(0.1),
        title: Row(
          children: [
            Container(
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [primaryBlue, lightBlue],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                Icons.admin_panel_settings,
                color: Colors.white,
                size: 20,
              ),
            ),
            SizedBox(width: 12),
            Text(
              'Admin Panel',
              style: GoogleFonts.inter(
                fontSize: 22, // Fixed: Using GoogleFonts.inter
                fontWeight: FontWeight.w700,
                color: textDark,
              ),
            ),
          ],
        ),
        actions: [
          Container(
            margin: EdgeInsets.only(right: 8),
            child: IconButton(
              icon: Icon(Icons.logout, color: errorRed, size: 22),
              onPressed: () async {
                await userController.signOut();
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  '/login',
                  (route) => false,
                );
              },
            ),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(80),
          child: Container(
            margin: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            decoration: BoxDecoration(
              color: cardWhite,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey.withOpacity(0.2)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: TabBar(
              controller: _tabController,
              indicator: BoxDecoration(
                gradient: LinearGradient(
                  colors: [primaryBlue, lightBlue],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: primaryBlue.withOpacity(0.3),
                    blurRadius: 8,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              indicatorSize: TabBarIndicatorSize.tab,
              indicatorPadding: const EdgeInsets.all(6),
              labelColor: Colors.white,
              unselectedLabelColor: textLight,
              labelStyle: GoogleFonts.inter(
                fontWeight: FontWeight.w600, // Fixed: Using GoogleFonts.inter
                fontSize: 14,
              ),
              unselectedLabelStyle: GoogleFonts.inter(
                fontWeight: FontWeight.w500, // Fixed: Using GoogleFonts.inter
                fontSize: 14,
              ),
              splashFactory: NoSplash.splashFactory,
              overlayColor: MaterialStateProperty.all(Colors.transparent),
              tabs: const [
                Tab(
                  height: 50,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.people, size: 20),
                      SizedBox(width: 8),
                      Text("Users"),
                    ],
                  ),
                ),
                Tab(
                  height: 50,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.history, size: 20),
                      SizedBox(width: 8),
                      Text("History"),
                    ],
                  ),
                ),
                Tab(
                  height: 50,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.book, size: 20),
                      SizedBox(width: 8),
                      Text("Dwa"),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: TabBarView(
          controller: _tabController,
          children: [
            SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 20),
                  Container(
                    margin: EdgeInsets.symmetric(horizontal: 20),
                    padding: EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [primaryBlue, darkBlue],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: primaryBlue.withOpacity(0.3),
                          blurRadius: 12,
                          offset: Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Welcome back, Admin!',
                                style: GoogleFonts.inter(
                                  fontSize: 20, // Fixed: Using GoogleFonts.inter
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                              SizedBox(height: 8),
                              Text(
                                'Manage your users and monitor activity',
                                style: GoogleFonts.inter(
                                  fontSize: 14, // Fixed: Using GoogleFonts.inter
                                  color: Colors.white.withOpacity(0.8),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(Icons.dashboard, color: Colors.white, size: 32),
                      ],
                    ),
                  ),
                  SizedBox(height: 24),
                  Container(
                    margin: EdgeInsets.symmetric(horizontal: 20),
                    child: StreamBuilder<QuerySnapshot>(
                      stream:
                          _firestore
                              .collection('admin')
                              .doc(userController.currentUser!.uid)
                              .collection('users')
                              .snapshots(),
                      builder: (context, snapshot) {
                        if (!snapshot.hasData) {
                          return Container(
                            padding: EdgeInsets.all(40),
                            decoration: BoxDecoration(
                              color: cardWhite,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Center(
                              child: CircularProgressIndicator(
                                color: primaryBlue,
                              ),
                            ),
                          );
                        }
                        final users = snapshot.data!.docs;
                        final totalUsers = users.length;
                        final adminCount =
                            users
                                .where(
                                  (doc) =>
                                      (doc.data()
                                          as Map<String, dynamic>)['role'] ==
                                      'admin',
                                )
                                .length;
                        final userCount = totalUsers - adminCount;

                        return Row(
                          children: [
                            status_card.buildStatCard(
                              'Total',
                              totalUsers.toString(),
                              accentBlue,
                            ),
                            SizedBox(width: 12),
                            status_card.buildStatCard(
                              'Admins',
                              adminCount.toString(),
                              warningOrange,
                            ),
                            SizedBox(width: 12),
                            buildStatCard(
                              'Users',
                              userCount.toString(),
                              successGreen,
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                  SizedBox(height: 32),
                  buildSectionHeader('User Management', Icons.people),
                  SizedBox(height: 8),
                  StreamBuilder<QuerySnapshot>(
                    stream:
                        _firestore
                            .collection('admin')
                            .doc(userController.currentUser!.uid)
                            .collection('users')
                            .orderBy('createdAt', descending: true)
                            .snapshots(),
                    builder: (context, snapshot) {
                      if (snapshot.hasError) {
                        return Container(
                          margin: EdgeInsets.all(20),
                          padding: EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: cardWhite,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Center(
                            child: Column(
                              children: [
                                Icon(
                                  Icons.error_outline,
                                  size: 48,
                                  color: errorRed,
                                ),
                                SizedBox(height: 16),
                                Text(
                                  'Something went wrong',
                                  style: GoogleFonts.inter(
                                    fontSize: 16, // Fixed: Using GoogleFonts.inter
                                    color: errorRed,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }

                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return Container(
                          margin: EdgeInsets.all(20),
                          padding: EdgeInsets.all(40),
                          decoration: BoxDecoration(
                            color: cardWhite,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Center(
                            child: CircularProgressIndicator(
                              color: primaryBlue,
                              strokeWidth: 3,
                            ),
                          ),
                        );
                      }

                      if (snapshot.data!.docs.isEmpty) {
                        return Container(
                          margin: EdgeInsets.all(20),
                          padding: EdgeInsets.all(40),
                          decoration: BoxDecoration(
                            color: cardWhite,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: Colors.grey.withOpacity(0.2),
                            ),
                          ),
                          child: Center(
                            child: Column(
                              children: [
                                Icon(
                                  Icons.people_outline,
                                  size: 64,
                                  color: textLight,
                                ),
                                SizedBox(height: 16),
                                Text(
                                  'No users found',
                                  style: GoogleFonts.inter(
                                    fontSize: 18, // Fixed: Using GoogleFonts.inter
                                    fontWeight: FontWeight.w600,
                                    color: textDark,
                                  ),
                                ),
                                SizedBox(height: 8),
                                Text(
                                  'Users will appear here when they join',
                                  style: GoogleFonts.inter(
                                  fontSize: 14, // Fixed: Using GoogleFonts.inter
                                    color: textLight,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }

                      return Column(
                        children: [
                          ...snapshot.data!.docs
                              .map(
                                (doc) => UserCardWidget(
                                  doc: doc,
                                  onUpdateRole: _updateUserRole,
                                  onDeleteUser: _deleteUser,
                                ),
                              )
                              ,
                          SizedBox(height: 20),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
            UserPrayerStatsScreen(),
            Dwa()
          ],
        ),
      ),
    );
  }
}
