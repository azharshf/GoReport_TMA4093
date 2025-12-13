import 'package:flutter/material.dart';
import 'login_screen.dart'; // For Logout navigation
import 'help_center_screen.dart'; // Existing file
import 'data_security_screen.dart'; // Existing file

// Colors
const Color kLimeGreen = Color(0xFFC0E945);
const Color kDarkBlue = Color(0xFF1E1E2C);
const Color kRedLogout = Color(0xFFFF5252);
const Color kGreyIconBg = Color(0xFFF5F5F5);

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false, // Removes default back button
        title: const Text(
          "Profile",
          style: TextStyle(
            fontSize: 28, 
            fontWeight: FontWeight.bold, 
            color: kDarkBlue
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: Colors.black, size: 28),
            onPressed: () {},
          ),
          const SizedBox(width: 10),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Avatar
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: Colors.grey[200],
                shape: BoxShape.circle,
              ),
              // Placeholder for actual image if you have one
            ),
            
            const SizedBox(height: 20),

            // 2. Name, Email, and Action Buttons Row
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Name and Email
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Raynold\nAnak Kabai",
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          color: kDarkBlue,
                          height: 1.1,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "100853@siswa.unimas.my",
                        style: TextStyle(
                          fontSize: 14, 
                          color: Colors.grey[600]
                        ),
                      ),
                    ],
                  ),
                ),
                
                // Action Buttons (Notification & Edit)
                Row(
                  children: [
                    _buildActionButton(Icons.notifications_outlined, () {}),
                    const SizedBox(width: 10),
                    _buildActionButton(Icons.edit_outlined, () {}),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 40),

            // 3. Menu Options
            _buildMenuItem(
              icon: Icons.verified, // Badge icon
              iconColor: Colors.white,
              iconBgColor: const Color(0xFF2ECC71), // Green badge color
              text: "Upgrade to GoReport Pro",
              onTap: () {},
            ),
            _buildMenuItem(
              icon: Icons.support_agent, // Life ring icon style
              text: "Help Center",
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const HelpCenterScreen()),
                );
              },
            ),
            _buildMenuItem(
              icon: Icons.star_border, // Star outline
              text: "Rate GoReport",
              onTap: () {},
            ),
            _buildMenuItem(
              icon: Icons.visibility_outlined, // Eye icon
              text: "Data Privacy & Security",
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const DataSecurityScreen()),
                );
              },
            ),

            const SizedBox(height: 10),

            // 4. Logout Button (Special Styling)
            _buildMenuItem(
              icon: Icons.logout,
              iconColor: kRedLogout,
              iconBgColor: kRedLogout.withOpacity(0.1),
              text: "Log out",
              textColor: kRedLogout,
              onTap: () => _showLogoutDialog(context),
            ),
          ],
        ),
      ),
    );
  }

  // Helper for Circular Action Buttons (Edit/Notify)
  Widget _buildActionButton(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: const BoxDecoration(
          color: kGreyIconBg,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: kDarkBlue, size: 24),
      ),
    );
  }

  // Helper for Menu List Items
  Widget _buildMenuItem({
    required IconData icon,
    required String text,
    required VoidCallback onTap,
    Color iconColor = Colors.black,
    Color iconBgColor = kGreyIconBg,
    Color textColor = kDarkBlue,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        leading: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: iconBgColor,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: iconColor, size: 24),
        ),
        title: Text(
          text,
          style: TextStyle(
            fontSize: 16, 
            fontWeight: FontWeight.w600, 
            color: textColor
          ),
        ),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
        onTap: onTap,
      ),
    );
  }

  // Logout Dialog
  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "Are you sure, you want to log out?",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    // Log out logic
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(
                          builder: (context) => const LoginScreen()),
                      (route) => false,
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kRedLogout, // Red button
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                  child: const Text(
                    "Logout",
                    style: TextStyle(
                      color: Colors.white, 
                      fontWeight: FontWeight.bold,
                      fontSize: 16
                    )
                  ),
                ),
              ),
              const SizedBox(height: 15),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("Cancel", style: TextStyle(color: Colors.grey)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}