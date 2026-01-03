import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:share_plus/share_plus.dart';
import 'services/language_service.dart'; 

const Color kDarkBlue = Color(0xFF1E1E2C);
const Color kLimeGreen = Color(0xFFC0E945);
const Color kLightBg = Color(0xFFF8F9FD);
const Color kAccentBlue = Color(0xFF4A6CF7);
const Color kSuccessGreen = Color(0xFF4CAF50);

class DataSecurityScreen extends StatelessWidget {
  const DataSecurityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Language>(
      valueListenable: languageNotifier,
      builder: (context, language, child) {
        String t(String key) => AppLocalizations.t(key, language.languageCode);

        final List<SecurityFeature> securityFeatures = [
          SecurityFeature(
            icon: Icons.lock_rounded, 
            title: t('encryption_title'),
            description: t('encryption_desc'),
            color: kAccentBlue,
          ),
          SecurityFeature(
            icon: Icons.privacy_tip_rounded,
            title: t('privacy_title'),
            description: t('privacy_desc'),
            color: kSuccessGreen,
          ),
          SecurityFeature(
            icon: Icons.cloud_off_rounded,
            title: t('offline_storage_title'),
            description: t('offline_storage_desc'),
            color: kLimeGreen,
          ),
          SecurityFeature(
            icon: Icons.shield_rounded,
            title: t('compliance_title'),
            description: t('compliance_desc'),
            color: Color(0xFFFF6B6B),
          ),
        ];

        final List<ComplianceItem> complianceList = [
          ComplianceItem(icon: Icons.gpp_good_rounded, text: "GDPR Compliant"),
          ComplianceItem(icon: Icons.verified_user_rounded, text: "ISO 27001 Certified"),
          ComplianceItem(icon: Icons.security_rounded, text: "End-to-End Encryption"),
          ComplianceItem(icon: Icons.lock_clock_rounded, text: "Regular Security Audits"),
        ];

        return Scaffold(
          backgroundColor: Colors.white,
          body: CustomScrollView(
            slivers: [
              // Sticky App Bar
              SliverAppBar(
                backgroundColor: Colors.white,
                surfaceTintColor: Colors.transparent,
                elevation: 1,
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
                    child: const Icon(Icons.arrow_back_ios_new, 
                        size: 16, color: kDarkBlue),
                  ),
                  onPressed: () => Navigator.pop(context),
                ),
                title: Text(t('data_security_title'),
                    style: GoogleFonts.poppins(
                      color: kDarkBlue,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    )),
                centerTitle: true,
                actions: [
                  IconButton(
                    icon: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: kLightBg,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.share_outlined, 
                          size: 18, color: kDarkBlue),
                    ),
                    onPressed: () async {
                      await Share.share(
                        'Check out GoReport\'s Data Security Policy',
                        subject: 'Data Security Information',
                      );
                    },
                  ),
                ],
              ),

              // Main Content
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header with Date Badge
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: kLightBg,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.grey[100]!),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(t('data_security_title'),
                                      style: GoogleFonts.poppins(
                                        fontSize: 22,
                                        fontWeight: FontWeight.bold,
                                        color: kDarkBlue,
                                      )),
                                  const SizedBox(height: 8),
                                  Text(
                                    "Last Updated",
                                    style: GoogleFonts.poppins(
                                      fontSize: 12,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 8),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [kLimeGreen, kLimeGreen.withOpacity(0.8)],
                                ),
                                borderRadius: BorderRadius.circular(10),
                                boxShadow: [
                                  BoxShadow(
                                    color: kLimeGreen.withOpacity(0.3),
                                    blurRadius: 8,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.update_rounded,
                                      size: 14, color: kDarkBlue),
                                  const SizedBox(width: 6),
                                  Text("15 NOV 2025",
                                      style: GoogleFonts.poppins(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: kDarkBlue,
                                      )),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 30),

                      // Introduction Text
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.grey[200]!),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey.withOpacity(0.05),
                              blurRadius: 15,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: kAccentBlue.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Icon(Icons.security_rounded,
                                      color: kAccentBlue),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text("Our Commitment",
                                      style: GoogleFonts.poppins(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: kDarkBlue,
                                      )),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              t('data_security_body'),
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                height: 1.7,
                                color: Colors.grey[800],
                              ),
                              textAlign: TextAlign.justify,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 30),

                      // Key Security Features
                      Text("Key Security Features",
                          style: GoogleFonts.poppins(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: kDarkBlue,
                          )),
                      const SizedBox(height: 20),

                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                          childAspectRatio: 1.0,
                        ),
                        itemCount: securityFeatures.length,
                        itemBuilder: (context, index) {
                          return _buildSecurityFeature(securityFeatures[index]);
                        },
                      ),
                      const SizedBox(height: 30),

                      // Compliance Badges
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              kDarkBlue.withOpacity(0.03),
                              Colors.white,
                            ],
                          ),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.grey[100]!),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("Compliance & Certifications",
                                style: GoogleFonts.poppins(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: kDarkBlue,
                                )),
                            const SizedBox(height: 16),
                            Wrap(
                              spacing: 12,
                              runSpacing: 12,
                              children: complianceList.map((item) {
                                return Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 14, vertical: 8),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(color: Colors.grey[200]!),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.grey.withOpacity(0.05),
                                        blurRadius: 5,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(item.icon,
                                          size: 14, color: kSuccessGreen),
                                      const SizedBox(width: 6),
                                      Text(item.text,
                                          style: GoogleFonts.poppins(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w500,
                                            color: kDarkBlue,
                                          )),
                                    ],
                                  ),
                                );
                              }).toList(),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 30),

                      // Data Rights Section
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: kSuccessGreen.withOpacity(0.05),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: kSuccessGreen.withOpacity(0.2)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.privacy_tip_rounded,
                                    color: kSuccessGreen, size: 20),
                                const SizedBox(width: 8),
                                Text("Your Data Rights",
                                    style: GoogleFonts.poppins(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: kSuccessGreen,
                                    )),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(
                              "You have the right to access, correct, or delete your personal data at any time. Contact our Data Protection Officer for any privacy-related inquiries.",
                              style: GoogleFonts.poppins(
                                fontSize: 13,
                                height: 1.6,
                                color: Colors.grey[700],
                              ),
                            ),
                            const SizedBox(height: 16),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton.icon(
                                onPressed: () {
                                  // Navigate to privacy settings or contact DPO
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  foregroundColor: kSuccessGreen,
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 20, vertical: 12),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    side: BorderSide(color: kSuccessGreen),
                                  ),
                                  elevation: 0,
                                ),
                                icon: const Icon(Icons.contact_support_rounded,
                                    size: 16),
                                label: Text("Contact Privacy Team",
                                    style: GoogleFonts.poppins(
                                      fontWeight: FontWeight.w500,
                                      fontSize: 13,
                                    )),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 40),

                      // Last Updated Info
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.grey[50],
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.info_outline_rounded,
                                color: Colors.grey[500], size: 16),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                "This document is reviewed and updated quarterly to reflect the latest security practices.",
                                style: GoogleFonts.poppins(
                                  fontSize: 11,
                                  color: Colors.grey[600],
                                  height: 1.5,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSecurityFeature(SecurityFeature feature) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey[100]!),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: feature.color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(feature.icon, color: feature.color),
          ),
          const SizedBox(height: 12),
          Text(
            feature.title,
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: kDarkBlue,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            feature.description,
            style: GoogleFonts.poppins(
              fontSize: 11,
              color: Colors.grey[600],
              height: 1.4,
            ),
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

// Supporting Data Classes
class SecurityFeature {
  final IconData icon;
  final String title;
  final String description;
  final Color color;

  SecurityFeature({
    required this.icon,
    required this.title,
    required this.description,
    required this.color,
  });
}

class ComplianceItem {
  final IconData icon;
  final String text;

  ComplianceItem({
    required this.icon,
    required this.text,
  });
}