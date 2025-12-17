import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'admin_internal_memo_screen.dart';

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
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: const [
          BoxShadow(
            color: Color(0x1A000000),
            blurRadius: 2,
            offset: Offset(0, 1),
          ),
        ],
      ),
      padding: const EdgeInsets.only(bottom: 2, left: 16, right: 16),
      width: double.infinity,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Left Icon/Button (back) with original spacing box
          GestureDetector(
            onTap: onLeftIconPressed ??
                    () {
                  Navigator.of(context).maybePop();
                },
            child: Container(
              margin: const EdgeInsets.only(top: 17, right: 55),
              width: 39,
              height: 39,
              alignment: Alignment.center,
              child: const Icon(
                Icons.arrow_back_ios_new,
                size: 20,
                color: Color(0xFF1D2838),
              ),
            ),
          ),

          // Title and Progress Section (original IntrinsicWidth/Height layout)
          IntrinsicWidth(
            child: IntrinsicHeight(
              child: Container(
                margin: const EdgeInsets.only(top: 18, right: 2),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title
                    Container(
                      margin: const EdgeInsets.only(bottom: 8, left: 27),
                      child: Text(
                        title,
                        style: const TextStyle(
                          color: Color(0xFF1D2838),
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),

                    // Progress Bar
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(37170400),
                        gradient: const LinearGradient(
                          begin: Alignment(-1, -1),
                          end: Alignment(-1, 1),
                          colors: [
                            Color(0xFFE5E7EB),
                            Color(0xFFE5E7EB),
                          ],
                        ),
                      ),
                      width: 127,
                      height: 5,
                      child: Stack(
                        children: [
                          // Background
                          Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(37170400),
                              color: const Color(0xFFE5E7EB),
                            ),
                          ),

                          // Progress Fill
                          Container(
                            width: 127 * progress.clamp(0.0, 1.0),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(37170400),
                              color: const Color(0xFF3B82F6),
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

          // Progress Percentage (separate, like original)
          Container(
            margin: const EdgeInsets.only(top: 44, bottom: 16),
            child: Text(
              "${(progress * 100).toInt()}%",
              style: const TextStyle(
                color: Color(0xFF697282),
                fontSize: 12,
              ),
            ),
          ),

          // Spacer to push right icon to the end
          Expanded(
            child: Container(
              width: double.infinity,
              child: const SizedBox(),
            ),
          ),

          // Right Icon/Button (circular add) with top margin
          GestureDetector(
            onTap: onRightIconPressed,
            child: Container(
              margin: const EdgeInsets.only(top: 17),
              padding: const EdgeInsets.all(8),
              child: const Icon(
                Icons.message,
                color: Color(0xFF1D2838),
                size: 28,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class Activity {
  String name;
  String description;
  DateTime? date;

  Activity({this.name = '', this.description = '', this.date});
}

class CreateReport extends StatefulWidget {
  const CreateReport({super.key});
  @override
  CreateReportState createState() => CreateReportState();
}
class CreateReportState extends State<CreateReport> {
  String executiveSummary = '';
  List<String> objectives = [''];
  List<TextEditingController> _objectiveControllers = [];
  List<Activity> activities = [Activity()];
  List<TextEditingController> _activityNameControllers = [];
  List<TextEditingController> _activityDescriptionControllers = [];
  List<String> uploadedImages = [];
  String? selectedCategory;
  Offset _fabPosition = Offset(-15, 14);

  @override
  void initState() {
    super.initState();
    _objectiveControllers = [TextEditingController(text: objectives[0])];
    _activityNameControllers = [TextEditingController(text: activities[0].name)];
    _activityDescriptionControllers = [TextEditingController(text: activities[0].description)];
  }

  @override
  void dispose() {
    for (var controller in _objectiveControllers) {
      controller.dispose();
    }
    for (var controller in _activityNameControllers) {
      controller.dispose();
    }
    for (var controller in _activityDescriptionControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  void _addObjective() {
    setState(() {
      objectives.add('');
      _objectiveControllers.add(TextEditingController(text: ''));
    });
  }

  void _removeObjective(int index) {
    setState(() {
      _objectiveControllers[index].dispose();
      _objectiveControllers.removeAt(index);
      objectives.removeAt(index);
      if (objectives.isEmpty) {
        objectives.add('');
        _objectiveControllers.add(TextEditingController(text: ''));
      }
    });
  }

  void _updateObjective(int index, String value) {
    objectives[index] = value;
  }

  void _addActivity() {
    setState(() {
      activities.add(Activity());
      _activityNameControllers.add(TextEditingController(text: ''));
      _activityDescriptionControllers.add(TextEditingController(text: ''));
    });
  }

  void _removeActivity(int index) {
    setState(() {
      _activityNameControllers[index].dispose();
      _activityDescriptionControllers[index].dispose();
      _activityNameControllers.removeAt(index);
      _activityDescriptionControllers.removeAt(index);
      activities.removeAt(index);
      if (activities.isEmpty) {
        activities.add(Activity());
        _activityNameControllers.add(TextEditingController(text: ''));
        _activityDescriptionControllers.add(TextEditingController(text: ''));
      }
    });
  }

  void _updateActivityName(int index, String value) {
    activities[index].name = value;
  }

  void _updateActivityDescription(int index, String value) {
    activities[index].description = value;
  }

  void _updateActivityDate(int index, DateTime? date) {
    setState(() {
      activities[index].date = date;
    });
  }

  Future<void> _pickAndAddImage() async {
    final ImagePicker picker = ImagePicker();
    try {
      final XFile? image = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1920,
        maxHeight: 1920,
        imageQuality: 85,
      );
      if (image != null) {
        setState(() {
          uploadedImages.add(image.path);
        });
      }
    } catch (e) {
      // Handle error (permission denied, etc.)
      print('Error picking image: $e');
    }
  }

  void _removeImage(int index) {
    setState(() {
      uploadedImages.removeAt(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
          children: [
      SafeArea(
      child: Container(
      constraints: const BoxConstraints.expand(),
      color: Color(0xFFFFFFFF),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: IntrinsicHeight(
              child: Container(
                color: Color(0xFFFFFFFF),
                width: double.infinity,
                height: double.infinity,
                child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        IntrinsicHeight(
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment(-1, -1),
                                end: Alignment(-1, 1),
                                colors: [
                                  Color(0xFFF8FAFB),
                                  Color(0xFFFFFFFF),
                                  Color(0xFFF8FAFB),
                                ],
                              ),
                            ),
                            padding: const EdgeInsets.only( bottom: 1),
                            width: double.infinity,
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  CustomAppBar(
                                    title: "Create Report",
                                    progress: 0.0,
                                    onLeftIconPressed: () {
                                      Navigator.of(context).maybePop();
                                    },
                                    onRightIconPressed: () {
                                      showInternalMemoBottomSheet(context);
                                    },
                                  ),
                                  const SizedBox(height: 24),
                                  IntrinsicHeight(
                                    child: Container(
                                      margin: const EdgeInsets.only( right: 21),
                                      width: double.infinity,
                                      child: Row(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Container(
                                              margin: const EdgeInsets.only( top: 173, right: 18),
                                              width: 1,
                                              height: 1,
                                              child: SizedBox(),
                                            ),
                                            Expanded(
                                              child: IntrinsicHeight(
                                                child: Container(
                                                  width: double.infinity,
                                                  child: Column(
                                                      crossAxisAlignment: CrossAxisAlignment.start,
                                                      children: [
                                                        IntrinsicHeight(
                                                          child: Container(
                                                            decoration: BoxDecoration(
                                                              border: Border.all(
                                                                color: Color(0xFFF2F4F6),
                                                                width: 1,
                                                              ),
                                                              borderRadius: BorderRadius.circular(16),
                                                              color: Color(0xFFFFFFFF),
                                                              boxShadow: [
                                                                BoxShadow(
                                                                  color: Color(0x1A000000),
                                                                  blurRadius: 2,
                                                                  offset: Offset(0, 1),
                                                                ),
                                                              ],
                                                            ),
                                                            padding: const EdgeInsets.only( top: 21, bottom: 21, right: 22),
                                                            margin: const EdgeInsets.only( bottom: 24),
                                                            width: double.infinity,
                                                            child: Column(
                                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                                children: [
                                                                  IntrinsicWidth(
                                                                    child: IntrinsicHeight(
                                                                      child: Container(
                                                                        margin: const EdgeInsets.only( bottom: 4, left: 22),
                                                                        child: Row(
                                                                            crossAxisAlignment: CrossAxisAlignment.center,
                                                                            children: [
                                                                              Container(
                                                                                  margin: const EdgeInsets.only( right: 12),
                                                                                  width: 60,
                                                                                  height: 60,
                                                                                  child: Image.network(
                                                                                    "https://storage.googleapis.com/tagjs-prod.appspot.com/v1/YZcEuTrTTz/ikkdnpeq_expires_30_days.png",
                                                                                    fit: BoxFit.fill,
                                                                                  )
                                                                              ),
                                                                              Text(
                                                                                "Project Title",
                                                                                style: TextStyle(
                                                                                  color: Color(0xFF354152),
                                                                                  fontSize: 18,
                                                                                ),
                                                                              ),
                                                                            ]
                                                                        ),
                                                                      ),
                                                                    ),
                                                                  ),
                                                                  IntrinsicHeight(
                                                                    child: Container(
                                                                      alignment: Alignment.center,
                                                                      decoration: BoxDecoration(
                                                                        borderRadius: BorderRadius.circular(14),
                                                                        color: Color(0xFFF9FAFA),
                                                                      ),
                                                                      margin: const EdgeInsets.only( left: 22),
                                                                      width: double.infinity,
                                                                      child: TextField(
                                                                        style: TextStyle(
                                                                          color: Color(0xFF354152),
                                                                          fontSize: 16,
                                                                        ),
                                                                        decoration: InputDecoration(
                                                                          hintText: "Enter project title...",
                                                                          hintStyle: TextStyle(
                                                                            color: Color(0xFF99A1AE),
                                                                            fontSize: 16,
                                                                          ),
                                                                          isDense: true,
                                                                          contentPadding: const EdgeInsets.only( top: 12, bottom: 12, left: 17, right: 17),
                                                                          border: InputBorder.none,
                                                                          focusedBorder: InputBorder.none,
                                                                          filled: false,
                                                                        ),
                                                                      ),
                                                                    ),
                                                                  ),
                                                                ]
                                                            ),
                                                          ),
                                                        ),
                                                        IntrinsicHeight(
                                                          child: Container(
                                                            decoration: BoxDecoration(
                                                              border: Border.all(
                                                                color: Color(0xFFF2F4F6),
                                                                width: 1,
                                                              ),
                                                              borderRadius: BorderRadius.circular(16),
                                                              color: Color(0xFFFFFFFF),
                                                              boxShadow: [
                                                                BoxShadow(
                                                                  color: Color(0x1A000000),
                                                                  blurRadius: 2,
                                                                  offset: Offset(0, 1),
                                                                ),
                                                              ],
                                                            ),
                                                            padding: const EdgeInsets.only( top: 21, bottom: 21, right: 22),
                                                            margin: const EdgeInsets.only( bottom: 24),
                                                            width: double.infinity,
                                                            child: Column(
                                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                                children: [
                                                                  IntrinsicWidth(
                                                                    child: IntrinsicHeight(
                                                                      child: Container(
                                                                        margin: const EdgeInsets.only( bottom: 4, left: 22),
                                                                        child: Row(
                                                                            crossAxisAlignment: CrossAxisAlignment.center,
                                                                            children: [
                                                                              Container(
                                                                                  margin: const EdgeInsets.only( right: 12),
                                                                                  width: 60,
                                                                                  height: 60,
                                                                                  child: Image.network(
                                                                                    "https://storage.googleapis.com/tagjs-prod.appspot.com/v1/YZcEuTrTTz/ixsoqdm6_expires_30_days.png",
                                                                                    fit: BoxFit.fill,
                                                                                  )
                                                                              ),
                                                                              Text(
                                                                                "Category",
                                                                                style: TextStyle(
                                                                                  color: Color(0xFF354152),
                                                                                  fontSize: 18,
                                                                                ),
                                                                              ),
                                                                            ]
                                                                        ),
                                                                      ),
                                                                    ),
                                                                  ),
                                                                  IntrinsicHeight(
                                                                    child: Container(
                                                                      decoration: BoxDecoration(
                                                                        borderRadius: BorderRadius.circular(14),
                                                                        color: Color(0xFFF9FAFA),
                                                                      ),
                                                                      padding: const EdgeInsets.only( right: 16),
                                                                      margin: const EdgeInsets.only( left: 22),
                                                                      width: double.infinity,
                                                                      child: Row(
                                                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                                          children: [
                                                                            Expanded(
                                                                              child: IntrinsicHeight(
                                                                                child: Container(
                                                                                  alignment: Alignment.center,
                                                                                  margin: const EdgeInsets.only( right: 4),
                                                                                  width: double.infinity,
                                                                                  child: DropdownButtonFormField<String>(
                                                                                    value: selectedCategory,
                                                                                    decoration: InputDecoration(
                                                                                      hintText: "Select category...",
                                                                                      hintStyle: TextStyle(
                                                                                        color: Color(0xFF99A1AE),
                                                                                        fontSize: 16,
                                                                                      ),
                                                                                      isDense: true,
                                                                                      contentPadding: const EdgeInsets.only( top: 13, bottom: 13, left: 16),
                                                                                      border: InputBorder.none,
                                                                                      focusedBorder: InputBorder.none,
                                                                                      enabledBorder: InputBorder.none,
                                                                                      filled: false,
                                                                                    ),
                                                                                    style: TextStyle(
                                                                                      color: Color(0xFF354152),
                                                                                      fontSize: 16,
                                                                                    ),
                                                                                    icon: Container(
                                                                                        width: 15,
                                                                                        height: 15,
                                                                                        child: ClipRRect(
                                                                                            borderRadius: BorderRadius.circular(14),
                                                                                            child: Image.network(
                                                                                              "https://storage.googleapis.com/tagjs-prod.appspot.com/v1/YZcEuTrTTz/lcesdr6l_expires_30_days.png",
                                                                                              fit: BoxFit.fill,
                                                                                            )
                                                                                        )
                                                                                    ),
                                                                                    items: [
                                                                                      DropdownMenuItem<String>(
                                                                                        value: "Project Report",
                                                                                        child: Text(
                                                                                          "Project Report",
                                                                                          style: TextStyle(
                                                                                            color: Color(0xFF354152),
                                                                                          ),
                                                                                        ),
                                                                                      ),
                                                                                      DropdownMenuItem<String>(
                                                                                        value: "Progress Report",
                                                                                        child: Text(
                                                                                          "Progress Report",
                                                                                          style: TextStyle(
                                                                                            color: Color(0xFF354152),
                                                                                          ),
                                                                                        ),
                                                                                      ),
                                                                                      DropdownMenuItem<String>(
                                                                                        value: "Event Report",
                                                                                        child: Text(
                                                                                          "Event Report",
                                                                                          style: TextStyle(
                                                                                            color: Color(0xFF354152),
                                                                                          ),
                                                                                        ),
                                                                                      ),
                                                                                      DropdownMenuItem<String>(
                                                                                        value: "Visit Report",
                                                                                        child: Text(
                                                                                          "Visit Report",
                                                                                          style: TextStyle(
                                                                                            color: Color(0xFF354152),
                                                                                          ),
                                                                                        ),
                                                                                      ),
                                                                                    ],
                                                                                    onChanged: (value) {
                                                                                      setState(() { selectedCategory = value; });
                                                                                    },
                                                                                  ),
                                                                                ),
                                                                              ),
                                                                            ),
                                                                          ]
                                                                      ),
                                                                    ),
                                                                  ),
                                                                ]
                                                            ),
                                                          ),
                                                        ),
                                                        IntrinsicHeight(
                                                          child: Container(
                                                            decoration: BoxDecoration(
                                                              border: Border.all(
                                                                color: Color(0xFFF2F4F6),
                                                                width: 1,
                                                              ),
                                                              borderRadius: BorderRadius.circular(16),
                                                              color: Color(0xFFFFFFFF),
                                                              boxShadow: [
                                                                BoxShadow(
                                                                  color: Color(0x1A000000),
                                                                  blurRadius: 2,
                                                                  offset: Offset(0, 1),
                                                                ),
                                                              ],
                                                            ),
                                                            padding: const EdgeInsets.only(top: 21, bottom: 21, right: 22),
                                                            margin: const EdgeInsets.only(bottom: 24),
                                                            width: double.infinity,
                                                            child: Column(
                                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                                children: [
                                                                  IntrinsicWidth(
                                                                    child: IntrinsicHeight(
                                                                      child: Container(
                                                                        margin: const EdgeInsets.only(bottom: 4, left: 22),
                                                                        child: Row(
                                                                            crossAxisAlignment: CrossAxisAlignment.center,
                                                                            children: [
                                                                              Container(
                                                                                  margin: const EdgeInsets.only(right: 12),
                                                                                  width: 60,
                                                                                  height: 60,
                                                                                  child: Image.network(
                                                                                    "https://storage.googleapis.com/tagjs-prod.appspot.com/v1/YZcEuTrTTz/hxrf7yjk_expires_30_days.png",
                                                                                    fit: BoxFit.fill,
                                                                                  )
                                                                              ),
                                                                              Text(
                                                                                "Executive Summary",
                                                                                style: TextStyle(
                                                                                  color: Color(0xFF354152),
                                                                                  fontSize: 18,
                                                                                ),
                                                                              ),
                                                                            ]
                                                                        ),
                                                                      ),
                                                                    ),
                                                                  ),
                                                                  Container(
                                                                    margin: const EdgeInsets.only(left: 22),
                                                                    width: double.infinity,
                                                                    child: Column(
                                                                        crossAxisAlignment: CrossAxisAlignment.start,
                                                                        children: [
                                                                          Container(
                                                                            decoration: BoxDecoration(
                                                                              borderRadius: BorderRadius.circular(14),
                                                                              color: Color(0xFFF9FAFA),
                                                                            ),
                                                                            padding: const EdgeInsets.only(left: 16, right: 16),
                                                                            margin: const EdgeInsets.only(bottom: 18),
                                                                            width: double.infinity,
                                                                            child: TextField(
                                                                              maxLines: null,
                                                                              textInputAction: TextInputAction.newline,
                                                                              style: TextStyle(
                                                                                color: Color(0xFF354152),
                                                                                fontSize: 16,
                                                                              ),
                                                                              onChanged: (value) {
                                                                                setState(() { executiveSummary = value; });
                                                                              },
                                                                              decoration: InputDecoration(
                                                                                hintText: "Enter executive summary...",
                                                                                hintStyle: TextStyle(
                                                                                  color: Color(0xFF99A1AE),
                                                                                  fontSize: 16,
                                                                                ),
                                                                                isDense: true,
                                                                                contentPadding: const EdgeInsets.only(top: 12, bottom: 12),
                                                                                border: InputBorder.none,
                                                                                focusedBorder: InputBorder.none,
                                                                                filled: false,
                                                                              ),
                                                                            ),
                                                                          ),
                                                                        ]
                                                                    ),
                                                                  ),
                                                                ]
                                                            ),
                                                          ),
                                                        ),
                                                        IntrinsicHeight(
                                                          child: Container(
                                                            decoration: BoxDecoration(
                                                              border: Border.all(
                                                                color: Color(0xFFF2F4F6),
                                                                width: 1,
                                                              ),
                                                              borderRadius: BorderRadius.circular(16),
                                                              color: Color(0xFFFFFFFF),
                                                              boxShadow: [
                                                                BoxShadow(
                                                                  color: Color(0x1A000000),
                                                                  blurRadius: 2,
                                                                  offset: Offset(0, 1),
                                                                ),
                                                              ],
                                                            ),
                                                            padding: const EdgeInsets.only(top: 21, bottom: 21, left: 22, right: 22),
                                                            margin: const EdgeInsets.only(bottom: 25),
                                                            width: double.infinity,
                                                            child: Column(
                                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                                children: [
                                                                  Container(
                                                                    margin: const EdgeInsets.only(bottom: 4),
                                                                    width: double.infinity,
                                                                    child: Row(
                                                                        crossAxisAlignment: CrossAxisAlignment.center,
                                                                        children: [
                                                                          Container(
                                                                              margin: const EdgeInsets.only(right: 12),
                                                                              width: 60,
                                                                              height: 60,
                                                                              child: Image.network(
                                                                                "https://storage.googleapis.com/tagjs-prod.appspot.com/v1/YZcEuTrTTz/cwmr6lar_expires_30_days.png",
                                                                                fit: BoxFit.fill,
                                                                              )
                                                                          ),
                                                                          Text(
                                                                            "Objectives",
                                                                            style: TextStyle(
                                                                              color: Color(0xFF354152),
                                                                              fontSize: 18,
                                                                            ),
                                                                          ),
                                                                          Expanded(
                                                                            child: Container(),
                                                                          ),
                                                                          GestureDetector(
                                                                            onTap: _addObjective,
                                                                            child: Transform.translate(
                                                                                offset: Offset(0, -5),
                                                                                child: Container(
                                                                                    width: 50,
                                                                                    height: 50,
                                                                                    child: Image.network(
                                                                                      "https://storage.googleapis.com/tagjs-prod.appspot.com/v1/YZcEuTrTTz/zw8hk3zg_expires_30_days.png",
                                                                                      fit: BoxFit.fill,
                                                                                    )
                                                                                )
                                                                            ),
                                                                          ),
                                                                        ]
                                                                    ),
                                                                  ),
                                                                  Column(
                                                                    children: objectives.asMap().entries.map((entry) {
                                                                      final index = entry.key;
                                                                      return Container(
                                                                        decoration: BoxDecoration(
                                                                          borderRadius: BorderRadius.circular(14),
                                                                          color: Color(0xFFF9FAFA),
                                                                        ),
                                                                        margin: EdgeInsets.only(
                                                                          top: index == 0 ? 12 : 8,
                                                                          bottom: 12,
                                                                        ),
                                                                        width: double.infinity,
                                                                        child: Row(
                                                                            children: [
                                                                              Container(
                                                                                width: 24,
                                                                                height: 24,
                                                                                decoration: BoxDecoration(
                                                                                  borderRadius: BorderRadius.circular(37170400),
                                                                                  color: Color(0x339AFF00),
                                                                                ),
                                                                                padding: const EdgeInsets.only(top: 3, bottom: 3, left: 8, right: 8),
                                                                                margin: const EdgeInsets.only(right: 13, left: 17),
                                                                                child: Center(
                                                                                  child: Text(
                                                                                    "${index + 1}",
                                                                                    style: TextStyle(
                                                                                      color: Color(0xFF354152),
                                                                                      fontSize: 12,
                                                                                    ),
                                                                                  ),
                                                                                ),
                                                                              ),
                                                                              Expanded(
                                                                                child: Container(
                                                                                  constraints: BoxConstraints(
                                                                                    minHeight: 48,
                                                                                  ),
                                                                                  padding: EdgeInsets.only(top: 12, bottom: 12, right: objectives.length > 1 ? 8 : 17),
                                                                                  child: TextField(
                                                                                    controller: _objectiveControllers[index],
                                                                                    maxLines: null,
                                                                                    style: TextStyle(
                                                                                      color: Color(0xFF354152),
                                                                                      fontSize: 16,
                                                                                    ),
                                                                                    onChanged: (value) {
                                                                                      _updateObjective(index, value);
                                                                                    },
                                                                                    decoration: InputDecoration(
                                                                                      hintText: "Objective ${index + 1}...",
                                                                                      hintStyle: TextStyle(
                                                                                        color: Color(0xFF99A1AE),
                                                                                        fontSize: 16,
                                                                                      ),
                                                                                      contentPadding: const EdgeInsets.only(top: 0, bottom: 0, left: 0),
                                                                                      isDense: true,
                                                                                      border: InputBorder.none,
                                                                                      focusedBorder: InputBorder.none,
                                                                                      filled: false,
                                                                                    ),
                                                                                  ),
                                                                                ),
                                                                              ),
                                                                              if (objectives.length > 1)
                                                                                GestureDetector(
                                                                                  onTap: () => _removeObjective(index),
                                                                                  child: Container(
                                                                                    padding: const EdgeInsets.all(8),
                                                                                    child: Icon(
                                                                                      Icons.close,
                                                                                      size: 18,
                                                                                      color: Color(0xFF99A1AE),
                                                                                    ),
                                                                                  ),
                                                                                ),
                                                                            ]
                                                                        ),
                                                                      );
                                                                    }).toList(),
                                                                  ),
                                                                ]
                                                            ),
                                                          ),
                                                        ),
                                                        IntrinsicHeight(
                                                          child: Container(
                                                            decoration: BoxDecoration(
                                                              border: Border.all(
                                                                color: Color(0xFFF2F4F6),
                                                                width: 1,
                                                              ),
                                                              borderRadius: BorderRadius.circular(16),
                                                              color: Color(0xFFFFFFFF),
                                                              boxShadow: [
                                                                BoxShadow(
                                                                  color: Color(0x1A000000),
                                                                  blurRadius: 2,
                                                                  offset: Offset(0, 1),
                                                                ),
                                                              ],
                                                            ),
                                                            padding: const EdgeInsets.only(top: 21, bottom: 21, left: 22, right: 22),
                                                            margin: const EdgeInsets.only(bottom: 25),
                                                            width: double.infinity,
                                                            child: Column(
                                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                                children: [
                                                                  IntrinsicHeight(
                                                                    child: Container(
                                                                      margin: const EdgeInsets.only(bottom: 4),
                                                                      width: double.infinity,
                                                                      child: Row(
                                                                          crossAxisAlignment: CrossAxisAlignment.center,
                                                                          children: [
                                                                            Container(
                                                                                margin: const EdgeInsets.only(right: 12),
                                                                                width: 60,
                                                                                height: 60,
                                                                                child: Image.network(
                                                                                  "https://storage.googleapis.com/tagjs-prod.appspot.com/v1/YZcEuTrTTz/yt9loqr4_expires_30_days.png",
                                                                                  fit: BoxFit.fill,
                                                                                )
                                                                            ),
                                                                            Text(
                                                                              "Activities",
                                                                              style: TextStyle(
                                                                                color: Color(0xFF354152),
                                                                                fontSize: 18,
                                                                              ),
                                                                            ),
                                                                            Expanded(
                                                                              child: Container(
                                                                                width: double.infinity,
                                                                                child: SizedBox(),
                                                                              ),
                                                                            ),
                                                                            GestureDetector(
                                                                              onTap: _addActivity,
                                                                              child: Transform.translate(
                                                                                  offset: Offset(0, -5),
                                                                                  child: Container(
                                                                                      width: 50,
                                                                                      height: 50,
                                                                                      child: Image.network(
                                                                                        "https://storage.googleapis.com/tagjs-prod.appspot.com/v1/YZcEuTrTTz/49g3yphd_expires_30_days.png",
                                                                                        fit: BoxFit.fill,
                                                                                      )
                                                                                  )
                                                                              ),
                                                                            ),
                                                                          ]
                                                                      ),
                                                                    ),
                                                                  ),
                                                                  Column(
                                                                    children: activities.asMap().entries.map((entry) {
                                                                      final index = entry.key;
                                                                      return IntrinsicHeight(
                                                                        child: Container(
                                                                          decoration: BoxDecoration(
                                                                            border: Border.all(
                                                                              color: Color(0xFFF2F4F6),
                                                                              width: 1,
                                                                            ),
                                                                            borderRadius: BorderRadius.circular(14),
                                                                            gradient: LinearGradient(
                                                                              begin: Alignment(-1, -1),
                                                                              end: Alignment(-1, 1),
                                                                              colors: [
                                                                                Color(0xFFF8FAFB),
                                                                                Color(0xFFFFFFFF),
                                                                              ],
                                                                            ),
                                                                          ),
                                                                          margin: EdgeInsets.only(
                                                                            top: index == 0 ? 0 : 12,
                                                                            bottom: 25,
                                                                          ),
                                                                          width: double.infinity,
                                                                          child: Column(
                                                                              crossAxisAlignment: CrossAxisAlignment.start,
                                                                              children: [
                                                                                IntrinsicHeight(
                                                                                  child: Container(
                                                                                    margin: const EdgeInsets.only(top: 10, bottom: 10, left: 17, right: 17),
                                                                                    width: double.infinity,
                                                                                    child: Row(
                                                                                        children: [
                                                                                          Container(
                                                                                            width: 24,
                                                                                            height: 24,
                                                                                            decoration: BoxDecoration(
                                                                                              borderRadius: BorderRadius.circular(10),
                                                                                              gradient: LinearGradient(
                                                                                                begin: Alignment(-1, -1),
                                                                                                end: Alignment(-1, 1),
                                                                                                colors: [
                                                                                                  Color(0xFF9AFF00),
                                                                                                  Color(0xFF7CE600),
                                                                                                ],
                                                                                              ),
                                                                                            ),
                                                                                            padding: const EdgeInsets.only(top: 3, bottom: 3, left: 8, right: 8),
                                                                                            margin: const EdgeInsets.only(right: 13),
                                                                                            child: Center(
                                                                                              child: Text(
                                                                                                "${index + 1}",
                                                                                                style: TextStyle(
                                                                                                  color: Color(0xFF1D2838),
                                                                                                  fontSize: 12,
                                                                                                ),
                                                                                              ),
                                                                                            ),
                                                                                          ),
                                                                                          Expanded(
                                                                                            child: IntrinsicHeight(
                                                                                              child: Container(
                                                                                                width: double.infinity,
                                                                                                child: TextField(
                                                                                                  controller: _activityNameControllers[index],
                                                                                                  style: TextStyle(
                                                                                                    color: Color(0xFF354152),
                                                                                                    fontSize: 16,
                                                                                                  ),
                                                                                                  onChanged: (value) {
                                                                                                    _updateActivityName(index, value);
                                                                                                  },
                                                                                                  decoration: InputDecoration(
                                                                                                    hintText: "Activity name",
                                                                                                    hintStyle: TextStyle(
                                                                                                      color: Color(0xFF99A1AE),
                                                                                                      fontSize: 16,
                                                                                                    ),
                                                                                                    isDense: true,
                                                                                                    contentPadding: EdgeInsets.zero,
                                                                                                    border: InputBorder.none,
                                                                                                    focusedBorder: InputBorder.none,
                                                                                                    filled: false,
                                                                                                  ),
                                                                                                ),
                                                                                              ),
                                                                                            ),
                                                                                          ),
                                                                                          if (activities.length > 1)
                                                                                            GestureDetector(
                                                                                              onTap: () => _removeActivity(index),
                                                                                              child: Container(
                                                                                                padding: const EdgeInsets.all(8),
                                                                                                child: Icon(
                                                                                                  Icons.close,
                                                                                                  size: 18,
                                                                                                  color: Color(0xFF99A1AE),
                                                                                                ),
                                                                                              ),
                                                                                            ),
                                                                                        ]
                                                                                    ),
                                                                                  ),
                                                                                ),
                                                                                Container(
                                                                                  color: Color(0x80F9FAFB),
                                                                                  padding: const EdgeInsets.only(top: 12, bottom: 12, left: 16, right: 16),
                                                                                  margin: const EdgeInsets.only(bottom: 1, left: 1, right: 1),
                                                                                  width: double.infinity,
                                                                                  child: Column(
                                                                                      crossAxisAlignment: CrossAxisAlignment.start,
                                                                                      children: [
                                                                                        Container(
                                                                                          margin: const EdgeInsets.only(bottom: 4),
                                                                                          width: double.infinity,
                                                                                          child: Container(
                                                                                            decoration: BoxDecoration(
                                                                                              borderRadius: BorderRadius.circular(14),
                                                                                              color: Color(0xFFF9FAFA),
                                                                                              border: Border.all(
                                                                                                color: Color(0xFFF2F4F6),
                                                                                                width: 1,
                                                                                              ),
                                                                                            ),
                                                                                            child: TextField(
                                                                                              controller: _activityDescriptionControllers[index],
                                                                                              maxLines: null,
                                                                                              textInputAction: TextInputAction.newline,
                                                                                              style: TextStyle(
                                                                                                color: Color(0xFF354152),
                                                                                                fontSize: 16,
                                                                                              ),
                                                                                              onChanged: (value) {
                                                                                                _updateActivityDescription(index, value);
                                                                                              },
                                                                                              decoration: InputDecoration(
                                                                                                hintText: "Activity description...",
                                                                                                hintStyle: TextStyle(
                                                                                                  color: Color(0xFF99A1AE),
                                                                                                  fontSize: 16,
                                                                                                ),
                                                                                                isDense: true,
                                                                                                contentPadding: const EdgeInsets.only(top: 12, bottom: 12, left: 16, right: 16),
                                                                                                border: InputBorder.none,
                                                                                                focusedBorder: InputBorder.none,
                                                                                                filled: false,
                                                                                              ),
                                                                                            ),
                                                                                          ),
                                                                                        ),
                                                                                        Container(
                                                                                          margin: const EdgeInsets.only(top: 10),
                                                                                          width: double.infinity,
                                                                                          child: InkWell(
                                                                                            onTap: () async {
                                                                                              final DateTime? picked = await showDatePicker(
                                                                                                context: context,
                                                                                                initialDate: activities[index].date ?? DateTime.now(),
                                                                                                firstDate: DateTime(2000),
                                                                                                lastDate: DateTime(2100),
                                                                                                builder: (context, child) {
                                                                                                  return Theme(
                                                                                                    data: Theme.of(context).copyWith(
                                                                                                      colorScheme: ColorScheme.light(
                                                                                                        primary: Color(0xFF9AFF00),
                                                                                                        onPrimary: Color(0xFF1D2838),
                                                                                                        onSurface: Color(0xFF354152),
                                                                                                      ),
                                                                                                    ),
                                                                                                    child: child!,
                                                                                                  );
                                                                                                },
                                                                                              );
                                                                                              if (picked != null && picked != activities[index].date) {
                                                                                                _updateActivityDate(index, picked);
                                                                                              }
                                                                                            },
                                                                                            child: Container(
                                                                                              decoration: BoxDecoration(
                                                                                                borderRadius: BorderRadius.circular(14),
                                                                                                color: Color(0xFFF9FAFA),
                                                                                                border: Border.all(
                                                                                                  color: Color(0xFFF2F4F6),
                                                                                                  width: 1,
                                                                                                ),
                                                                                              ),
                                                                                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                                                                              width: double.infinity,
                                                                                              child: Row(
                                                                                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                                                                children: [
                                                                                                  Text(
                                                                                                    activities[index].date != null
                                                                                                        ? DateFormat('MMM dd, yyyy').format(activities[index].date!)
                                                                                                        : "Select date",
                                                                                                    style: TextStyle(
                                                                                                      color: activities[index].date != null ? Color(0xFF354152) : Color(0xFF99A1AE),
                                                                                                      fontSize: 16,
                                                                                                    ),
                                                                                                  ),
                                                                                                  Icon(
                                                                                                    Icons.calendar_today,
                                                                                                    size: 18,
                                                                                                    color: Color(0xFF99A1AE),
                                                                                                  ),
                                                                                                ],
                                                                                              ),
                                                                                            ),
                                                                                          ),
                                                                                        ),
                                                                                      ]
                                                                                  ),
                                                                                ),
                                                                              ]
                                                                          ),
                                                                        ),
                                                                      );
                                                                    }).toList(),
                                                                  ),
                                                                ]
                                                            ),
                                                          ),
                                                        ),
                                                        IntrinsicHeight(
                                                          child: Container(
                                                            decoration: BoxDecoration(
                                                              border: Border.all(
                                                                color: Color(0xFFF2F4F6),
                                                                width: 1,
                                                              ),
                                                              borderRadius: BorderRadius.circular(16),
                                                              color: Color(0xFFFFFFFF),
                                                              boxShadow: [
                                                                BoxShadow(
                                                                  color: Color(0x1A000000),
                                                                  blurRadius: 2,
                                                                  offset: Offset(0, 1),
                                                                ),
                                                              ],
                                                            ),
                                                            padding: const EdgeInsets.only( left: 22, right: 22),
                                                            width: double.infinity,
                                                            child: Column(
                                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                                children: [
                                                                  IntrinsicHeight(
                                                                    child: Container(
                                                                      margin: const EdgeInsets.only( top: 21, bottom: 16),
                                                                      width: double.infinity,
                                                                      child: Row(
                                                                          crossAxisAlignment: CrossAxisAlignment.center,
                                                                          children: [
                                                                            Container(
                                                                                margin: const EdgeInsets.only( right: 12),
                                                                                width: 60,
                                                                                height: 60,
                                                                                child: Image.network(
                                                                                  "https://storage.googleapis.com/tagjs-prod.appspot.com/v1/YZcEuTrTTz/780xnig2_expires_30_days.png",
                                                                                  fit: BoxFit.fill,
                                                                                )
                                                                            ),
                                                                            Text(
                                                                              "Images",
                                                                              style: TextStyle(
                                                                                color: Color(0xFF354152),
                                                                                fontSize: 18,
                                                                              ),
                                                                            ),
                                                                            Expanded(
                                                                              child: Container(
                                                                                width: double.infinity,
                                                                                child: SizedBox(),
                                                                              ),
                                                                            ),
                                                                            GestureDetector(
                                                                              onTap: _pickAndAddImage,
                                                                              child: Transform.translate(
                                                                                  offset: Offset(0, -5),
                                                                                  child: Container(
                                                                                      width: 50,
                                                                                      height: 50,
                                                                                      child: Image.network(
                                                                                        "https://storage.googleapis.com/tagjs-prod.appspot.com/v1/YZcEuTrTTz/c0yjxfsw_expires_30_days.png",
                                                                                        fit: BoxFit.fill,
                                                                                      )
                                                                                  )
                                                                              ),
                                                                            ),
                                                                          ]
                                                                      ),
                                                                    ),
                                                                  ),
                                                                  Container(
                                                                    margin: const EdgeInsets.only(bottom: 37),
                                                                    width: double.infinity,
                                                                    child: uploadedImages.isEmpty
                                                                        ? GestureDetector(
                                                                      onTap: _pickAndAddImage,
                                                                      child: IntrinsicHeight(
                                                                        child: Container(
                                                                          decoration: BoxDecoration(
                                                                            border: Border.all(
                                                                              color: Color(0xFFD0D5DB),
                                                                              width: 1,
                                                                            ),
                                                                            borderRadius: BorderRadius.circular(14),
                                                                          ),
                                                                          padding: const EdgeInsets.symmetric(vertical: 33),
                                                                          width: double.infinity,
                                                                          child: Column(
                                                                              children: [
                                                                                Container(
                                                                                    decoration: BoxDecoration(
                                                                                      borderRadius: BorderRadius.circular(14),
                                                                                    ),
                                                                                    margin: const EdgeInsets.only( bottom: 12),
                                                                                    width: 60,
                                                                                    height: 60,
                                                                                    child: ClipRRect(
                                                                                        borderRadius: BorderRadius.circular(14),
                                                                                        child: Image.network(
                                                                                          "https://storage.googleapis.com/tagjs-prod.appspot.com/v1/YZcEuTrTTz/einaex6n_expires_30_days.png",
                                                                                          fit: BoxFit.fill,
                                                                                        )
                                                                                    )
                                                                                ),
                                                                                IntrinsicWidth(
                                                                                  child: IntrinsicHeight(
                                                                                    child: Container(
                                                                                      margin: const EdgeInsets.only( bottom: 7),
                                                                                      child: Column(
                                                                                          crossAxisAlignment: CrossAxisAlignment.start,
                                                                                          children: [
                                                                                            Text(
                                                                                              "Upload Images",
                                                                                              style: TextStyle(
                                                                                                color: Color(0xFF495565),
                                                                                                fontSize: 14,
                                                                                              ),
                                                                                            ),
                                                                                          ]
                                                                                      ),
                                                                                    ),
                                                                                  ),
                                                                                ),
                                                                                IntrinsicWidth(
                                                                                  child: IntrinsicHeight(
                                                                                    child: Column(
                                                                                        crossAxisAlignment: CrossAxisAlignment.start,
                                                                                        children: [
                                                                                          Text(
                                                                                            "PNG, JPG up to 10MB",
                                                                                            style: TextStyle(
                                                                                              color: Color(0xFF99A1AE),
                                                                                              fontSize: 12,
                                                                                            ),
                                                                                          ),
                                                                                        ]
                                                                                    ),
                                                                                  ),
                                                                                ),
                                                                              ]
                                                                          ),
                                                                        ),
                                                                      ),
                                                                    )
                                                                        : Wrap(
                                                                      spacing: 12,
                                                                      runSpacing: 12,
                                                                      children: uploadedImages.asMap().entries.map((entry) {
                                                                        final index = entry.key;
                                                                        final imagePath = entry.value;
                                                                        return Container(
                                                                          width: 100,
                                                                          height: 100,
                                                                          decoration: BoxDecoration(
                                                                            borderRadius: BorderRadius.circular(14),
                                                                            border: Border.all(
                                                                              color: Color(0xFFD0D5DB),
                                                                              width: 1,
                                                                            ),
                                                                          ),
                                                                          child: Stack(
                                                                            children: [
                                                                              ClipRRect(
                                                                                borderRadius: BorderRadius.circular(14),
                                                                                child: Image.file(
                                                                                  File(imagePath),
                                                                                  width: 100,
                                                                                  height: 100,
                                                                                  fit: BoxFit.cover,
                                                                                ),
                                                                              ),
                                                                              Positioned(
                                                                                top: 4,
                                                                                right: 4,
                                                                                child: GestureDetector(
                                                                                  onTap: () => _removeImage(index),
                                                                                  child: Container(
                                                                                    decoration: BoxDecoration(
                                                                                      color: Colors.black.withOpacity(0.6),
                                                                                      shape: BoxShape.circle,
                                                                                    ),
                                                                                    padding: const EdgeInsets.all(4),
                                                                                    child: Icon(
                                                                                      Icons.close,
                                                                                      size: 16,
                                                                                      color: Colors.white,
                                                                                    ),
                                                                                  ),
                                                                                ),
                                                                              ),
                                                                            ],
                                                                          ),
                                                                        );
                                                                      }).toList(),
                                                                    ),
                                                                  ),
                                                                ]
                                                            ),
                                                          ),
                                                        ),
                                                      ]
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ]
                                      ),
                                    ),
                                  ),
                                  IntrinsicHeight(
                                    child: Container(
                                      margin: const EdgeInsets.symmetric(horizontal: 4),
                                      width: double.infinity,
                                      child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            IntrinsicHeight(
                                              child: Container(
                                                decoration: BoxDecoration(
                                                  color: Color(0xCCFFFFFF),
                                                  boxShadow: [
                                                    BoxShadow(
                                                      color: Color(0x40000000),
                                                      blurRadius: 50,
                                                      offset: Offset(0, 25),
                                                    ),
                                                  ],
                                                ),
                                                padding: const EdgeInsets.only( top: 20, bottom: 20, left: 19, right: 19),
                                                margin: const EdgeInsets.only( top: 44),
                                                width: double.infinity,
                                                child: Row(
                                                    crossAxisAlignment: CrossAxisAlignment.start,
                                                    children: [
                                                      Expanded(
                                                        child: InkWell(
                                                          onTap: () { print('Pressed'); },
                                                          child: IntrinsicHeight(
                                                            child: Container(
                                                              decoration: BoxDecoration(
                                                                border: Border.all(
                                                                  color: Color(0xFFE5E7EB),
                                                                  width: 1,
                                                                ),
                                                                borderRadius: BorderRadius.circular(14),
                                                                color: Color(0xFFFFFFFF),
                                                                boxShadow: [
                                                                  BoxShadow(
                                                                    color: Color(0x1A000000),
                                                                    blurRadius: 2,
                                                                    offset: Offset(0, 1),
                                                                  ),
                                                                ],
                                                              ),
                                                              padding: const EdgeInsets.symmetric(vertical: 14),
                                                              margin: const EdgeInsets.only( right: 13),
                                                              width: double.infinity,
                                                              child: Column(
                                                                  children: [
                                                                    Text(
                                                                      "Save Draft",
                                                                      style: TextStyle(
                                                                        color: Color(0xFF1D2838),
                                                                        fontSize: 14,
                                                                      ),
                                                                    ),
                                                                  ]
                                                              ),
                                                            ),
                                                          ),
                                                        ),
                                                      ),
                                                      Expanded(
                                                        child: InkWell(
                                                          onTap: () { print('Pressed'); },
                                                          child: IntrinsicHeight(
                                                            child: Container(
                                                              decoration: BoxDecoration(
                                                                borderRadius: BorderRadius.circular(14),
                                                                boxShadow: [
                                                                  BoxShadow(
                                                                    color: Color(0x3399FF00),
                                                                    blurRadius: 4,
                                                                    offset: Offset(0, 2),
                                                                  ),
                                                                ],
                                                                gradient: LinearGradient(
                                                                  begin: Alignment(-1, -1),
                                                                  end: Alignment(-1, 1),
                                                                  colors: [
                                                                    Color(0xFF9AFF00),
                                                                    Color(0xFF7CE600),
                                                                  ],
                                                                ),
                                                              ),
                                                              padding: const EdgeInsets.symmetric(vertical: 14),
                                                              width: double.infinity,
                                                              child: Column(
                                                                  children: [
                                                                    Text(
                                                                      "Download Report",
                                                                      style: TextStyle(
                                                                        color: Color(0xFF1D2838),
                                                                        fontSize: 14,
                                                                      ),
                                                                    ),
                                                                  ]
                                                              ),
                                                            ),
                                                          ),
                                                        ),
                                                      ),
                                                    ]
                                                ),
                                              ),
                                            ),
                                          ]
                                      ),
                                    ),
                                  ),
                                ]
                            ),
                          ),
                        ),
                      ],
                    )
                ),
              ),
            ),
          ),
        ],
      ),
    ),
    ),
    Positioned(
    bottom: _fabPosition.dy,
    right: _fabPosition.dx,
    width: 166,
    height: 166,
    child: Container(
    width: 166,
    height: 166,
    child: Image.network(
    "https://storage.googleapis.com/tagjs-prod.appspot.com/v1/YZcEuTrTTz/ochu7btx_expires_30_days.png",
    fit: BoxFit.fill,
    )
    ),
    ),
    ],
    ),
    );
  }
}
