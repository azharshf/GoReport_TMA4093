import 'package:flutter/material.dart';
import 'package:go_report/types/report.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:share_plus/share_plus.dart';
import 'package:printing/printing.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:go_report/services/ai_summary_services.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';

// --- COLORS ---
const Color primaryGreen = Color(0xFF67E83D);
const Color kDarkBlue = Color(0xFF1E1E2C);
const Color kBlue = Color(0xFF2962FF);
const Color kLightBg = Color(0xFFF8F9FD);

class PublicPreviewReportScreen extends StatefulWidget {
  final SavedReport report;

  const PublicPreviewReportScreen({super.key, required this.report});

  @override
  _PublicPreviewReportScreenState createState() =>
      _PublicPreviewReportScreenState();
}

class _PublicPreviewReportScreenState extends State<PublicPreviewReportScreen> {
  bool _isSaved = false;
  String? _aiSummary;
  bool _isLoadingAISummary = false;

  @override
  void initState() {
    super.initState();
    _isSaved = widget.report.isSaved ?? false;

    // TEMPORARY: Force show a test summary to verify UI is working
    setState(() {
      _aiSummary =
          'This is a test AI summary to verify the UI is working. The actual AI summary will replace this once the API call completes.';
    });

    _generateAISummary();
  }

  Future<pw.Document> _generatePdfDocument() async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) => [
          // Header
          pw.Header(
            level: 0,
            child: pw.Text(
              widget.report.reportTitle ?? 'Report',
              style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
            ),
          ),
          pw.SizedBox(height: 10),

          // Executive Summary
          pw.Text(
            "Executive Summary:",
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 12),
          ),
          pw.SizedBox(height: 5),
          pw.Text(widget.report.summary ?? 'No summary provided'),
          pw.SizedBox(height: 20),

          // Objectives
          pw.Text(
            "Objectives:",
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 12),
          ),
          pw.SizedBox(height: 5),
          if (widget.report.objectives.isNotEmpty)
            ...widget.report.objectives.map((o) => pw.Bullet(text: o)).toList()
          else
            pw.Text(
              'No objectives provided',
              style: pw.TextStyle(fontStyle: pw.FontStyle.italic),
            ),
          pw.SizedBox(height: 20),

          // Activities Table
          pw.Text(
            "Activities:",
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 12),
          ),
          pw.SizedBox(height: 10),

          if (widget.report.activities.isNotEmpty)
            pw.Table.fromTextArray(
              context: context,
              border: pw.TableBorder.all(),
              headerStyle: pw.TextStyle(
                fontWeight: pw.FontWeight.bold,
                fontSize: 12,
              ),
              headerDecoration: const pw.BoxDecoration(
                color: PdfColors.grey300,
              ),
              headers: ['Activity', 'Timeline', 'Description'],
              columnWidths: {
                0: const pw.FlexColumnWidth(1.5),
                1: const pw.FlexColumnWidth(1),
                2: const pw.FlexColumnWidth(3),
              },
              data: [
                for (var activity in widget.report.activities)
                  [
                    activity['name'] ?? 'N/A',
                    _formatDate(activity['date']),
                    activity['description'] ?? 'No description',
                  ],
              ],
              cellStyle: const pw.TextStyle(fontSize: 12),
            )
          else
            pw.Text(
              'No activities provided',
              style: pw.TextStyle(fontStyle: pw.FontStyle.normal),
            ),

          pw.SizedBox(height: 30),

          // Images with Captions Section
          if (widget.report.images.isNotEmpty) ...[
            pw.Text(
              "Photo & Supporting Media:",
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 12),
            ),
            pw.SizedBox(height: 10),

            // Display images with captions
            ...widget.report.images.asMap().entries.map((entry) {
              final index = entry.key;
              final imageData = entry.value;
              final imageBase64 = imageData['imageData'] as String?;
              final caption = imageData['caption'] as String? ?? '';

              if (imageBase64 == null || imageBase64.isEmpty) {
                return pw.SizedBox.shrink();
              }

              try {
                final imageBytes = base64Decode(imageBase64);
                return pw.Center(
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.center,
                    children: [
                      pw.SizedBox(height: 20),

                      // Image container
                      pw.Container(
                        width: 300,
                        height: 200,
                        child: pw.Center(
                          child: pw.Image(
                            pw.MemoryImage(imageBytes),
                            fit: pw.BoxFit.contain,
                          ),
                        ),
                      ),

                      pw.SizedBox(height: 8),

                      // Caption
                      if (caption.isNotEmpty)
                        pw.Container(
                          width: 300,
                          child: pw.Text(
                            caption,
                            style: pw.TextStyle(
                              fontSize: 10,
                              fontStyle: pw.FontStyle.italic,
                              color: PdfColors.grey700,
                            ),
                            textAlign: pw.TextAlign.center,
                          ),
                        )
                      else
                        pw.Text(
                          'No caption',
                          style: pw.TextStyle(
                            fontSize: 10,
                            fontStyle: pw.FontStyle.italic,
                            color: PdfColors.grey500,
                          ),
                        ),
                    ],
                  ),
                );
              } catch (e) {
                return pw.Text(
                  'Error loading image ${index + 1}',
                  style: pw.TextStyle(fontSize: 10, color: PdfColors.grey600),
                );
              }
            }).toList(),
          ],
        ],
      ),
    );

    return pdf;
  }

  Future<void> _generateAISummary() async {
    setState(() => _isLoadingAISummary = true);
    try {
      print('Starting AI summary generation for: ${widget.report.reportTitle}');
      print('Category: ${widget.report.category}');
      print('Summary: ${widget.report.summary}');
      print('Objectives count: ${widget.report.objectives.length}');
      print('Activities count: ${widget.report.activities.length}');

      final summary = await AISummaryService.generateReportSummaryWithRetry(
        reportTitle: widget.report.reportTitle,
        category: widget.report.category,
        executiveSummary: widget.report.summary,
        objectives: widget.report.objectives,
        activities: widget.report.activities,
        images:
            [], // Images not available in SavedReport, could be added later if needed
      );

      print('AI Summary result: $summary');

      if (mounted) {
        if (summary != null && summary.isNotEmpty) {
          setState(() => _aiSummary = summary);
          print('AI Summary set successfully');
        } else {
          // Use fallback summary if AI fails
          final fallbackSummary = AISummaryService.generateFallbackSummary(
            reportTitle: widget.report.reportTitle,
            category: widget.report.category,
            executiveSummary: widget.report.summary,
            objectives: widget.report.objectives,
            activities: widget.report.activities,
          );
          setState(() => _aiSummary = fallbackSummary);
          print('Using fallback summary');
        }
      }
    } catch (e) {
      print('Error generating AI summary: $e');
      // Use fallback summary even on error
      if (mounted) {
        final fallbackSummary = AISummaryService.generateFallbackSummary(
          reportTitle: widget.report.reportTitle,
          category: widget.report.category,
          executiveSummary: widget.report.summary,
          objectives: widget.report.objectives,
          activities: widget.report.activities,
        );
        setState(() => _aiSummary = fallbackSummary);
        print('Using fallback summary due to error');
      }
    } finally {
      if (mounted) {
        setState(() => _isLoadingAISummary = false);
      }
    }
  }

  String _formatDate(dynamic date) {
    if (date == null) return 'Not set';
    try {
      if (date is String) {
        final parsedDate = DateTime.parse(date);
        return DateFormat('yyyy-MM-dd').format(parsedDate);
      }
      return 'Not set';
    } catch (e) {
      return 'Not set';
    }
  }

  Future<void> _toggleSave() async {
    final user = FirebaseAuth.instance.currentUser;

    // 1. Update UI Immediately (Optimistic Update)
    setState(() {
      _isSaved = !_isSaved;
    });

    // 2. Update Firestore Background
    if (user != null) {
      final docRef = FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('saved_reports')
          .doc(widget.report.id);

      try {
        if (_isSaved) {
          // Add to saved_reports subcollection
          await docRef.set({
            'savedAt': FieldValue.serverTimestamp(),
            'reportId': widget.report.id,
          });
        } else {
          // Remove from saved_reports subcollection
          await docRef.delete();
        }

        // Show success feedback
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                _isSaved ? 'Report saved' : 'Report removed from saved',
              ),
              duration: const Duration(seconds: 2),
              backgroundColor: kDarkBlue,
            ),
          );
        }
      } catch (e) {
        debugPrint("Error updating saved status: $e");
        // Revert UI on error
        if (mounted) {
          setState(() {
            _isSaved = !_isSaved;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Failed to update saved status'),
              duration: Duration(seconds: 2),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  Future<void> _downloadReport() async {
    try {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Generating PDF...'),
          duration: Duration(seconds: 2),
          backgroundColor: primaryGreen,
        ),
      );

      final pdf = await _generatePdfDocument();
      final pdfBytes = await pdf.save();

      final fileName =
          '${widget.report.reportTitle?.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '_') ?? 'Report'}.pdf';

      // Increment download count in Firestore BEFORE sharing
      final user = FirebaseAuth.instance.currentUser;
      if (user != null &&
          widget.report.id != null &&
          widget.report.id!.isNotEmpty) {
        try {
          debugPrint('=== DOWNLOAD TRACKING START ===');
          debugPrint('Report ID: ${widget.report.id}');
          debugPrint('User ID: ${user.uid}');

          // Track user's download in their profile
          await FirebaseFirestore.instance
              .collection('users')
              .doc(user.uid)
              .collection('downloaded_reports')
              .doc(widget.report.id)
              .set({
                'downloadedAt': FieldValue.serverTimestamp(),
                'reportId': widget.report.id,
                'reportTitle': widget.report.reportTitle,
              }, SetOptions(merge: true));

          debugPrint('✓ User download tracked');

          // Update report's download count
          await FirebaseFirestore.instance
              .collection('reports')
              .doc(widget.report.id)
              .set({
                'downloads': FieldValue.increment(1),
              }, SetOptions(merge: true));

          debugPrint('✓ Report download count incremented');
          debugPrint('=== DOWNLOAD TRACKING SUCCESS ===');

          // Show success notification
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Download tracked successfully!'),
                duration: Duration(seconds: 1),
                backgroundColor: Colors.green,
              ),
            );
          }
        } catch (e) {
          debugPrint('=== DOWNLOAD TRACKING ERROR ===');
          debugPrint('Error: $e');
          debugPrint('Error type: ${e.runtimeType}');

          // Show error notification
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Tracking error: $e'),
                duration: const Duration(seconds: 2),
                backgroundColor: Colors.orange,
              ),
            );
          }
        }
      } else {
        debugPrint('=== DOWNLOAD TRACKING SKIPPED ===');
        debugPrint('User logged in: ${user != null}');
        debugPrint('Report ID: ${widget.report.id}');
        debugPrint('Report ID empty: ${widget.report.id?.isEmpty ?? true}');

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Cannot track: User not logged in or invalid report',
              ),
              duration: Duration(seconds: 2),
              backgroundColor: Colors.orange,
            ),
          );
        }
      }

      await Printing.sharePdf(bytes: pdfBytes, filename: fileName);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('PDF generated successfully!'),
            duration: Duration(seconds: 2),
            backgroundColor: primaryGreen,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to generate PDF: $e'),
            duration: const Duration(seconds: 2),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _shareReport() async {
    try {
      // Show loading indicator
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                ),
                const SizedBox(width: 16),
                Text('Generating PDF...'),
              ],
            ),
            duration: const Duration(seconds: 30),
            backgroundColor: kDarkBlue,
          ),
        );
      }

      // Generate PDF document
      final pdf = await _generatePdfDocument();
      final bytes = await pdf.save();

      // Get temporary directory to save the PDF
      final directory = await getTemporaryDirectory();
      final fileName = '${widget.report.reportTitle ?? 'Report'}.pdf';
      final file = File('${directory.path}/$fileName');

      // Write PDF to file
      await file.writeAsBytes(bytes);

      // Clear loading indicator
      if (mounted) {
        ScaffoldMessenger.of(context).clearSnackBars();
      }

      // Share the PDF file
      await Share.shareXFiles(
        [XFile(file.path)],
        subject: widget.report.reportTitle ?? 'Report',
        text:
            '''📄 ${widget.report.reportTitle ?? 'Report'}

👤 Author: ${widget.report.author ?? 'Unknown'}
📅 Created: ${DateFormat('yyyy-MM-dd').format(widget.report.createdAt)}

Shared via GoReport''',
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).clearSnackBars();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to share report: $e'),
            duration: const Duration(seconds: 2),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _printReport() async {
    try {
      final pdf = await _generatePdfDocument();

      await Printing.layoutPdf(
        onLayout: (PdfPageFormat format) async => pdf.save(),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to print report: $e'),
            duration: const Duration(seconds: 2),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kLightBg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: kDarkBlue),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'View Report',
          style: GoogleFonts.poppins(
            color: kDarkBlue,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(
              _isSaved ? Icons.bookmark : Icons.bookmark_border,
              color: _isSaved ? primaryGreen : kDarkBlue,
            ),
            onPressed: _toggleSave,
          ),
          PopupMenuButton(
            icon: const Icon(Icons.more_vert, color: kDarkBlue),
            itemBuilder: (context) => [
              PopupMenuItem(
                onTap: _shareReport,
                child: const Row(
                  children: [
                    Icon(Icons.share, size: 20),
                    SizedBox(width: 12),
                    Text('Share'),
                  ],
                ),
              ),
              PopupMenuItem(
                onTap: _printReport,
                child: const Row(
                  children: [
                    Icon(Icons.print, size: 20),
                    SizedBox(width: 12),
                    Text('Print'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildReportHeader(),
            const SizedBox(height: 20),
            _buildReportMetadata(),
            const SizedBox(height: 20),
            if (_isLoadingAISummary)
              _buildAILoadingIndicator()
            else if (_aiSummary != null && _aiSummary!.isNotEmpty)
              _buildAISummary(),
            if (_aiSummary != null && _aiSummary!.isNotEmpty)
              const SizedBox(height: 20),
            _buildActionButtons(),
            const SizedBox(height: 24),
            _buildDocumentPreview(),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildReportHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.report.reportTitle ?? 'Report Title',
          style: GoogleFonts.poppins(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: kDarkBlue,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          widget.report.summary ??
              'Comprehensive analysis and research findings from extensive data collection, user interviews, and market analysis sessions.',
          style: GoogleFonts.poppins(
            fontSize: 14,
            color: Colors.grey[600],
            height: 1.5,
          ),
        ),
      ],
    );
  }

  Widget _buildReportMetadata() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildMetadataItem(
              Icons.calendar_today,
              'Created',
              DateFormat('yyyy-MM-dd').format(widget.report.createdAt),
            ),
          ),
          Container(width: 1, height: 40, color: Colors.grey[300]),
          Expanded(
            child: _buildMetadataItem(
              Icons.person_outline,
              'Author',
              widget.report.author ?? 'Raynold K',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetadataItem(IconData icon, String label, String value) {
    return Column(
      children: [
        Icon(icon, color: kBlue, size: 20),
        const SizedBox(height: 4),
        Text(
          label,
          style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey[600]),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: kDarkBlue,
          ),
        ),
      ],
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton.icon(
            onPressed: _downloadReport,
            icon: const Icon(Icons.download),
            label: Text(
              'Download',
              style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryGreen,
              foregroundColor: kDarkBlue,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        OutlinedButton(
          onPressed: _shareReport,
          style: OutlinedButton.styleFrom(
            foregroundColor: kDarkBlue,
            padding: const EdgeInsets.all(14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            side: BorderSide(color: Colors.grey[300]!),
          ),
          child: const Icon(Icons.share),
        ),
        const SizedBox(width: 8),
        OutlinedButton(
          onPressed: _printReport,
          style: OutlinedButton.styleFrom(
            foregroundColor: kDarkBlue,
            padding: const EdgeInsets.all(14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            side: BorderSide(color: Colors.grey[300]!),
          ),
          child: const Icon(Icons.print),
        ),
      ],
    );
  }

  Widget _buildDocumentPreview() {
    return Container(
      height: 450,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              'Report Preview',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: kDarkBlue,
              ),
            ),
          ),
          Divider(height: 1, color: Colors.grey[200]),
          Expanded(
            child: ClipRRect(
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(12),
                bottomRight: Radius.circular(12),
              ),
              child: PdfPreview(
                build: (format) async {
                  final doc = await _generatePdfDocument();
                  return doc.save();
                },
                canChangePageFormat: false,
                canChangeOrientation: false,
                canDebug: false,
                allowPrinting: false,
                allowSharing: false,
                initialPageFormat: PdfPageFormat.a4,
                pdfFileName: '${widget.report.reportTitle}.pdf',
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAISummary() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.smart_toy, color: primaryGreen, size: 20),
              const SizedBox(width: 8),
              Text(
                'AI Summary',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: kDarkBlue,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            _aiSummary!,
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: Colors.grey[700],
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAILoadingIndicator() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.smart_toy, color: primaryGreen, size: 20),
              const SizedBox(width: 8),
              Text(
                'AI Summary',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: kDarkBlue,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF67E83D)),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'Generating AI summary...',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
