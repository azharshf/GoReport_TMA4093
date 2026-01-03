import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import 'package:intl/intl.dart';

// --- FIREBASE IMPORTS ---
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// --- NAV IMPORTS ---
import '../auth/login_screen.dart';

// --- IMPORT OTHER SCREENS ---
import '../../help_center/help_center_screen.dart';
import '../../data_security_screen.dart';
import '../common/change_language_screen.dart';
import '../../services/language_service.dart';

// --- COLORS ---
const Color primaryGreen = Color(0xFF67E83D);
const Color kDarkBlue = Color(0xFF1E1E2C);
const Color kRedLogout = Color(0xFFFF5252);
const Color kLightBg = Color(0xFFF8F9FD);
const Color kWhite = Colors.white;

class PublicProfileScreen extends StatefulWidget {
  const PublicProfileScreen({super.key});

  @override
  State<PublicProfileScreen> createState() => _PublicProfileScreenState();
}

class _PublicProfileScreenState extends State<PublicProfileScreen> {
  // --- STATE VARIABLES ---
  String _name = 'Loading...';
  String _email = 'Loading...';
  String _phone = '+60 12-345 6789';
  bool _notificationsEnabled = true;
  bool _isLoading = true;
  File? _profileImage;
  String _selectedTimeRange = 'All Time';
  bool _isLoadingStats = false;

  // Stats State
  int _statTotalReports = 0;
  int _statSaved = 0;
  int _statDownloads = 0;
  int _statPublic = 0;

  final ImagePicker _picker = ImagePicker();
  final User? currentUser = FirebaseAuth.instance.currentUser;

  @override
  void initState() {
    super.initState();
    _loadProfileData();
    _fetchRealStats();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Refresh stats when screen becomes visible
    _fetchRealStats();
  }

  // --- FETCH USER'S REPORT DATA ---
  Future<void> _fetchRealStats() async {
    if (currentUser == null) return;

    setState(() => _isLoadingStats = true);

    try {
      final String uid = currentUser!.uid;
      final DateTime now = DateTime.now();

      // 1. Fetch User's Reports (for total count)
      QuerySnapshot myReportsSnapshot = await FirebaseFirestore.instance
          .collection('reports')
          .where('reportAuthor', isEqualTo: _name)
          .get();

      int total = 0;

      for (var doc in myReportsSnapshot.docs) {
        final data = doc.data() as Map<String, dynamic>;

        DateTime? dateToCheck = _parseDate(data['created']);

        // Check if this report falls within the selected time range
        if (_isDateInSelectedRange(dateToCheck, now)) {
          total++;
        }
      }

      // 2. Fetch Published Reports Count (same as public_home_screen displays)
      QuerySnapshot publishedReportsSnapshot = await FirebaseFirestore.instance
          .collection('reports')
          .where('status', isEqualTo: 'Published')
          .get();

      int public = publishedReportsSnapshot.docs.length;

      // 3. Fetch Saved Reports Count (reports saved by this user)
      QuerySnapshot savedSnapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('saved_reports')
          .get();

      int savedCount = savedSnapshot.docs.length;

      // 4. Fetch User's Downloaded Reports Count (unique downloads by this user)
      QuerySnapshot downloadedSnapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('downloaded_reports')
          .get();

      int downloadedCount = downloadedSnapshot.docs.length;

      if (mounted) {
        setState(() {
          // These stats are ONLY for the user's own reports
          _statTotalReports = total; // User's own created reports
          _statDownloads =
              downloadedCount; // Number of reports user has downloaded
          _statPublic =
              public; // ALL public reports visible in public_home_screen
          _statSaved = savedCount; // Reports saved by user
          _isLoadingStats = false;
        });
      }
    } catch (e) {
      debugPrint("Error fetching stats: $e");
      if (mounted) setState(() => _isLoadingStats = false);
    }
  }

  // Helper: Date Parser
  DateTime? _parseDate(dynamic dateField) {
    if (dateField == null) return null;
    if (dateField is Timestamp) {
      return dateField.toDate();
    } else if (dateField is String) {
      try {
        return DateTime.parse(dateField);
      } catch (_) {
        return null;
      }
    }
    return null;
  }

  // Helper: Date Range Logic
  bool _isDateInSelectedRange(DateTime? date, DateTime now) {
    if (_selectedTimeRange == 'All Time') return true;
    if (date == null) return false;

    if (_selectedTimeRange == 'This Month') {
      return date.year == now.year && date.month == now.month;
    } else if (_selectedTimeRange == 'This Year') {
      return date.year == now.year;
    }
    return true;
  }

  // --- LOAD PROFILE DATA ---
  Future<void> _loadProfileData() async {
    final prefs = await SharedPreferences.getInstance();
    String? imagePath = prefs.getString('userImagePath');
    if (imagePath != null && File(imagePath).existsSync()) {
      setState(() {
        _profileImage = File(imagePath);
      });
    }

    if (currentUser != null) {
      try {
        DocumentSnapshot userDoc = await FirebaseFirestore.instance
            .collection('users')
            .doc(currentUser!.uid)
            .get();

        if (userDoc.exists) {
          Map<String, dynamic> data = userDoc.data() as Map<String, dynamic>;
          setState(() {
            _name = data['fullName'] ?? data['name'] ?? 'User';
            _email = data['email'] ?? currentUser!.email ?? 'No Email';
            _phone = data['phone'] ?? '+60 12-345 6789';
            _isLoading = false;
          });
        } else {
          setState(() {
            _name = currentUser!.displayName ?? 'User';
            _email = currentUser!.email ?? 'No Email';
            _isLoading = false;
          });
        }
      } catch (e) {
        debugPrint("Error fetching Firebase data: $e");
        setState(() => _isLoading = false);
      }
    } else {
      setState(() => _isLoading = false);
    }
  }

  // --- SAVE PROFILE DATA ---
  Future<void> _saveProfileText(
    String newName,
    String newEmail,
    String newPhone,
  ) async {
    if (currentUser != null) {
      try {
        await FirebaseFirestore.instance
            .collection('users')
            .doc(currentUser!.uid)
            .update({
              'fullName': newName,
              'email': newEmail,
              'phone': newPhone,
            });

        if (mounted) _showSnackBar('Profile updated!', primaryGreen);
        _fetchRealStats(); // Refresh stats after update
      } catch (e) {
        _showSnackBar('Failed to save online', Colors.red);
      }
    }
  }

  // --- IMAGE PICKER ---
  Future<void> _pickImage() async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: ImageSource.gallery,
      );
      if (pickedFile != null) {
        final directory = await getApplicationDocumentsDirectory();
        final String fileName =
            'profile_${DateTime.now().millisecondsSinceEpoch}.jpg';
        final String newPath = path.join(directory.path, fileName);
        final File localImage = await File(pickedFile.path).copy(newPath);
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('userImagePath', newPath);

        setState(() {
          _profileImage = localImage;
        });
        if (mounted) _showSnackBar('Profile picture updated!', primaryGreen);
      }
    } catch (e) {
      _showSnackBar('Failed to update image', Colors.red);
    }
  }

  // --- LOAD SAVED IMAGE ---
  Future<void> _loadSavedImage() async {
    final prefs = await SharedPreferences.getInstance();
    String? imagePath = prefs.getString('userImagePath');
    if (imagePath != null && File(imagePath).existsSync()) {
      setState(() {
        _profileImage = File(imagePath);
      });
    }
  }

  // --- CHANGE PASSWORD DIALOG ---
  void _showChangePasswordDialog() {
    final currentPassController = TextEditingController();
    final newPassController = TextEditingController();
    final confirmPassController = TextEditingController();

    bool isLoading = false;
    bool isObscureCurrent = true;
    bool isObscureNew = true;
    bool isObscureConfirm = true;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          return Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
            backgroundColor: Colors.white,
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.blue[50],
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.lock_clock_outlined,
                      color: kDarkBlue,
                      size: 32,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    "Change Password",
                    style: GoogleFonts.poppins(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: kDarkBlue,
                    ),
                  ),
                  const SizedBox(height: 20),

                  _buildDialogTextField(
                    controller: currentPassController,
                    hint: "Current Password",
                    isObscure: isObscureCurrent,
                    onToggle: () => setDialogState(
                      () => isObscureCurrent = !isObscureCurrent,
                    ),
                  ),
                  const SizedBox(height: 12),

                  _buildDialogTextField(
                    controller: newPassController,
                    hint: "New Password",
                    isObscure: isObscureNew,
                    onToggle: () =>
                        setDialogState(() => isObscureNew = !isObscureNew),
                  ),
                  const SizedBox(height: 12),

                  _buildDialogTextField(
                    controller: confirmPassController,
                    hint: "Confirm New Password",
                    isObscure: isObscureConfirm,
                    onToggle: () => setDialogState(
                      () => isObscureConfirm = !isObscureConfirm,
                    ),
                  ),

                  const SizedBox(height: 24),

                  Row(
                    children: [
                      Expanded(
                        child: TextButton(
                          onPressed: isLoading
                              ? null
                              : () => Navigator.pop(context),
                          child: Text(
                            "Cancel",
                            style: GoogleFonts.poppins(
                              color: Colors.grey[600],
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: isLoading
                              ? null
                              : () async {
                                  if (newPassController.text !=
                                      confirmPassController.text) {
                                    _showSnackBar(
                                      "New passwords do not match",
                                      Colors.red,
                                    );
                                    return;
                                  }
                                  if (newPassController.text.length < 6) {
                                    _showSnackBar(
                                      "Password must be at least 6 characters",
                                      Colors.red,
                                    );
                                    return;
                                  }
                                  if (currentPassController.text.isEmpty) {
                                    _showSnackBar(
                                      "Please enter your current password",
                                      Colors.red,
                                    );
                                    return;
                                  }

                                  setDialogState(() => isLoading = true);

                                  try {
                                    User? user =
                                        FirebaseAuth.instance.currentUser;
                                    if (user != null && user.email != null) {
                                      AuthCredential credential =
                                          EmailAuthProvider.credential(
                                            email: user.email!,
                                            password:
                                                currentPassController.text,
                                          );
                                      await user.reauthenticateWithCredential(
                                        credential,
                                      );
                                      await user.updatePassword(
                                        newPassController.text,
                                      );

                                      if (mounted) {
                                        Navigator.pop(context);
                                        _showSnackBar(
                                          "Password updated successfully!",
                                          primaryGreen,
                                        );
                                      }
                                    } else {
                                      _showSnackBar(
                                        "Error: No active user found",
                                        Colors.red,
                                      );
                                    }
                                  } on FirebaseAuthException catch (e) {
                                    String err = "Update failed";
                                    if (e.code == 'wrong-password')
                                      err = "Current password is incorrect";
                                    if (e.code == 'weak-password')
                                      err = "New password is too weak";
                                    _showSnackBar(err, Colors.red);
                                  } catch (e) {
                                    _showSnackBar(
                                      "An error occurred. Please try again.",
                                      Colors.red,
                                    );
                                  } finally {
                                    if (mounted)
                                      setDialogState(() => isLoading = false);
                                  }
                                },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: kDarkBlue,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: isLoading
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                              : Text(
                                  "Update",
                                  style: GoogleFonts.poppins(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildDialogTextField({
    required TextEditingController controller,
    required String hint,
    required bool isObscure,
    required VoidCallback onToggle,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(12),
      ),
      child: TextField(
        controller: controller,
        obscureText: isObscure,
        style: GoogleFonts.poppins(color: kDarkBlue),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: GoogleFonts.poppins(color: Colors.grey[400], fontSize: 13),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
          suffixIcon: IconButton(
            icon: Icon(
              isObscure
                  ? Icons.visibility_off_rounded
                  : Icons.visibility_rounded,
              color: Colors.grey[400],
              size: 20,
            ),
            onPressed: onToggle,
          ),
        ),
      ),
    );
  }

  // --- SNACKBAR ---
  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: GoogleFonts.poppins(color: kWhite)),
        backgroundColor: color,
      ),
    );
  }

  // --- LOGOUT DIALOG ---
  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        backgroundColor: Colors.white,
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: kRedLogout.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.logout, color: kRedLogout, size: 32),
              ),
              const SizedBox(height: 20),
              Text(
                'Log Out',
                style: GoogleFonts.poppins(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: kDarkBlue,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Are you sure you want to log out?',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey),
              ),
              const SizedBox(height: 30),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text(
                        'Cancel',
                        style: GoogleFonts.poppins(
                          color: Colors.grey[600],
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () async {
                        await FirebaseAuth.instance.signOut();
                        if (mounted) {
                          Navigator.pushAndRemoveUntil(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const LoginScreen(),
                            ),
                            (route) => false,
                          );
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: kRedLogout,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        'Log Out',
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- EDIT PROFILE SHEET ---
  void _showEditProfileSheet() {
    final nameController = TextEditingController(text: _name);
    final emailController = TextEditingController(text: _email);
    final phoneController = TextEditingController(text: _phone);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (BuildContext context, StateSetter setModalState) {
          return Container(
            padding: EdgeInsets.only(
              left: 24,
              right: 24,
              top: 24,
              bottom: MediaQuery.of(context).viewInsets.bottom + 24,
            ),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  "Edit Profile",
                  style: GoogleFonts.poppins(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: kDarkBlue,
                  ),
                ),
                const SizedBox(height: 20),

                Center(
                  child: Stack(
                    children: [
                      CircleAvatar(
                        radius: 40,
                        backgroundColor: Colors.grey[200],
                        backgroundImage: _profileImage != null
                            ? FileImage(_profileImage!) as ImageProvider
                            : null,
                        child: _profileImage == null
                            ? const Icon(
                                Icons.person,
                                size: 40,
                                color: Colors.grey,
                              )
                            : null,
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: GestureDetector(
                          onTap: () async {
                            await _pickImage();
                            setModalState(() {});
                          },
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: const BoxDecoration(
                              color: primaryGreen,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.edit,
                              size: 14,
                              color: kDarkBlue,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                _buildTextField(
                  "Full Name",
                  nameController,
                  Icons.person_outline,
                ),
                const SizedBox(height: 16),
                _buildTextField(
                  "Email Address",
                  emailController,
                  Icons.email_outlined,
                ),
                const SizedBox(height: 16),
                _buildTextField(
                  "Phone Number",
                  phoneController,
                  Icons.phone_outlined,
                ),

                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: () async {
                      setState(() {
                        _name = nameController.text;
                        _email = emailController.text;
                        _phone = phoneController.text;
                      });

                      await _saveProfileText(
                        nameController.text,
                        emailController.text,
                        phoneController.text,
                      );
                      _fetchRealStats(); // Refresh stats

                      if (mounted) Navigator.pop(context);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: kDarkBlue,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: Text(
                      "Save Changes",
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildTextField(
    String label,
    TextEditingController controller,
    IconData icon,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Colors.grey[700],
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          decoration: InputDecoration(
            prefixIcon: Icon(icon, color: Colors.grey[400], size: 20),
            filled: true,
            fillColor: Colors.grey[50],
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
          ),
          style: GoogleFonts.poppins(color: kDarkBlue),
        ),
      ],
    );
  }

  void _handleUpgradeToPro() =>
      _showSnackBar('Upgrade to Pro coming soon!', primaryGreen);

  void _showRateAppDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text("Rate App", style: GoogleFonts.poppins()),
        content: Text("Coming soon!", style: GoogleFonts.poppins()),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Language>(
      valueListenable: languageNotifier,
      builder: (context, language, child) {
        String t(String key) => AppLocalizations.t(key, language.languageCode);

        return Scaffold(
          backgroundColor: kLightBg,
          appBar: AppBar(
            backgroundColor: kLightBg,
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            centerTitle: true,
            automaticallyImplyLeading: false,
            title: Text(
              t('profile'),
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: kDarkBlue,
              ),
            ),
          ),
          body: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : RefreshIndicator(
                  onRefresh: () async {
                    await _fetchRealStats();
                    await _loadProfileData();
                  },
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 10,
                    ),
                    child: Column(
                      children: [
                        // 1. PROFILE HEADER
                        FadeInSlide(delay: 0, child: _buildProfileHeader()),

                        const SizedBox(height: 30),

                        // 2. ACCOUNT STATISTICS SECTION
                        FadeInSlide(
                          delay: 0.05,
                          child: _buildAccountStatistics(),
                        ),

                        const SizedBox(height: 30),

                        // 3. SETTINGS SECTION
                        FadeInSlide(
                          delay: 0.1,
                          child: Column(
                            children: [
                              _buildSectionHeader("Account Settings"),
                              _buildMenuContainer([
                                _buildMenuItem(
                                  icon: Icons.person_outline_rounded,
                                  text: "Edit Profile",
                                  subtitle: "Name, Email, Phone, Photo",
                                  onTap: _showEditProfileSheet,
                                ),
                                _buildDivider(),
                                _buildMenuItem(
                                  icon: Icons.lock_clock_outlined,
                                  text: "Change Password",
                                  subtitle: "Update security credentials",
                                  onTap: _showChangePasswordDialog,
                                ),
                                _buildDivider(),
                                _buildMenuItem(
                                  icon: Icons.notifications_outlined,
                                  text: "Push Notifications",
                                  subtitle: _notificationsEnabled
                                      ? "On"
                                      : "Off",
                                  trailing: Switch(
                                    value: _notificationsEnabled,
                                    onChanged: (val) {
                                      setState(
                                        () => _notificationsEnabled = val,
                                      );
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            val
                                                ? "Notifications Enabled"
                                                : "Notifications Disabled",
                                          ),
                                          duration: const Duration(seconds: 1),
                                          behavior: SnackBarBehavior.floating,
                                          backgroundColor: kDarkBlue,
                                        ),
                                      );
                                    },
                                    activeColor: kDarkBlue,
                                    activeTrackColor: primaryGreen,
                                    inactiveThumbColor: Colors.white,
                                    inactiveTrackColor: Colors.grey[200],
                                  ),
                                  onTap: () {},
                                ),
                                _buildDivider(),
                                _buildMenuItem(
                                  icon: Icons.upgrade_rounded,
                                  text: "Upgrade to Pro",
                                  iconColor: primaryGreen,
                                  onTap: _handleUpgradeToPro,
                                ),
                                _buildDivider(),
                                _buildMenuItem(
                                  icon: Icons.language,
                                  text: t('change_lang'),
                                  onTap: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          const ChangeLanguageScreen(),
                                    ),
                                  ),
                                ),
                              ]),
                            ],
                          ),
                        ),

                        const SizedBox(height: 25),

                        // 4. INFORMATION SECTION
                        FadeInSlide(
                          delay: 0.2,
                          child: Column(
                            children: [
                              _buildSectionHeader("Information"),
                              _buildMenuContainer([
                                _buildMenuItem(
                                  icon: Icons.info_outline_rounded,
                                  text: "About GoReport",
                                  onTap: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => AboutScreen(),
                                    ),
                                  ),
                                ),
                                _buildDivider(),
                                _buildMenuItem(
                                  icon: Icons.support_agent_rounded,
                                  text: t('help_center'),
                                  onTap: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => const HelpCenterScreen(),
                                    ),
                                  ),
                                ),
                                _buildDivider(),
                                _buildMenuItem(
                                  icon: Icons.star_outline_rounded,
                                  text: "Rate GoReport",
                                  iconColor: Colors.orange,
                                  onTap: _showRateAppDialog,
                                ),
                                _buildDivider(),
                                _buildMenuItem(
                                  icon: Icons.lock_outline_rounded,
                                  text: t('privacy'),
                                  onTap: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          const DataSecurityScreen(),
                                    ),
                                  ),
                                ),
                              ]),
                            ],
                          ),
                        ),

                        const SizedBox(height: 40),

                        // 5. LOGOUT
                        FadeInSlide(
                          delay: 0.3,
                          child: TextButton(
                            onPressed: _showLogoutDialog,
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                vertical: 16,
                                horizontal: 30,
                              ),
                              backgroundColor: const Color(0xFFFFE5E5),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.logout_rounded,
                                  color: kRedLogout,
                                  size: 20,
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  t('logout'),
                                  style: GoogleFonts.poppins(
                                    color: kRedLogout,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: 30),
                        FadeInSlide(
                          delay: 0.4,
                          child: Text(
                            "Version 1.0.4 • GoReport Public",
                            style: GoogleFonts.poppins(
                              color: Colors.grey[400],
                              fontSize: 12,
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
        );
      },
    );
  }

  // --- WIDGET BUILDERS ---

  Widget _buildProfileHeader() {
    // Load saved image on build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadSavedImage();
    });

    return Column(
      children: [
        Stack(
          children: [
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.1),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: CircleAvatar(
                radius: 55,
                backgroundColor: Colors.grey[200],
                backgroundImage: _profileImage != null
                    ? FileImage(_profileImage!) as ImageProvider
                    : null,
                child: _profileImage == null
                    ? const Icon(Icons.person, size: 50, color: Colors.grey)
                    : null,
              ),
            ),
            Positioned(
              bottom: 0,
              right: 0,
              child: GestureDetector(
                onTap: _pickImage,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: primaryGreen,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                  child: const Icon(
                    Icons.camera_alt_rounded,
                    size: 18,
                    color: kDarkBlue,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          _name,
          style: GoogleFonts.poppins(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: kDarkBlue,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          _email,
          style: GoogleFonts.poppins(
            fontSize: 14,
            color: Colors.grey[600],
            fontWeight: FontWeight.w500,
          ),
        ),
        Text(
          _phone,
          style: GoogleFonts.poppins(
            fontSize: 14,
            color: Colors.grey[500],
            fontWeight: FontWeight.w400,
          ),
        ),
      ],
    );
  }

  Widget _buildAccountStatistics() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'ACCOUNT STATISTICS',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[400],
                  letterSpacing: 1.2,
                ),
              ),

              DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _selectedTimeRange,
                  icon: const Icon(
                    Icons.keyboard_arrow_down,
                    size: 16,
                    color: primaryGreen,
                  ),
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: primaryGreen,
                  ),
                  onChanged: (String? newValue) {
                    if (newValue != null) {
                      setState(() {
                        _selectedTimeRange = newValue;
                      });
                      _fetchRealStats();
                    }
                  },
                  items: <String>['All Time', 'This Year', 'This Month']
                      .map<DropdownMenuItem<String>>((String value) {
                        return DropdownMenuItem<String>(
                          value: value,
                          child: Text(value),
                        );
                      })
                      .toList(),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 10),

        if (_isLoadingStats)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(20.0),
              child: CircularProgressIndicator(color: primaryGreen),
            ),
          )
        else
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.5,
            children: [
              _buildStatCard(
                'Total Reports',
                '$_statTotalReports',
                Colors.green[50]!,
                Colors.green[700]!,
                Icons.description_outlined,
              ),
              _buildStatCard(
                'Saved',
                '$_statSaved',
                Colors.blue[50]!,
                Colors.blue[700]!,
                Icons.bookmark,
              ),
              _buildStatCard(
                'Downloads',
                '$_statDownloads',
                Colors.purple[50]!,
                Colors.purple[700]!,
                Icons.download_outlined,
              ),
              _buildStatCard(
                'Public',
                '$_statPublic',
                Colors.yellow[50]!,
                Colors.yellow[800]!,
                Icons.public_outlined,
              ),
            ],
          ),
      ],
    );
  }

  Widget _buildStatCard(
    String label,
    String count,
    Color bgColor,
    Color textColor,
    IconData icon,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: textColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 16, color: textColor),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    color: Colors.grey[700],
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            count,
            style: GoogleFonts.poppins(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 10, bottom: 10),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          title.toUpperCase(),
          style: GoogleFonts.poppins(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: Colors.grey[400],
            letterSpacing: 1.2,
          ),
        ),
      ),
    );
  }

  Widget _buildMenuContainer(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: kWhite,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.05),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(children: children),
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String text,
    String? subtitle,
    required VoidCallback onTap,
    Color? iconColor,
    Widget? trailing,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: (trailing != null && trailing is Switch) ? null : onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F6FA),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: iconColor ?? kDarkBlue, size: 22),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      text,
                      style: GoogleFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: kDarkBlue,
                      ),
                    ),
                    if (subtitle != null)
                      Text(
                        subtitle,
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                          color: Colors.grey[500],
                        ),
                      ),
                  ],
                ),
              ),
              trailing ??
                  Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 16,
                    color: Colors.grey[300],
                  ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDivider() {
    return Divider(
      height: 1,
      thickness: 1,
      color: Colors.grey[100],
      indent: 68,
      endIndent: 20,
    );
  }
}

// ==========================================
//   ABOUT GOREPORT SCREEN
// ==========================================
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final List<FeatureItem> features = [
      FeatureItem(
        icon: Icons.auto_graph_rounded,
        title: "Advanced Analytics",
        description: "Real-time insights and data visualization",
        color: primaryGreen,
      ),
      FeatureItem(
        icon: Icons.schedule_rounded,
        title: "Smart Scheduling",
        description: "Automated task and appointment management",
        color: Color(0xFF4A6CF7),
      ),
      FeatureItem(
        icon: Icons.description_rounded,
        title: "Report Generation",
        description: "Professional reports with customizable templates",
        color: Color(0xFFFF9F43),
      ),
      FeatureItem(
        icon: Icons.security_rounded,
        title: "Secure & Reliable",
        description: "End-to-end encryption for your data",
        color: Color(0xFF6C5CE7),
      ),
    ];

    final List<SocialLink> socialLinks = [
      SocialLink(
        icon: Icons.language_rounded,
        label: "Website",
        url: "https://goreport.com",
      ),
      SocialLink(
        icon: Icons.email_rounded,
        label: "Email",
        url: "mailto:support@goreport.com",
      ),
      SocialLink(
        icon: Icons.phone_rounded,
        label: "Call Us",
        url: "tel:+60 18-123 4567",
      ),
    ];

    return Scaffold(
      backgroundColor: Colors.white,
      body: CustomScrollView(
        slivers: [
          // App Bar
          SliverAppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            surfaceTintColor: Colors.transparent,
            pinned: true,
            leading: IconButton(
              icon: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.arrow_back_ios_new,
                  size: 16,
                  color: kDarkBlue,
                ),
              ),
              onPressed: () => Navigator.pop(context),
            ),
            title: Text(
              "About GoReport",
              style: GoogleFonts.poppins(
                color: kDarkBlue,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            centerTitle: true,
          ),

          // Main Content
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 24.0,
                vertical: 16,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // App Logo & Version
                  Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          primaryGreen.withOpacity(0.1),
                          Color(0xFF4A6CF7).withOpacity(0.1),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Container(
                          width: 100,
                          height: 100,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: primaryGreen.withOpacity(0.1),
                                blurRadius: 20,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: Icon(
                            Icons.auto_graph_rounded,
                            size: 50,
                            color: kDarkBlue,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // App Name
                  Text(
                    "GoReport",
                    style: GoogleFonts.poppins(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: kDarkBlue,
                    ),
                  ),

                  // Version with badge
                  Container(
                    margin: const EdgeInsets.only(top: 8),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: primaryGreen.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.verified_rounded,
                          color: primaryGreen,
                          size: 14,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          "Version 1.0.4 • Latest",
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: primaryGreen,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 40),

                  // App Description
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: kLightBg,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.grey[100]!),
                    ),
                    child: Column(
                      children: [
                        Text(
                          "Our Mission",
                          style: GoogleFonts.poppins(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: kDarkBlue,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          "GoReport is a comprehensive management platform designed to streamline administrative tasks, provide real-time scheduling monitoring, and generate professional reports for efficient workflow optimization.",
                          textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            color: Colors.grey[700],
                            height: 1.7,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 40),

                  // Key Features Section
                  Text(
                    "Key Features",
                    style: GoogleFonts.poppins(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: kDarkBlue,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Features Grid
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                          childAspectRatio: 1.1,
                        ),
                    itemCount: features.length,
                    itemBuilder: (context, index) {
                      final feature = features[index];
                      return _buildFeatureCard(feature);
                    },
                  ),
                  const SizedBox(height: 40),

                  // Team & Contact Section
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [kDarkBlue.withOpacity(0.05), Colors.white],
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      children: [
                        Text(
                          "Get in Touch",
                          style: GoogleFonts.poppins(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: kDarkBlue,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          "Have questions or feedback? We'd love to hear from you.",
                          textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                        ),
                        const SizedBox(height: 20),

                        // Social Links
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: socialLinks.map((link) {
                            return _buildSocialLink(link);
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 40),

                  // Company Info
                  Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.location_on_rounded,
                            size: 14,
                            color: Colors.grey[400],
                          ),
                          const SizedBox(width: 6),
                          Text(
                            "Universiti Malaysia Sarawak, Malaysia",
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: Colors.grey[400],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "© 2025 GoReport Inc. All rights reserved.",
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: Colors.grey[400],
                        ),
                      ),
                      const SizedBox(height: 20),

                      // App Store Badges (Optional)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _buildStoreBadge(
                            icon: Icons.apple_rounded,
                            label: "App Store",
                            color: kDarkBlue,
                          ),
                          const SizedBox(width: 12),
                          _buildStoreBadge(
                            icon: Icons.android_rounded,
                            label: "Google Play",
                            color: kDarkBlue,
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureCard(FeatureItem feature) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: Colors.grey[100]!),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: feature.color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(feature.icon, color: feature.color, size: 24),
          ),
          const SizedBox(height: 12),
          Text(
            feature.title,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.w600,
              fontSize: 14,
              color: kDarkBlue,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            feature.description,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 11,
              color: Colors.grey[600],
              height: 1.4,
            ),
            maxLines: 2,
          ),
        ],
      ),
    );
  }

  Widget _buildSocialLink(SocialLink link) {
    return InkWell(
      onTap: () {
        // Handle social link tap
        // Could use url_launcher package here
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(link.icon, size: 20, color: kDarkBlue),
            const SizedBox(height: 6),
            Text(
              link.label,
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: kDarkBlue,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStoreBadge({
    required IconData icon,
    required String label,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.1)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 8),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

// Supporting Data Classes
class FeatureItem {
  final IconData icon;
  final String title;
  final String description;
  final Color color;

  FeatureItem({
    required this.icon,
    required this.title,
    required this.description,
    required this.color,
  });
}

class SocialLink {
  final IconData icon;
  final String label;
  final String url;

  SocialLink({required this.icon, required this.label, required this.url});
}

// --- ANIMATION HELPER ---
class FadeInSlide extends StatelessWidget {
  final Widget child;
  final double delay;
  const FadeInSlide({super.key, required this.child, required this.delay});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder(
      tween: Tween<double>(begin: 0, end: 1),
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        double delayedValue = (value - (delay * 0.2)).clamp(0.0, 1.0);
        delayedValue = (delayedValue * (1 / (1 - (delay * 0.2)))).clamp(
          0.0,
          1.0,
        );
        return Opacity(
          opacity: delayedValue,
          child: Transform.translate(
            offset: Offset(0, 20 * (1 - delayedValue)),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}
