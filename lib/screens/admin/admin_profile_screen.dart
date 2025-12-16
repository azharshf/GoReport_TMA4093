import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart'; // Import Google Fonts
import '../auth/login_screen.dart'; 
import '../../help_center/help_center_screen.dart'; 
import '../../data_security_screen.dart';
import '../common/change_language_screen.dart'; 
import '../../services/language_service.dart'; 

// Colors
const Color kLimeGreen = Color(0xFFC0E945);
const Color kDarkBlue = Color(0xFF1E1E2C);
const Color kRedLogout = Color(0xFFFF5252);
const Color kGreyIconBg = Color(0xFFF5F5F5);

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Language>(
      valueListenable: languageNotifier,
      builder: (context, language, child) {
        String t(String key) => AppLocalizations.t(key, language.languageCode);

        return Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            automaticallyImplyLeading: false,
            title: Text(
              t('profile'),
              style: GoogleFonts.poppins( // Applied Poppins
                fontSize: 28, 
                fontWeight: FontWeight.bold, 
                color: kDarkBlue
              ),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.search, color: kDarkBlue, size: 28),
                onPressed: () {},
                tooltip: 'Search', // UX: Added tooltip
              ),
              const SizedBox(width: 10),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Profile Header
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Avatar with border
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: Colors.grey[200],
                        shape: BoxShape.circle,
                        border: Border.all(color: kLimeGreen, width: 2), // Visual pop
                        image: const DecorationImage(
                           image: NetworkImage("https://i.pravatar.cc/300"), // Placeholder
                           fit: BoxFit.cover
                        )
                      ),
                    ),
                    const SizedBox(width: 20),
                    // Name & Email
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Raynold\nAnak Kabai",
                            style: GoogleFonts.poppins(
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              color: kDarkBlue,
                              height: 1.2,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            "100853@siswa.unimas.my",
                            style: GoogleFonts.poppins(
                                fontSize: 12, color: Colors.grey[600]),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 20),
                
                // Quick Actions
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                     _buildQuickAction(Icons.edit_outlined, "Edit Profile", () {}),
                     _buildQuickAction(Icons.notifications_outlined, "Notifictions", () {}),
                  ],
                ),

                const SizedBox(height: 30),
                Divider(color: Colors.grey[100], thickness: 2),
                const SizedBox(height: 20),

                // 2. Menu Options
                _buildMenuItem(
                  icon: Icons.verified,
                  iconColor: Colors.white,
                  iconBgColor: const Color(0xFF2ECC71),
                  text: t('upgrade'),
                  onTap: () {},
                ),
                
                _buildMenuItem(
                  icon: Icons.language,
                  text: t('change_lang'),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => const ChangeLanguageScreen()),
                    );
                  },
                ),

                _buildMenuItem(
                  icon: Icons.support_agent,
                  text: t('help_center'),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => const HelpCenterScreen()),
                    );
                  },
                ),
                _buildMenuItem(
                  icon: Icons.star_border,
                  text: t('rate_app'),
                  onTap: () {},
                ),
                _buildMenuItem(
                  icon: Icons.visibility_outlined,
                  text: t('privacy'),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => const DataSecurityScreen()),
                    );
                  },
                ),

                const SizedBox(height: 10),

                // 3. Logout Button
                _buildMenuItem(
                  icon: Icons.logout,
                  iconColor: kRedLogout,
                  iconBgColor: kRedLogout.withOpacity(0.1),
                  text: t('logout'),
                  textColor: kRedLogout,
                  onTap: () => _showLogoutDialog(context, t),
                ),
                
                const SizedBox(height: 30),
                Center(
                  child: Text(
                    "Version 1.0.2",
                    style: GoogleFonts.poppins(color: Colors.grey[400], fontSize: 12),
                  ),
                )
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildQuickAction(IconData icon, String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(15),
      child: Container(
        width: 140,
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: kGreyIconBg,
          borderRadius: BorderRadius.circular(15),
        ),
        child: Column(
          children: [
            Icon(icon, color: kDarkBlue, size: 24),
            const SizedBox(height: 5),
            Text(label, style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w500))
          ],
        ),
      ),
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String text,
    required VoidCallback onTap,
    Color iconColor = Colors.black,
    Color iconBgColor = kGreyIconBg,
    Color textColor = kDarkBlue,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16), // Increased spacing
      child: Material(
        color: Colors.transparent,
        child: InkWell( // UX: Added Ripple effect
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: iconBgColor,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: iconColor, size: 24),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    text,
                    style: GoogleFonts.poppins(
                        fontSize: 16, fontWeight: FontWeight.w500, color: textColor),
                  ),
                ),
                Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey[300]),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showLogoutDialog(BuildContext context, Function t) {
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
                  shape: BoxShape.circle
                ),
                child: const Icon(Icons.logout, color: kRedLogout, size: 32),
              ),
              const SizedBox(height: 20),
              Text(
                t('logout'),
                style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.bold, color: kDarkBlue),
              ),
              const SizedBox(height: 8),
              Text(
                t('logout_confirm'),
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey),
              ),
              const SizedBox(height: 30),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Navigator.pop(context),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))
                      ),
                      child: Text(t('cancel'), style: GoogleFonts.poppins(color: Colors.grey[600], fontWeight: FontWeight.w600)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                         Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(
                              builder: (context) => const LoginScreen()),
                          (route) => false,
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: kRedLogout,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      child: Text(
                        t('logout'),
                        style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 14),
                      ),
                    ),
                  ),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }
}