import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// --- COLORS ---
const Color primaryGreen = Color(0xFF67E83D);
const Color kDarkBlue = Color(0xFF1E1E2C);
const Color kBlue = Color(0xFF2962FF);
const Color kLightBg = Color(0xFFF8F9FD);

class PublicProfileScreen extends StatelessWidget {
  const PublicProfileScreen({super.key});

  void _handleUpgradeToPro(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Upgrade to Pro coming soon!'),
        duration: Duration(seconds: 2),
        backgroundColor: primaryGreen,
      ),
    );
  }

  void _handleHelpCenter(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Opening Help Center...'),
        duration: Duration(seconds: 2),
        backgroundColor: kBlue,
      ),
    );
  }

  void _handleRateApp(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Thank you for rating GoReport!'),
        duration: Duration(seconds: 2),
        backgroundColor: primaryGreen,
      ),
    );
  }

  void _handlePrivacySecurity(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Opening Privacy & Security settings...'),
        duration: Duration(seconds: 2),
        backgroundColor: kDarkBlue,
      ),
    );
  }

  void _handleLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(
            'Log Out',
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.bold,
              color: kDarkBlue,
            ),
          ),
          content: Text(
            'Are you sure you want to log out?',
            style: GoogleFonts.poppins(),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'Cancel',
                style: GoogleFonts.poppins(
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Logged out successfully'),
                    duration: Duration(seconds: 2),
                    backgroundColor: kDarkBlue,
                  ),
                );
              },
              child: Text(
                'Log Out',
                style: GoogleFonts.poppins(
                  color: Colors.red,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          'Profile',
          style: GoogleFonts.poppins(
            color: kDarkBlue,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.search, color: kDarkBlue),
            onPressed: () {},
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            _buildProfileHeader(context),
            const SizedBox(height: 32),
            _buildMenuOptions(context),
            const SizedBox(height: 32),
            _buildAccountStatistics(),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileHeader(BuildContext context) {
    return Column(
      children: [
        Stack(
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.grey[200],
              ),
              child: Icon(
                Icons.person,
                size: 50,
                color: Colors.grey[400],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          'Raynold\nAnak Kabai',
          textAlign: TextAlign.center,
          style: GoogleFonts.poppins(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: kDarkBlue,
            height: 1.3,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          '100853@siswa.unimas.my',
          style: GoogleFonts.poppins(
            fontSize: 14,
            color: Colors.grey[600],
          ),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              onPressed: () {},
              icon: Icon(Icons.notifications_outlined, color: kDarkBlue),
              style: IconButton.styleFrom(
                backgroundColor: kLightBg,
                padding: EdgeInsets.all(12),
              ),
            ),
            const SizedBox(width: 16),
            IconButton(
              onPressed: () {},
              icon: Icon(Icons.edit_outlined, color: kDarkBlue),
              style: IconButton.styleFrom(
                backgroundColor: kLightBg,
                padding: EdgeInsets.all(12),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildMenuOptions(BuildContext context) {
    return Column(
      children: [
        _buildMenuTile(
          context,
          icon: Icons.upgrade,
          iconColor: primaryGreen,
          iconBgColor: primaryGreen.withValues(alpha: 0.2),
          title: 'Upgrade to GoReport Pro',
          onTap: () => _handleUpgradeToPro(context),
        ),
        const SizedBox(height: 12),
        _buildMenuTile(
          context,
          icon: Icons.help_outline,
          iconColor: kDarkBlue,
          iconBgColor: Colors.blue[50]!,
          title: 'Help Center',
          onTap: () => _handleHelpCenter(context),
        ),
        const SizedBox(height: 12),
        _buildMenuTile(
          context,
          icon: Icons.star_outline,
          iconColor: Colors.orange,
          iconBgColor: Colors.orange[50]!,
          title: 'Rate GoReport',
          onTap: () => _handleRateApp(context),
        ),
        const SizedBox(height: 12),
        _buildMenuTile(
          context,
          icon: Icons.visibility_outlined,
          iconColor: Colors.purple,
          iconBgColor: Colors.purple[50]!,
          title: 'Data Privacy & Security',
          onTap: () => _handlePrivacySecurity(context),
        ),
        const SizedBox(height: 12),
        _buildMenuTile(
          context,
          icon: Icons.logout,
          iconColor: Colors.red,
          iconBgColor: Colors.red[50]!,
          title: 'Log out',
          titleColor: Colors.red,
          onTap: () => _handleLogout(context),
        ),
      ],
    );
  }

  Widget _buildMenuTile(
    BuildContext context, {
    required IconData icon,
    required Color iconColor,
    required Color iconBgColor,
    required String title,
    Color? titleColor,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: ListTile(
        onTap: onTap,
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: iconBgColor,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: iconColor, size: 20),
        ),
        title: Text(
          title,
          style: GoogleFonts.poppins(
            fontSize: 15,
            fontWeight: FontWeight.w500,
            color: titleColor ?? kDarkBlue,
          ),
        ),
        trailing: Icon(
          Icons.chevron_right,
          color: Colors.grey[400],
        ),
      ),
    );
  }

  Widget _buildAccountStatistics() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Account Statistics',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: kDarkBlue,
          ),
        ),
        const SizedBox(height: 16),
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
              '6',
              Colors.green[50]!,
              Colors.green[700]!,
            ),
            _buildStatCard(
              'Saved',
              '3',
              Colors.blue[50]!,
              Colors.blue[700]!,
            ),
            _buildStatCard(
              'Downloaded',
              '3',
              Colors.purple[50]!,
              Colors.purple[700]!,
            ),
            _buildStatCard(
              'Public',
              '5',
              Colors.yellow[50]!,
              Colors.yellow[800]!,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatCard(String label, String count, Color bgColor, Color textColor) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: Colors.grey[700],
              fontWeight: FontWeight.w500,
            ),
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
}
