import 'dart:developer';
import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:async'; // Import for StreamSubscription
import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:prayer_message/controllers/prayer_controller.dart';
// import 'package:prayer_message/controllers/prayer_history_controller.dart';

class UserController extends GetxController {
  final _currentUser = Rxn<User>();
  final _currentUserRole = RxnString();
  final _currentAdminId = RxnString();
  final _isLoading = false.obs;
  final _adminLastSeen = Rxn<Timestamp>();
  final _isAdminOnline = false.obs;
  StreamSubscription? _adminStatusSubscription;

  User? get currentUser => _currentUser.value;
  String? get currentUserRole => _currentUserRole.value;
  String? get currentAdminId => _currentAdminId.value;
  bool get isLoading => _isLoading.value;
  bool get isAdminOnline => _isAdminOnline.value;


  @override
  void onInit() {
    super.onInit();
    FirebaseAuth.instance.authStateChanges().listen((user) async {
      if (user != null) {
        await fetchUserData(user);
      } else {
        _currentUser.value = null;
        _currentUserRole.value = null;
        _currentAdminId.value = null;
        _adminStatusSubscription?.cancel();
        _adminStatusSubscription = null;
        _isAdminOnline.value = false;
        _adminLastSeen.value = null;
        _isLoading.value = false;
      }
    });
  }

  void _listenToAdminStatus(String adminId) {
    _adminStatusSubscription?.cancel(); // Cancel previous subscription if any
    _adminStatusSubscription = FirebaseFirestore.instance
        .collection('admin')
        .doc(adminId)
        .snapshots()
        .listen((docSnapshot) {
      if (docSnapshot.exists && docSnapshot.data() != null) {
        final data = docSnapshot.data()!;
        final lastSeen = data['lastSeen'] as Timestamp?;
        _adminLastSeen.value = lastSeen;
        if (lastSeen != null) {
          // Consider online if last seen within the last 5 minutes
          final fiveMinutesAgo = DateTime.now().subtract(const Duration(minutes: 5));
          _isAdminOnline.value = lastSeen.toDate().isAfter(fiveMinutesAgo);
        } else {
          _isAdminOnline.value = false; // No lastSeen info, assume offline
        }
      } else {
        _isAdminOnline.value = false; // Admin doc doesn't exist or no data
      }
    }, onError: (error) {
      log('Error listening to admin status: $error');
      _isAdminOnline.value = false;
    });
  }

  Future<void> fetchUserData(User authUser) async {
    setLoading(true);
    try {
      _currentUser.value = authUser;
      log('Fetching user data for UID: ${authUser.uid}');

      // Check if user is an admin
      final adminDoc = await FirebaseFirestore.instance.collection('admin').doc(authUser.uid).get();
      if (adminDoc.exists) {
        _currentUserRole.value = adminDoc.data()?['role'] ?? 'admin';
        _currentAdminId.value = authUser.uid;
        log('User is admin, role: ${_currentUserRole.value}, adminId: ${_currentAdminId.value}');
      } else {
        // Search for user under an admin
        final adminsSnapshot = await FirebaseFirestore.instance.collection('admin').limit(10).get();
        for (var admin in adminsSnapshot.docs) {
          final userDoc = await FirebaseFirestore.instance
              .collection('admin')
              .doc(admin.id)
              .collection('users')
              .doc(authUser.uid)
              .get();
          if (userDoc.exists) {
            _currentUserRole.value = userDoc.data()?['role'] ?? 'user';
            _currentAdminId.value = admin.id;
            log('User found under admin, role: ${_currentUserRole.value}, adminId: ${_currentAdminId.value}');
            break;
          }
        }
        // Fallback if not found
        if (_currentUserRole.value == null) {
          _currentUserRole.value = 'user';
          _currentAdminId.value = adminsSnapshot.docs.isNotEmpty ? adminsSnapshot.docs.first.id : 'default_admin';
          log('User role not found, defaulted to user, adminId: ${_currentAdminId.value}');
        }
      }

      if (_currentAdminId.value != null) {
        _listenToAdminStatus(_currentAdminId.value!);
      } else {
        _adminStatusSubscription?.cancel();
        _isAdminOnline.value = false;
      }
    } catch (e) {
      log('Error fetching user data: $e');
      _currentUserRole.value = null;
      _currentAdminId.value = null;
      _isAdminOnline.value = false; // Ensure reset on error
    } finally {
      setLoading(false);
    }
  }

  void setLoading(bool value) {
    _isLoading.value = value;
  }

  Future<void> signOut() async {
    try {
      setLoading(true);
      // Sign out from Firebase
      await FirebaseAuth.instance.signOut();
      
      // Clear local state
      _currentUser.value = null;
      _currentUserRole.value = null;
      _currentAdminId.value = null;
      _adminStatusSubscription?.cancel();
      _isAdminOnline.value = false;
      _adminLastSeen.value = null;
      
      // Navigate to login screen and clear all previous routes
      Get.offAllNamed('/login');
    } catch (e) {
      log('Error during sign out: $e');
    } finally {
      setLoading(false);
    }
  }

  @override
  void onClose() {
    _adminStatusSubscription?.cancel();
    // any other streams or controllers
    super.onClose();
  }
} 