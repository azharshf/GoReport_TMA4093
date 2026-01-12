import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'dart:convert';
import 'admin_internal_memo_screen.dart';
import 'package:go_report/services/ai_caption_service.dart';
import 'package:path_provider/path_provider.dart';
import 'admin_chatbot_screen.dart';
import 'package:go_report/services/firebase_service.dart';
import 'admin_home_screen.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// PDF and Printing libraries
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'dart:typed_data'; // Add this for Uint8List

// ============ STYLE CONSTANTS ============
class AppColors {
  static const Color primary = Color(0xFF1D2838);
  static const Color textDark = Color(0xFF354152);
  static const Color textMuted = Color(0xFF99A1AE);
  static const Color textGray = Color(0xFF697282);
  static const Color background = Color(0xFFFFFFFF);
  static const Color inputBg = Color(0xFFF9FAFA);
  static const Color border = Color(0xFFF2F4F6);
  static const Color shadowColor = Color(0x1A000000);
  static const Color accentGreen = Color(0xFF9AFF00);
  static const Color accentGreenDark = Color(0xFF7CE600);
  static const Color accentGreenLight = Color(0x339AFF00);
}

class AppDecorations {
  static BoxDecoration get cardDecoration => BoxDecoration(
    border: Border.all(color: AppColors.border, width: 1),
    borderRadius: BorderRadius.circular(16),
    color: AppColors.background,
    boxShadow: const [
      BoxShadow(
        color: AppColors.shadowColor,
        blurRadius: 2,
        offset: Offset(0, 1),
      ),
    ],
  );

  static BoxDecoration get inputDecoration => BoxDecoration(
    borderRadius: BorderRadius.circular(14),
    color: AppColors.inputBg,
  );

  static BoxDecoration get inputWithBorder => BoxDecoration(
    borderRadius: BorderRadius.circular(14),
    color: AppColors.inputBg,
    border: Border.all(color: AppColors.border, width: 1),
  );

  static BoxDecoration get greenGradient => BoxDecoration(
    borderRadius: BorderRadius.circular(14),
    boxShadow: const [
      BoxShadow(color: Color(0x3399FF00), blurRadius: 4, offset: Offset(0, 2)),
    ],
    gradient: const LinearGradient(
      colors: [AppColors.accentGreen, AppColors.accentGreenDark],
    ),
  );

  static BoxDecoration get activityCard => BoxDecoration(
    border: Border.all(color: AppColors.border, width: 1),
    borderRadius: BorderRadius.circular(14),
    gradient: const LinearGradient(
      colors: [Color(0xFFF8FAFB), Color(0xFFFFFFFF)],
    ),
  );
}

class AppTextStyles {
  static TextStyle sectionTitle = GoogleFonts.poppins(
    color: AppColors.textDark,
    fontSize: 18,
    fontWeight: FontWeight.w500,
  );
  static TextStyle inputText = GoogleFonts.poppins(
    color: AppColors.textDark,
    fontSize: 16,
    fontWeight: FontWeight.w500,
  );
  static TextStyle hintText = GoogleFonts.poppins(
    color: AppColors.textMuted,
    fontSize: 16,
    fontWeight: FontWeight.w500,
  );
  static TextStyle buttonText = GoogleFonts.poppins(
    color: AppColors.primary,
    fontSize: 14,
    fontWeight: FontWeight.w500,
  );
}

// ============ REUSABLE WIDGETS ============
class SectionHeader extends StatelessWidget {
  final String title;
  final String iconUrl;
  final VoidCallback? onAddPressed;
  final String? addIconUrl;

  const SectionHeader({
    super.key,
    required this.title,
    required this.iconUrl,
    this.onAddPressed,
    this.addIconUrl,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Image.network(
              iconUrl,
              width: 60,
              height: 60,
              fit: BoxFit.fill,
            ),
          ),
          Text(title, style: AppTextStyles.sectionTitle),
          const Spacer(),
          if (onAddPressed != null && addIconUrl != null)
            GestureDetector(
              onTap: onAddPressed,
              child: Transform.translate(
                offset: const Offset(0, -5),
                child: Image.network(
                  addIconUrl!,
                  width: 50,
                  height: 50,
                  fit: BoxFit.fill,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class FormCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets? padding;
  final EdgeInsets? margin;

  const FormCard({super.key, required this.child, this.padding, this.margin});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: AppDecorations.cardDecoration,
      padding: padding ?? const EdgeInsets.all(21),
      margin: margin ?? const EdgeInsets.only(bottom: 24),
      width: double.infinity,
      child: child,
    );
  }
}

class FormTextField extends StatelessWidget {
  final String hintText;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final int? maxLines;

  const FormTextField({
    super.key,
    required this.hintText,
    this.controller,
    this.onChanged,
    this.maxLines,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: AppDecorations.inputDecoration,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        maxLines: maxLines,
        style: AppTextStyles.inputText,
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: AppTextStyles.hintText,
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(vertical: 12),
          border: InputBorder.none,
        ),
      ),
    );
  }
}

class GreenButton extends StatelessWidget {
  final String text;
  final VoidCallback? onTap;
  final bool isLoading;

  const GreenButton({
    super.key,
    required this.text,
    this.onTap,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isLoading ? null : onTap,
      behavior: HitTestBehavior.translucent, // Changed from opaque
      child: Container(
        decoration: AppDecorations.greenGradient,
        padding: const EdgeInsets.symmetric(vertical: 14),
        width: double.infinity,
        child: Center(
          child: isLoading
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.primary,
                  ),
                )
              : Text(text, style: AppTextStyles.buttonText),
        ),
      ),
    );
  }
}

class OutlineButton extends StatelessWidget {
  final String text;
  final VoidCallback? onTap;

  const OutlineButton({super.key, required this.text, this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: const Color(0xFFE5E7EB), width: 1),
          borderRadius: BorderRadius.circular(14),
          color: AppColors.background,
          boxShadow: const [
            BoxShadow(
              color: AppColors.shadowColor,
              blurRadius: 2,
              offset: Offset(0, 1),
            ),
          ],
        ),
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Center(child: Text(text, style: AppTextStyles.buttonText)),
      ),
    );
  }
}

class NumberBadge extends StatelessWidget {
  final int number;
  final bool filled;

  const NumberBadge({super.key, required this.number, this.filled = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 24,
      height: 24,
      margin: const EdgeInsets.only(right: 13),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(filled ? 10 : 100),
        color: filled ? null : AppColors.accentGreenLight,
        gradient: filled
            ? const LinearGradient(
                colors: [AppColors.accentGreen, AppColors.accentGreenDark],
              )
            : null,
      ),
      child: Center(
        child: Text(
          '$number',
          style: GoogleFonts.poppins(
            color: filled ? AppColors.primary : AppColors.textDark,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

class CustomAppBar extends StatelessWidget {
  final String title;
  final double progress;
  final VoidCallback? onLeftIconPressed;
  final VoidCallback? onRightIconPressed;

  const CustomAppBar({
    super.key,
    this.title = "Create Report",
    this.progress = 0.0,
    this.onLeftIconPressed,
    this.onRightIconPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Color(0x1A000000),
            blurRadius: 2,
            offset: Offset(0, 1),
          ),
        ],
      ),
      padding: const EdgeInsets.only(bottom: 1, left: 16, right: 16),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: GestureDetector(
              onTap:
                  onLeftIconPressed ?? () => Navigator.of(context).maybePop(),
              child: Container(
                width: 39,
                height: 39,
                alignment: Alignment.center,
                child: const Icon(
                  Icons.arrow_back_ios_new,
                  size: 20,
                  color: AppColors.primary,
                ),
              ),
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 5),
              Text(
                title,
                style: GoogleFonts.poppins(
                  color: AppColors.primary,
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 5),
              Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 127,
                    height: 5,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(100),
                      color: const Color(0xFFE5E7EB),
                    ),
                    child: FractionallySizedBox(
                      alignment: Alignment.centerLeft,
                      widthFactor: progress.clamp(0.0, 1.0),
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(100),
                          color: const Color(0xFF7CE600),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    "${(progress * 100).toInt()}%",
                    style: GoogleFonts.poppins(
                      color: AppColors.textGray,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ],
          ),
          Align(
            alignment: Alignment.centerRight,
            child: GestureDetector(
              onTap: onRightIconPressed,
              child: const Padding(
                padding: EdgeInsets.all(8),
                child: Icon(Icons.message, color: AppColors.primary, size: 28),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ============ DATA MODELS ============
class Activity {
  String name;
  String description;
  DateTime? date;
  Activity({this.name = '', this.description = '', this.date});
}

// ============ MAIN FORM ============
class CreateReport extends StatefulWidget {
  final Map<String, dynamic>? existingReportData;
  final bool autoOpenMemo;

  const CreateReport({
    super.key,
    this.existingReportData,
    this.autoOpenMemo = false,
  });
  @override
  CreateReportState createState() => CreateReportState();
}

class CreateReportState extends State<CreateReport> {
  final TextEditingController _projectTitleController = TextEditingController();
  String? selectedCategory;
  final TextEditingController _summaryController = TextEditingController();
  List<String> objectives = [''];
  List<TextEditingController> _objectiveControllers = [];
  List<Activity> activities = [Activity()];
  List<TextEditingController> _activityNameControllers = [];
  List<TextEditingController> _activityDescriptionControllers = [];
  List<TextEditingController> _captionControllers = [];
  List<XFile> uploadedImages = [];
  Map<int, String> imageCaptions = {};
  bool _isGeneratingCaption = false;
  bool _isGeneratingPdf = false;
  String? _currentReportId;
  String _adminFullName = 'Unknown';

  @override
  void initState() {
    super.initState();

    // Fetch admin full name
    _fetchAdminFullName();

    // Load existing report data if provided
    if (widget.existingReportData != null) {
      _loadExistingReportData(widget.existingReportData!);
    } else {
      _objectiveControllers = [TextEditingController(text: objectives[0])];
      _activityNameControllers = [
        TextEditingController(text: activities[0].name),
      ];
      _activityDescriptionControllers = [
        TextEditingController(text: activities[0].description),
      ];
    }

    _projectTitleController.addListener(_onFieldChanged);
    _summaryController.addListener(_onFieldChanged);

    // Auto-open memo if requested
    if (widget.autoOpenMemo && _currentReportId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _currentReportId != null) {
          showInternalMemoBottomSheet(context, reportId: _currentReportId!);
        }
      });
    }
  }

  Future<void> _fetchAdminFullName() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        final userDoc = await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .get();
        if (userDoc.exists) {
          final data = userDoc.data();
          setState(() {
            _adminFullName = data?['fullName'] ?? data?['name'] ?? 'Unknown';
          });
        }
      }
    } catch (e) {
      print('Error fetching admin full name: $e');
    }
  }

  void _loadExistingReportData(Map<String, dynamic> data) {
    // Set report ID for updating
    _currentReportId = data['id'];

    // Load basic fields
    _projectTitleController.text = data['reportTitle'] ?? '';
    selectedCategory = data['category'];
    _summaryController.text = data['summary'] ?? '';

    // Load objectives
    if (data['objectives'] != null && data['objectives'] is List) {
      objectives = List<String>.from(data['objectives']);
      if (objectives.isEmpty) objectives = [''];
      _objectiveControllers = objectives
          .map((obj) => TextEditingController(text: obj))
          .toList();
    } else {
      objectives = [''];
      _objectiveControllers = [TextEditingController(text: '')];
    }

    // Load activities
    if (data['activities'] != null && data['activities'] is List) {
      activities = (data['activities'] as List).map((act) {
        DateTime? date;
        if (act['date'] != null) {
          try {
            date = DateTime.parse(act['date']);
          } catch (e) {
            date = null;
          }
        }
        return Activity(
          name: act['name'] ?? '',
          description: act['description'] ?? '',
          date: date,
        );
      }).toList();
      if (activities.isEmpty) activities = [Activity()];
      _activityNameControllers = activities
          .map((act) => TextEditingController(text: act.name))
          .toList();
      _activityDescriptionControllers = activities
          .map((act) => TextEditingController(text: act.description))
          .toList();
    } else {
      activities = [Activity()];
      _activityNameControllers = [TextEditingController(text: '')];
      _activityDescriptionControllers = [TextEditingController(text: '')];
    }

    // Load images with captions
    if (data['images'] != null && data['images'] is List) {
      final imagesList = data['images'] as List;
      for (int i = 0; i < imagesList.length; i++) {
        final imageData = imagesList[i];
        if (imageData['caption'] != null) {
          imageCaptions[i] = imageData['caption'];
          _captionControllers.add(
            TextEditingController(text: imageData['caption']),
          );
        } else {
          _captionControllers.add(TextEditingController());
        }
        // Note: We can't reload the actual image files from base64 into XFile easily
        // The images will need to be re-uploaded if user wants to edit them
      }
    }
  }

  void _onFieldChanged() {
    setState(() {});
  }

  double _calculateProgress() {
    double progress = 0.0;

    // Project title: 15%
    if (_projectTitleController.text.isNotEmpty) {
      progress += 0.15;
    }

    // Category: 17%
    if (selectedCategory != null && selectedCategory!.isNotEmpty) {
      progress += 0.17;
    }

    // Executive summary: 17%
    if (_summaryController.text.isNotEmpty) {
      progress += 0.17;
    }

    // Objectives: 17%
    if (objectives.any((obj) => obj.isNotEmpty)) {
      progress += 0.17;
    }

    // Activities: 17%
    if (activities.any(
      (act) => act.name.isNotEmpty || act.description.isNotEmpty,
    )) {
      progress += 0.17;
    }

    // Images: 17%
    if (uploadedImages.isNotEmpty) {
      progress += 0.17;
    }

    return progress.clamp(0.0, 1.0);
  }

  @override
  void dispose() {
    _projectTitleController.removeListener(_onFieldChanged);
    _projectTitleController.dispose();
    _summaryController.removeListener(_onFieldChanged);
    _summaryController.dispose();
    for (var c in _objectiveControllers) {
      c.dispose();
    }
    for (var c in _activityNameControllers) {
      c.dispose();
    }
    for (var c in _activityDescriptionControllers) {
      c.dispose();
    }
    for (var c in _captionControllers) {
      c.dispose();
    }
    super.dispose();
  }

  void _addObjective() => setState(() {
    objectives.add('');
    _objectiveControllers.add(TextEditingController());
  });

  void _removeObjective(int i) => setState(() {
    _objectiveControllers[i].dispose();
    _objectiveControllers.removeAt(i);
    objectives.removeAt(i);
    if (objectives.isEmpty) {
      objectives.add('');
      _objectiveControllers.add(TextEditingController());
    }
  });

  void _addActivity() => setState(() {
    activities.add(Activity());
    _activityNameControllers.add(TextEditingController());
    _activityDescriptionControllers.add(TextEditingController());
  });

  void _removeActivity(int i) => setState(() {
    _activityNameControllers[i].dispose();
    _activityDescriptionControllers[i].dispose();
    _activityNameControllers.removeAt(i);
    _activityDescriptionControllers.removeAt(i);
    activities.removeAt(i);
    if (activities.isEmpty) {
      activities.add(Activity());
      _activityNameControllers.add(TextEditingController());
      _activityDescriptionControllers.add(TextEditingController());
    }
  });

  Future<void> _pickImage() async {
    try {
      final image = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 1920,
        maxHeight: 1920,
        imageQuality: 85,
      );
      if (image != null) {
        setState(() {
          uploadedImages.add(image);
          _captionControllers.add(TextEditingController());
        });
      }
    } catch (e) {
      print('Error picking image: $e');
    }
  }

  void _removeImage(int i) => setState(() {
    uploadedImages.removeAt(i);
    _captionControllers[i].dispose();
    _captionControllers.removeAt(i);
    final newCaptions = <int, String>{};
    imageCaptions.forEach((k, v) {
      if (k < i)
        newCaptions[k] = v;
      else if (k > i)
        newCaptions[k - 1] = v;
    });
    imageCaptions = newCaptions;
  });

  Future<void> _generateAICaption() async {
    if (uploadedImages.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please upload an image first')),
      );
      return;
    }
    setState(() => _isGeneratingCaption = true);
    try {
      for (int i = 0; i < uploadedImages.length; i++) {
        if (!imageCaptions.containsKey(i)) {
          final caption = await AICaptionService.generateCaption(
            uploadedImages[i],
            i + 1,
          );
          setState(() {
            imageCaptions[i] = caption;
            _captionControllers[i].text = caption;
          });
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
    setState(() => _isGeneratingCaption = false);
  }

  Future<void> _pickDate(int index) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: activities[index].date ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.light(
            primary: AppColors.accentGreen,
            onPrimary: AppColors.primary,
            onSurface: AppColors.textDark,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => activities[index].date = picked);
  }

  Future<void> _handleDownloadAndSave() async {
    setState(() => _isGeneratingPdf = true);
    print('PDF generation started...');
    try {
      final pdf = pw.Document();
      print('PDF document created');

      // Create a list to hold image bytes as Uint8List
      List<Uint8List> imageBytesList = [];

      // Load all images as Uint8List
      for (var imageFile in uploadedImages) {
        try {
          final bytes = await imageFile.readAsBytes();
          imageBytesList.add(Uint8List.fromList(bytes));
        } catch (e) {
          print('Error loading image ${imageFile.path}: $e');
          imageBytesList.add(Uint8List(0));
        }
      }

      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          build: (pw.Context context) => [
            // Header
            pw.Header(
              level: 0,
              child: pw.Text(
                "${_projectTitleController.text}",
                style: pw.TextStyle(
                  fontSize: 14,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            ),
            pw.SizedBox(height: 10),

            // Executive Summary
            pw.Text(
              "Executive Summary:",
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 12),
            ),
            pw.SizedBox(height: 5),
            pw.Text(
              _summaryController.text.isNotEmpty
                  ? _summaryController.text
                  : 'No summary provided',
            ),
            pw.SizedBox(height: 20),

            // Objectives
            pw.Text(
              "Objectives:",
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 12),
            ),
            pw.SizedBox(height: 5),
            ...objectives
                .where((o) => o.isNotEmpty)
                .map((o) => pw.Bullet(text: o))
                .toList(),
            if (objectives.every((o) => o.isEmpty))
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

            if (activities.isNotEmpty &&
                activities.any(
                  (a) => a.name.isNotEmpty || a.description.isNotEmpty,
                ))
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
                  for (var a in activities)
                    if (a.name.isNotEmpty || a.description.isNotEmpty)
                      [
                        a.name.isNotEmpty ? a.name : 'N/A',
                        a.date != null
                            ? DateFormat('yyyy-MM-dd').format(a.date!)
                            : 'Not set',
                        a.description.isNotEmpty
                            ? a.description
                            : 'No description',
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
            if (uploadedImages.isNotEmpty) ...[
              pw.Text(
                "Media:",
                style: pw.TextStyle(
                  fontWeight: pw.FontWeight.bold,
                  fontSize: 12,
                ),
              ),
              pw.SizedBox(height: 10),

              // Display images with captions
              ...uploadedImages.asMap().entries.map((entry) {
                final index = entry.key;
                final imageXFile = entry.value;
                final imagePath = imageXFile.path;
                final caption = imageCaptions[index] ?? '';

                // Check if we have bytes for this image
                final hasBytes =
                    index < imageBytesList.length &&
                    imageBytesList[index].isNotEmpty;

                return pw.Center(
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.center,
                    children: [
                      pw.SizedBox(height: 20),

                      // Image container
                      pw.Container(
                        width: 300,
                        height: 200,
                        child: hasBytes
                            ? pw.Center(
                                child: pw.Image(
                                  pw.MemoryImage(imageBytesList[index]),
                                  fit: pw.BoxFit.contain,
                                ),
                              )
                            : pw.Center(
                                child: pw.Text(
                                  'Image unavailable\n(${imagePath.split('/').last})',
                                  style: pw.TextStyle(
                                    fontSize: 12,
                                    color: PdfColors.grey600,
                                  ),
                                  textAlign: pw.TextAlign.center,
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
              }).toList(),
            ],
          ],
        ),
      );

      // Save and share/download the PDF
      print('Saving PDF...');
      final pdfBytes = await pdf.save();
      print('PDF bytes generated: ${pdfBytes.length} bytes');

      final fileName =
          '${_projectTitleController.text.isNotEmpty ? _projectTitleController.text.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '_') : 'Report'}.pdf';

      bool savedDirectly = false;

      // On Desktop platforms, try to save directly to Downloads
      // Guard with !kIsWeb to prevent accessing Platform on Web
      if (!kIsWeb &&
          (Platform.isWindows || Platform.isMacOS || Platform.isLinux)) {
        try {
          final downloadDir = await getDownloadsDirectory();
          if (downloadDir != null) {
            final savePath =
                '${downloadDir.path}${Platform.pathSeparator}$fileName';
            final file = File(savePath);
            await file.writeAsBytes(pdfBytes);
            savedDirectly = true;
            print('Saved to $savePath');

            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Report saved to Downloads: $fileName'),
                  duration: const Duration(seconds: 5),
                  action: SnackBarAction(
                    label: 'Open Folder',
                    onPressed: () {
                      // Try to open the directory (Windows specific command, simple version)
                      if (Platform.isWindows) {
                        Process.run('explorer.exe', [downloadDir.path]);
                      }
                    },
                  ),
                ),
              );
            }
          }
        } catch (e) {
          print('Error saving to downloads: $e');
          // Fallback to sharePdf if direct save fails
        }
      }

      if (!savedDirectly) {
        await Printing.sharePdf(bytes: pdfBytes, filename: fileName);
        print('PDF share dialog opened');

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('PDF generated successfully!')),
          );
        }
      }
    } catch (e, stackTrace) {
      print('Error generating PDF: $e');
      print('Stack trace: $stackTrace');
      if (mounted) {
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Error'),
            content: Text('Failed to generate PDF: $e'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text('OK'),
              ),
            ],
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isGeneratingPdf = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    child: Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Color(0xFFF8FAFB),
                            Colors.white,
                            Color(0xFFF8FAFB),
                          ],
                        ),
                      ),
                      child: Column(
                        children: [
                          CustomAppBar(
                            title: "Create Report",
                            progress: _calculateProgress(),
                            onLeftIconPressed: () {
                              Navigator.of(context).pushReplacement(
                                MaterialPageRoute(
                                  builder: (context) => const AdminHomeScreen(),
                                ),
                              );
                            },
                            onRightIconPressed: () {
                              if (_currentReportId != null) {
                                showInternalMemoBottomSheet(
                                  context,
                                  reportId: _currentReportId!,
                                );
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Please save the report first before adding memos',
                                    ),
                                  ),
                                );
                              }
                            },
                          ),
                          const SizedBox(height: 15),
                          Padding(
                            padding: const EdgeInsets.only(left: 18, right: 18),
                            child: Column(
                              children: [
                                _buildProjectTitle(),
                                _buildCategory(),
                                _buildExecutiveSummary(),
                                _buildObjectives(),
                                _buildActivities(),
                                _buildImages(),
                              ],
                            ),
                          ),
                          _buildBottomButtons(),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            bottom: 100,
            right: 5,
            child: GestureDetector(
              onTap: () => showChatbotBottomSheet(context),
              child: Image.network(
                "https://storage.googleapis.com/tagjs-prod.appspot.com/v1/YZcEuTrTTz/ochu7btx_expires_30_days.png",
                width: 160,
                height: 160,
                fit: BoxFit.fill,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProjectTitle() => FormCard(
    padding: const EdgeInsets.only(top: 21, bottom: 21, left: 22, right: 22),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: "Report Title",
          iconUrl:
              "https://storage.googleapis.com/tagjs-prod.appspot.com/v1/YZcEuTrTTz/ikkdnpeq_expires_30_days.png",
        ),
        FormTextField(
          hintText: "Enter report title...",
          controller: _projectTitleController,
        ),
      ],
    ),
  );

  Widget _buildCategory() => FormCard(
    padding: const EdgeInsets.only(top: 21, bottom: 21, left: 22, right: 22),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: "Category",
          iconUrl:
              "https://storage.googleapis.com/tagjs-prod.appspot.com/v1/YZcEuTrTTz/ixsoqdm6_expires_30_days.png",
        ),
        Container(
          decoration: AppDecorations.inputDecoration,
          padding: const EdgeInsets.only(right: 16),
          child: DropdownButtonFormField<String>(
            value: selectedCategory,
            decoration: InputDecoration(
              hintText: "Select category...",
              hintStyle: AppTextStyles.hintText,
              isDense: true,
              contentPadding: EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 13,
              ),
              border: InputBorder.none,
            ),
            style: AppTextStyles.inputText,
            icon: Image.network(
              "https://storage.googleapis.com/tagjs-prod.appspot.com/v1/YZcEuTrTTz/lcesdr6l_expires_30_days.png",
              width: 15,
              height: 15,
            ),
            items:
                [
                      "Project Report",
                      "Progress Report",
                      "Event Report",
                      "Visit Report",
                    ]
                    .map(
                      (e) => DropdownMenuItem(
                        value: e,
                        child: Text(e, style: AppTextStyles.inputText),
                      ),
                    )
                    .toList(),
            onChanged: (v) => setState(() => selectedCategory = v),
          ),
        ),
      ],
    ),
  );

  Widget _buildExecutiveSummary() => FormCard(
    padding: const EdgeInsets.only(top: 21, bottom: 21, left: 22, right: 22),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: "Executive Summary",
          iconUrl:
              "https://storage.googleapis.com/tagjs-prod.appspot.com/v1/YZcEuTrTTz/hxrf7yjk_expires_30_days.png",
        ),
        FormTextField(
          hintText: "Enter executive summary...",
          maxLines: null,
          controller: _summaryController,
        ),
      ],
    ),
  );

  Widget _buildObjectives() => FormCard(
    margin: const EdgeInsets.only(bottom: 25),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: "Objectives",
          iconUrl:
              "https://storage.googleapis.com/tagjs-prod.appspot.com/v1/YZcEuTrTTz/cwmr6lar_expires_30_days.png",
          onAddPressed: _addObjective,
          addIconUrl:
              "https://storage.googleapis.com/tagjs-prod.appspot.com/v1/YZcEuTrTTz/zw8hk3zg_expires_30_days.png",
        ),
        ...objectives.asMap().entries.map((e) => _buildObjectiveItem(e.key)),
      ],
    ),
  );

  Widget _buildObjectiveItem(int index) => Container(
    decoration: AppDecorations.inputDecoration,
    margin: EdgeInsets.only(top: index == 0 ? 12 : 8, bottom: 12),
    child: Row(
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 17),
          child: NumberBadge(number: index + 1),
        ),
        Expanded(
          child: TextField(
            controller: _objectiveControllers[index],
            maxLines: null,
            style: AppTextStyles.inputText,
            onChanged: (v) => objectives[index] = v,
            decoration: InputDecoration(
              hintText: "Objective ${index + 1}...",
              hintStyle: AppTextStyles.hintText,
              isDense: true,
              contentPadding: EdgeInsets.symmetric(
                vertical: 12,
                horizontal: objectives.length > 1 ? 0 : 17,
              ),
              border: InputBorder.none,
            ),
          ),
        ),
        if (objectives.length > 1)
          GestureDetector(
            onTap: () => _removeObjective(index),
            child: const Padding(
              padding: EdgeInsets.all(8),
              child: Icon(Icons.close, size: 18, color: AppColors.textMuted),
            ),
          ),
      ],
    ),
  );

  Widget _buildActivities() => FormCard(
    margin: const EdgeInsets.only(bottom: 25),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: "Activities",
          iconUrl:
              "https://storage.googleapis.com/tagjs-prod.appspot.com/v1/YZcEuTrTTz/yt9loqr4_expires_30_days.png",
          onAddPressed: _addActivity,
          addIconUrl:
              "https://storage.googleapis.com/tagjs-prod.appspot.com/v1/YZcEuTrTTz/49g3yphd_expires_30_days.png",
        ),
        ...activities.asMap().entries.map((e) => _buildActivityItem(e.key)),
      ],
    ),
  );

  Widget _buildActivityItem(int index) => Container(
    decoration: AppDecorations.activityCard,
    margin: EdgeInsets.only(top: index == 0 ? 0 : 12, bottom: 25),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.all(17),
          child: Row(
            children: [
              NumberBadge(number: index + 1, filled: true),
              Expanded(
                child: TextField(
                  controller: _activityNameControllers[index],
                  style: AppTextStyles.inputText,
                  onChanged: (v) => activities[index].name = v,
                  decoration: InputDecoration(
                    hintText: "Activity name",
                    hintStyle: AppTextStyles.hintText,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                    border: InputBorder.none,
                  ),
                ),
              ),
              if (activities.length > 1)
                GestureDetector(
                  onTap: () => _removeActivity(index),
                  child: const Padding(
                    padding: EdgeInsets.all(8),
                    child: Icon(
                      Icons.close,
                      size: 18,
                      color: AppColors.textMuted,
                    ),
                  ),
                ),
            ],
          ),
        ),
        Container(
          color: const Color(0x80F9FAFB),
          padding: const EdgeInsets.all(16),
          margin: const EdgeInsets.only(bottom: 1, left: 1, right: 1),
          child: Column(
            children: [
              Container(
                decoration: AppDecorations.inputWithBorder,
                margin: const EdgeInsets.only(bottom: 4),
                child: TextField(
                  controller: _activityDescriptionControllers[index],
                  maxLines: null,
                  style: AppTextStyles.inputText,
                  onChanged: (v) => activities[index].description = v,
                  decoration: InputDecoration(
                    hintText: "Activity description...",
                    hintStyle: AppTextStyles.hintText,
                    isDense: true,
                    contentPadding: EdgeInsets.all(16),
                    border: InputBorder.none,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              InkWell(
                onTap: () => _pickDate(index),
                child: Container(
                  decoration: AppDecorations.inputWithBorder,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        activities[index].date != null
                            ? DateFormat(
                                'MMM dd, yyyy',
                              ).format(activities[index].date!)
                            : "Select date",
                        style: GoogleFonts.poppins(
                          color: activities[index].date != null
                              ? AppColors.textDark
                              : AppColors.textMuted,
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const Icon(
                        Icons.calendar_today,
                        size: 18,
                        color: AppColors.textMuted,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _buildImages() => FormCard(
    padding: const EdgeInsets.symmetric(horizontal: 22),
    margin: EdgeInsets.zero,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 21, bottom: 16),
          child: SectionHeader(
            title: "Media",
            iconUrl:
                "https://storage.googleapis.com/tagjs-prod.appspot.com/v1/YZcEuTrTTz/780xnig2_expires_30_days.png",
            onAddPressed: _pickImage,
            addIconUrl:
                "https://storage.googleapis.com/tagjs-prod.appspot.com/v1/YZcEuTrTTz/c0yjxfsw_expires_30_days.png",
          ),
        ),
        if (uploadedImages.isNotEmpty) _buildImageList(),
        const SizedBox(height: 8),
        GreenButton(
          text: "Generate AI Caption",
          onTap: _generateAICaption,
          isLoading: _isGeneratingCaption,
        ),
        const SizedBox(height: 20),
      ],
    ),
  );

  Widget _buildImageList() => Padding(
    padding: const EdgeInsets.only(bottom: 37),
    child: Column(
      children: uploadedImages.asMap().entries.map((e) {
        final i = e.key;
        return Container(
          margin: EdgeInsets.only(
            bottom: i < uploadedImages.length - 1 ? 12 : 0,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFD0D5DB)),
                ),
                child: Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: kIsWeb
                          ? Image.network(
                              e.value.path,
                              width: 80,
                              height: 80,
                              fit: BoxFit.cover,
                            )
                          : Image.file(
                              File(e.value.path),
                              width: 80,
                              height: 80,
                              fit: BoxFit.cover,
                            ),
                    ),
                    Positioned(
                      top: 4,
                      right: 4,
                      child: GestureDetector(
                        onTap: () => _removeImage(i),
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.6),
                            shape: BoxShape.circle,
                          ),
                          padding: const EdgeInsets.all(4),
                          child: const Icon(
                            Icons.close,
                            size: 14,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: imageCaptions.containsKey(i)
                    ? Container(
                        decoration: AppDecorations.inputDecoration,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: TextField(
                          controller: _captionControllers[i],
                          style: AppTextStyles.inputText,
                          onChanged: (v) => imageCaptions[i] = v,
                          decoration: InputDecoration(
                            hintText: 'Edit caption...',
                            hintStyle: AppTextStyles.hintText,
                            isDense: true,
                            contentPadding: EdgeInsets.symmetric(vertical: 12),
                            border: InputBorder.none,
                          ),
                        ),
                      )
                    : Container(
                        height: 80,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Click "Generate AI Caption" to add caption',
                          style: GoogleFonts.poppins(
                            color: AppColors.textMuted,
                            fontSize: 12,
                            fontStyle: FontStyle.italic,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
              ),
            ],
          ),
        );
      }).toList(),
    ),
  );

  Future<void> _saveToFirebase({required String status}) async {
    try {
      final activitiesData = activities.map((activity) {
        return {
          'name': activity.name,
          'description': activity.description,
          'date': activity.date?.toIso8601String(),
        };
      }).toList();

      final validObjectives = objectives
          .where((obj) => obj.isNotEmpty)
          .toList();

      // Prepare images with captions
      final imagesData = <Map<String, dynamic>>[];
      for (int i = 0; i < uploadedImages.length; i++) {
        try {
          final imageFile = uploadedImages[i];
          final bytes = await imageFile.readAsBytes();
          final base64Image = base64Encode(bytes);
          final caption = imageCaptions[i] ?? '';

          imagesData.add({
            'imageData': base64Image,
            'caption': caption,
            'fileName': imageFile.name,
          });
        } catch (e) {
          print('Error processing image $i: $e');
        }
      }

      if (_currentReportId == null) {
        final reportId = await FirebaseService.saveReport(
          reportTitle: _projectTitleController.text,
          category: selectedCategory,
          summary: _summaryController.text,
          objectives: validObjectives,
          activities: activitiesData,
          status: status,
          images: imagesData,
          reportAuthor: _adminFullName,
        );
        setState(() => _currentReportId = reportId);
      } else {
        await FirebaseService.updateReport(
          reportId: _currentReportId!,
          reportTitle: _projectTitleController.text,
          category: selectedCategory,
          summary: _summaryController.text,
          objectives: validObjectives,
          activities: activitiesData,
          status: status,
          images: imagesData,
          reportAuthor: _adminFullName,
        );
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Report saved as $status successfully!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error saving report: $e')));
      }
    }
  }

  String _getReportStatus() {
    final progress = _calculateProgress();
    if (progress >= 1.0) {
      return 'draft';
    } else {
      return 'ongoing';
    }
  }

  Widget _buildBottomButtons() => Container(
    decoration: const BoxDecoration(
      color: Color(0xCCFFFFFF),
      boxShadow: [
        BoxShadow(
          color: Color(0x40000000),
          blurRadius: 50,
          offset: Offset(0, 25),
        ),
      ],
    ),
    padding: const EdgeInsets.all(20),
    margin: const EdgeInsets.only(top: 44), // Remove left/right margin
    child: Row(
      children: [
        Expanded(
          child: Container(
            margin: const EdgeInsets.only(
              right: 13,
            ), // Move margin to container
            child: OutlineButton(
              text: "Save Draft",
              onTap: () async {
                final status = _getReportStatus();
                await _saveToFirebase(status: status);
              },
            ),
          ),
        ),
        Expanded(
          child: GreenButton(
            text: "Download Report",
            isLoading: _isGeneratingPdf,
            onTap: () async {
              final status = _getReportStatus();
              await _saveToFirebase(status: status);
              await _handleDownloadAndSave();
            },
          ),
        ),
      ],
    ),
  );
}
