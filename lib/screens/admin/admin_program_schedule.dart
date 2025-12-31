import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shimmer/shimmer.dart';
import 'package:intl/intl.dart';
import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';

// Localization Imports - Keep your existing imports
import '../common/change_language_screen.dart';
import '../../services/language_service.dart';

// --- Constants ---
const Color primaryGreen = Color(0xFF67E83D);
const Color kDarkBlue = Color(0xFF1E1E2C);

/// Service class to handle all Firestore Database operations for Programs.
class ProgramFirestoreService {
  final CollectionReference _programsCollection =
      FirebaseFirestore.instance.collection('programs');

  Future<void> addProgram(Map<String, dynamic> data) async {
    await _programsCollection.add(data);
  }

  Stream<QuerySnapshot> getPrograms() {
    return _programsCollection.orderBy('date', descending: false).snapshots();
  }

  Future<void> updateProgram(String id, Map<String, dynamic> data) async {
    await _programsCollection.doc(id).update(data);
  }

  Future<void> deleteProgram(String id) async {
    await _programsCollection.doc(id).delete();
  }

  Future<void> markAsCompleted(String id) async {
    await _programsCollection.doc(id).update({
      'status': 'Completed',
      'isActive': false,
    });
  }
}

// =========================================================
// 1. MAIN SCREEN: Program Schedule List
// =========================================================
class ProgramSchedule extends StatefulWidget {
  final bool enableBackButton;

  const ProgramSchedule({
    super.key,
    this.enableBackButton = true,
  });

  @override
  State<ProgramSchedule> createState() => _ProgramScheduleState();
}

class _ProgramScheduleState extends State<ProgramSchedule> {
  final ProgramFirestoreService _firestoreService = ProgramFirestoreService();

  String _activeFilter = 'All';
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() => _searchQuery = _searchController.text.toLowerCase());
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // --- Logic Helpers ---

  void _showSnackbar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: GoogleFonts.poppins(color: Colors.white)),
        backgroundColor: isError ? Colors.redAccent : kDarkBlue,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  void _handleAddOrUpdate(Map<String, dynamic> programData, String? docId) async {
    try {
      if (docId != null) {
        await _firestoreService.updateProgram(docId, programData);
        _showSnackbar("Schedule updated successfully");
      } else {
        await _firestoreService.addProgram(programData);
        _showSnackbar("New schedule created");
      }
    } catch (e) {
      _showSnackbar("Error saving schedule: $e", isError: true);
    }
  }

  void _confirmDelete(String id) {
    showDialog(
      context: context,
      builder: (BuildContext ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text("Delete Schedule?", style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
          content: Text("Are you sure you want to remove this program? This cannot be undone.",
              style: GoogleFonts.poppins(fontSize: 14)),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text("Cancel", style: GoogleFonts.poppins(color: Colors.grey)),
            ),
            TextButton(
              onPressed: () {
                _firestoreService.deleteProgram(id);
                Navigator.of(ctx).pop();
                _showSnackbar("Schedule deleted");
              },
              child: Text("Delete", style: GoogleFonts.poppins(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }

  void _markAsCompleted(String id) {
    _firestoreService.markAsCompleted(id);
    _showSnackbar("Marked as completed");
  }

  /// Opens the Bottom Sheet (Now with Top Nav Bar)
  void _showProgramSheet({Map<String, dynamic>? existingData, String? docId}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent, // Transparent to show rounded corners
      builder: (context) {
        return ValueListenableBuilder<Language>(
          valueListenable: languageNotifier,
          builder: (context, language, child) {
            String t(String key) => AppLocalizations.t(key, language.languageCode);
            return _CreateProgramSheet(
              existingData: existingData,
              docId: docId,
              onSubmit: (data) => _handleAddOrUpdate(data, docId),
              t: t,
            );
          },
        );
      },
    );
  }

  // --- UI Builders ---

  Widget _buildFilterButton(String text) {
    final bool isActive = _activeFilter == text;
    return GestureDetector(
      onTap: () => setState(() => _activeFilter = text),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        margin: const EdgeInsets.only(right: 10),
        decoration: BoxDecoration(
          color: isActive ? primaryGreen : Colors.white,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: isActive ? primaryGreen : Colors.grey.shade300),
          boxShadow: isActive
              ? [BoxShadow(color: primaryGreen.withOpacity(0.4), blurRadius: 8, offset: const Offset(0, 4))]
              : [],
        ),
        child: Text(
          text,
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
            color: isActive ? kDarkBlue : Colors.grey.shade600,
          ),
        ),
      ),
    );
  }

  Widget _buildShimmerLoading() {
    return ListView.builder(
      itemCount: 5,
      padding: const EdgeInsets.all(16),
      itemBuilder: (context, index) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 16.0),
          child: Shimmer.fromColors(
            baseColor: Colors.grey[300]!,
            highlightColor: Colors.grey[100]!,
            child: Container(
              height: 120,
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15)),
            ),
          ),
        );
      },
    );
  }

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
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            automaticallyImplyLeading: false,
            centerTitle: true,
            leading: widget.enableBackButton
                ? IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new, size: 20, color: kDarkBlue),
                    onPressed: () => Navigator.pop(context),
                  )
                : null,
            title: Text(
              t('program_schedule') == 'program_schedule' ? 'Program Scheduling' : t('program_schedule'),
              style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 18, color: kDarkBlue),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 16.0),
                child: GestureDetector(
                  onTap: () => _showProgramSheet(),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                        color: primaryGreen,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(color: primaryGreen.withOpacity(0.5), blurRadius: 10, offset: const Offset(0, 2))
                        ]),
                    child: const Icon(Icons.add, color: kDarkBlue, size: 24),
                  ),
                ),
              ),
            ],
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: TextField(
                  controller: _searchController,
                  style: GoogleFonts.poppins(fontSize: 14),
                  decoration: InputDecoration(
                    hintText: t('search_programs') == 'search_programs' ? 'Search programs...' : t('search_programs'),
                    hintStyle: GoogleFonts.poppins(color: Colors.grey.shade500),
                    prefixIcon: const Icon(Icons.search, color: Colors.grey),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
                    filled: true,
                    fillColor: Colors.grey.shade100,
                    contentPadding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),

              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Row(
                  children: [
                    _buildFilterButton('All'),
                    _buildFilterButton('Upcoming'),
                    _buildFilterButton('Completed'),
                  ],
                ),
              ),
              const SizedBox(height: 10),

              Expanded(
                child: StreamBuilder<QuerySnapshot>(
                  stream: _firestoreService.getPrograms(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return _buildShimmerLoading();
                    }
                    if (snapshot.hasError) {
                      return Center(child: Text("Error loading data", style: GoogleFonts.poppins(color: Colors.red)));
                    }

                    final docs = snapshot.data?.docs ?? [];
                    final filteredPrograms = docs.where((doc) {
                      final data = doc.data() as Map<String, dynamic>;
                      if (_activeFilter != 'All' && data['status'] != _activeFilter) return false;
                      if (_searchQuery.isNotEmpty) {
                        final title = (data['title'] ?? '').toString().toLowerCase();
                        final desc = (data['description'] ?? '').toString().toLowerCase();
                        return title.contains(_searchQuery) || desc.contains(_searchQuery);
                      }
                      return true;
                    }).toList();

                    if (filteredPrograms.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.event_busy, size: 60, color: Colors.grey[300]),
                            const SizedBox(height: 16),
                            Text(
                              t('no_programs') == 'no_programs' ? "No programs found" : t('no_programs'),
                              style: GoogleFonts.poppins(color: Colors.grey[500], fontSize: 15),
                            ),
                          ],
                        ),
                      );
                    }

                    return ListView.builder(
                      itemCount: filteredPrograms.length,
                      padding: const EdgeInsets.only(top: 10, bottom: 40),
                      itemBuilder: (context, index) {
                        final doc = filteredPrograms[index];
                        final data = doc.data() as Map<String, dynamic>;
                        final String docId = doc.id;

                        return _ProgramCard(
                          program: data,
                          onDelete: () => _confirmDelete(docId),
                          onStatusChange: () => _markAsCompleted(docId),
                          onEdit: () => _showProgramSheet(existingData: data, docId: docId),
                          t: t,
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// =========================================================
// 2. CREATE / EDIT MODAL SHEET (MODERNIZED)
// =========================================================
class _CreateProgramSheet extends StatefulWidget {
  final Function(Map<String, dynamic>) onSubmit;
  final Map<String, dynamic>? existingData;
  final String? docId;
  final Function(String) t;

  const _CreateProgramSheet({
    required this.onSubmit,
    this.existingData,
    this.docId,
    required this.t,
  });

  @override
  State<_CreateProgramSheet> createState() => __CreateProgramSheetState();
}

class __CreateProgramSheetState extends State<_CreateProgramSheet> {
  late TextEditingController _titleController;
  late TextEditingController _dateController;
  late TextEditingController _timeController;
  late TextEditingController _descController;
  
  String _selectedStatus = 'Upcoming';
  String _isoDateForDb = '';

  @override
  void initState() {
    super.initState();
    final data = widget.existingData;
    final now = DateTime.now();

    _titleController = TextEditingController(text: data?['title'] ?? '');
    
    if (data != null && data['date'] != null) {
      _isoDateForDb = data['date'];
      try {
        DateTime parsedDate = DateFormat('yyyy-MM-dd').parse(_isoDateForDb);
        _dateController = TextEditingController(text: DateFormat('dd/MM/yyyy').format(parsedDate));
      } catch (e) {
        _dateController = TextEditingController(text: _isoDateForDb);
      }
    } else {
      _isoDateForDb = DateFormat('yyyy-MM-dd').format(now);
      _dateController = TextEditingController(text: DateFormat('dd/MM/yyyy').format(now));
    }

    _timeController = TextEditingController(
        text: data?['time'] ?? DateFormat('hh:mm a').format(now));
    _descController = TextEditingController(text: data?['description'] ?? '');
    
    if (data != null) _selectedStatus = data['status'];
  }

  Future<void> _pickDate() async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            primaryColor: primaryGreen,
            colorScheme: const ColorScheme.light(primary: kDarkBlue, onPrimary: Colors.white),
          ),
          child: child!,
        );
      },
    );

    if (pickedDate != null) {
      setState(() {
        _isoDateForDb = DateFormat('yyyy-MM-dd').format(pickedDate);
        _dateController.text = DateFormat('dd/MM/yyyy').format(pickedDate);
      });
    }
  }

  Future<void> _pickTime() async {
    TimeOfDay? pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: const ColorScheme.light(primary: kDarkBlue, onPrimary: Colors.white, onSurface: kDarkBlue),
          ),
          child: child!,
        );
      },
    );

    if (pickedTime != null) {
      final now = DateTime.now();
      final dt = DateTime(now.year, now.month, now.day, pickedTime.hour, pickedTime.minute);
      setState(() {
        _timeController.text = DateFormat('hh:mm a').format(dt);
      });
    }
  }

  void _submit() {
    if (_titleController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Please enter a Program Name", style: GoogleFonts.poppins()), backgroundColor: Colors.redAccent)
      );
      return;
    }

    final newProgram = {
      "title": _titleController.text,
      "type": "Event",
      "status": _selectedStatus,
      "date": _isoDateForDb,
      "time": _timeController.text,
      "description": _descController.text,
      "isActive": _selectedStatus == 'Upcoming',
    };

    widget.onSubmit(newProgram);
    Navigator.pop(context);
  }
  
  Widget _buildStatusButton(String status) {
    bool isSelected = _selectedStatus == status;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedStatus = status),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? primaryGreen : Colors.grey[100],
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: isSelected ? primaryGreen : Colors.transparent),
          ),
          child: Text(
            status,
            style: GoogleFonts.poppins(
              fontSize: 14, fontWeight: FontWeight.w600,
              color: isSelected ? kDarkBlue : Colors.grey[600]
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required String label, 
    required String hint, 
    IconData? icon, 
    required TextEditingController controller, 
    int lines = 1,
    bool readOnly = false,
    VoidCallback? onTap
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 14, color: kDarkBlue)),
          const SizedBox(height: 8),
          TextField(
            controller: controller,
            maxLines: lines,
            readOnly: readOnly,
            onTap: onTap,
            style: GoogleFonts.poppins(fontSize: 14),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: GoogleFonts.poppins(color: Colors.grey[400]),
              suffixIcon: icon != null ? Icon(icon, color: Colors.grey) : null,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              filled: true,
              fillColor: Colors.grey[50],
              contentPadding: const EdgeInsets.all(16),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.t;
    // Calculate height to fill up to 85% of screen or wrapping content
    
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      // Clip to ensure content doesn't bleed out of rounded corners
      clipBehavior: Clip.hardEdge, 
      height: MediaQuery.of(context).size.height * 0.85, // Use 85% of screen height for a "Page" feel
      child: Column(
        children: [
          
          // --- NEW: TOP NAV BAR ---
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4, offset: const Offset(0, 2))
              ]
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Cancel Button
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: Size.zero, tapTargetSize: MaterialTapTargetSize.shrinkWrap),
                  child: Text(
                    "Cancel",
                    style: GoogleFonts.poppins(fontSize: 16, color: Colors.grey[600]),
                  ),
                ),
                
                // Title
                Text(
                  widget.existingData != null 
                    ? (t('edit_schedule') == 'edit_schedule' ? 'Edit Details' : t('edit_schedule')) 
                    : (t('new_schedule') == 'new_schedule' ? 'New Schedule' : t('new_schedule')),
                  style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600, color: kDarkBlue),
                ),

                // Save Button (Top Right Action)
                TextButton(
                  onPressed: _submit,
                  style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: Size.zero, tapTargetSize: MaterialTapTargetSize.shrinkWrap),
                  child: Text(
                    "Save",
                    style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold, color: kDarkBlue), // Changed to kDarkBlue for better visibility or use primaryGreen
                  ),
                ),
              ],
            ),
          ),

          // --- FORM BODY (Scrollable) ---
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildTextField(
                    label: t('title') == 'title' ? 'Program Name' : t('title'), 
                    hint: 'e.g., Annual General Meeting', 
                    controller: _titleController
                  ),
                  
                  Row(
                    children: [
                      Expanded(
                        child: _buildTextField(
                          label: t('date') == 'date' ? 'Date' : t('date'), 
                          hint: 'dd/mm/yyyy', 
                          icon: Icons.calendar_today_rounded, 
                          controller: _dateController,
                          readOnly: true, 
                          onTap: _pickDate, 
                        )
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _buildTextField(
                          label: t('time') == 'time' ? 'Start Time' : t('time'), 
                          hint: '00:00 AM', 
                          icon: Icons.access_time_rounded,
                          controller: _timeController,
                          readOnly: true, 
                          onTap: _pickTime, 
                        )
                      ),
                    ],
                  ),
                  
                  _buildTextField(
                    label: t('description') == 'description' ? 'Agenda / Notes' : t('description'), 
                    hint: 'Enter key topics or location details...', 
                    controller: _descController, 
                    lines: 4
                  ),

                  Text(t('status') == 'status' ? 'Current Status' : t('status'), style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 14, color: kDarkBlue)),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      _buildStatusButton('Upcoming'),
                      const SizedBox(width: 16),
                      _buildStatusButton('Completed'),
                    ],
                  ),
                  
                  // Optional: Extra bottom padding so the button isn't stuck to the edge of the keyboard
                  SizedBox(height: MediaQuery.of(context).viewInsets.bottom + 40),
                ],
              ),
            ),
          ),

          // --- OPTIONAL: BOTTOM BUTTON (Redundant with Top Save, but nice for reachability) ---
          Container(
            padding: EdgeInsets.only(left: 24, right: 24, bottom: MediaQuery.of(context).padding.bottom + 16, top: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: Colors.grey.shade100)),
            ),
            child: SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: kDarkBlue,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  elevation: 0,
                ),
                child: Text(
                  widget.existingData != null 
                    ? (t('update') == 'update' ? 'Save Changes' : t('update')) 
                    : (t('create') == 'create' ? 'Create Schedule' : t('create')),
                  style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// =========================================================
// 3. INDIVIDUAL CARD (Kept same as before)
// =========================================================
class _ProgramCard extends StatefulWidget {
  final Map<String, dynamic> program;
  final VoidCallback onDelete;
  final VoidCallback onStatusChange;
  final VoidCallback onEdit;
  final Function(String) t;

  const _ProgramCard({
    required this.program,
    required this.onDelete,
    required this.onStatusChange,
    required this.onEdit,
    required this.t,
  });

  @override
  State<_ProgramCard> createState() => _ProgramCardState();
}

class _ProgramCardState extends State<_ProgramCard> {
  bool _isExpanded = false;

  String _formatDate(String isoDate) {
    try {
      DateTime date = DateFormat('yyyy-MM-dd').parse(isoDate);
      return DateFormat('dd/MM/yyyy').format(date);
    } catch (e) {
      return isoDate;
    }
  }

  @override
  Widget build(BuildContext context) {
    final statusText = widget.program['status'];
    final isUpcoming = statusText == 'Upcoming';
    final badgeColor = isUpcoming ? const Color(0xFFFFF4E5) : const Color(0xFFE8F5E9);
    final badgeText = isUpcoming ? const Color(0xFFFF9800) : const Color(0xFF4CAF50);
    final t = widget.t;
    final String displayDate = _formatDate(widget.program['date'] ?? '');

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      margin: const EdgeInsets.only(bottom: 16, left: 16, right: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade100),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.08),
            blurRadius: 15,
            offset: const Offset(0, 5),
          )
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => setState(() => _isExpanded = !_isExpanded),
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.grey[50],
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(Icons.calendar_month_outlined, color: kDarkBlue, size: 22),
                    ),
                    const SizedBox(width: 15),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.program['title'],
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold, color: kDarkBlue),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '$displayDate • ${widget.program['time']}',
                            style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[500], fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(color: badgeColor, borderRadius: BorderRadius.circular(8)),
                      child: Text(statusText, style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.bold, color: badgeText)),
                    ),
                  ],
                ),
                if (_isExpanded)
                  Padding(
                    padding: const EdgeInsets.only(top: 20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Divider(color: Colors.grey.shade100, thickness: 1),
                        const SizedBox(height: 10),
                        Text(t('description') == 'description' ? "Agenda / Notes" : t('description'), 
                          style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.grey)),
                        const SizedBox(height: 5),
                        Text(
                          widget.program['description'],
                          style: GoogleFonts.poppins(fontSize: 14, color: kDarkBlue, height: 1.5),
                        ),
                        const SizedBox(height: 20),
                        Row(
                          children: [
                            if(isUpcoming)
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: widget.onStatusChange,
                                  style: OutlinedButton.styleFrom(
                                    side: const BorderSide(color: primaryGreen),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                    padding: const EdgeInsets.symmetric(vertical: 12)
                                  ),
                                  child: Text(t('complete') == 'complete' ? "Mark Complete" : t('complete'), 
                                    style: GoogleFonts.poppins(fontWeight: FontWeight.w600, color: Colors.green[700])),
                                ),
                              ),
                            if(isUpcoming) const SizedBox(width: 10),
                            Expanded(
                              child: ElevatedButton(
                                onPressed: widget.onEdit,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: kDarkBlue,
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                  padding: const EdgeInsets.symmetric(vertical: 12)
                                ),
                                child: Text(t('edit') == 'edit' ? "Edit Details" : t('edit'), 
                                  style: GoogleFonts.poppins(fontWeight: FontWeight.w600, color: Colors.white)),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Container(
                              decoration: BoxDecoration(color: Colors.red[50], borderRadius: BorderRadius.circular(10)),
                              child: IconButton(
                                onPressed: widget.onDelete,
                                icon: const Icon(Icons.delete_outline_rounded, color: Colors.red),
                              ),
                            )
                          ],
                        )
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}