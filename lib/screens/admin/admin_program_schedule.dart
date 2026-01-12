import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shimmer/shimmer.dart';
import 'package:intl/intl.dart';
import 'dart:async';

// --- ADDED IMPORTS FOR LOCALIZATION ---
import '../common/change_language_screen.dart';
import '../../services/language_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../services/notification_service.dart';

const Color primaryGreen = Color(0xFF67E83D);
const Color kDarkBlue = Color(0xFF1E1E2C);

class ProgramFirestoreService {
  // Reference to the 'programs' collection in Firestore
  final CollectionReference _programsCollection = FirebaseFirestore.instance
      .collection('programs');

  // 1. CREATE
  Future<void> addProgram(Map<String, dynamic> data) async {
    // Parse the date to DateTime (handle both string and Timestamp)
    DateTime programDate;
    if (data['date'] is Timestamp) {
      programDate = (data['date'] as Timestamp).toDate();
    } else if (data['date'] is String) {
      try {
        programDate = DateTime.parse(data['date']);
      } catch (e) {
        programDate = DateTime.now();
      }
    } else {
      programDate = DateTime.now();
    }

    // Store as Timestamp for Firestore
    data['date'] = Timestamp.fromDate(programDate);

    final docRef = await _programsCollection.add(data);

    // Create notification for new program
    try {
      await NotificationService.notifyNewProgram(
        programId: docRef.id,
        programName: data['title'] ?? 'New Program',
        programDate: programDate,
        location: data['description'] ?? 'See program details',
      );
    } catch (e) {
      print('Failed to create program notification: $e');
    }
  }

  // 2. READ (Stream)
  Stream<QuerySnapshot> getPrograms() {
    // Orders by date so the list is always sorted (newest first)
    return _programsCollection.orderBy('date', descending: true).snapshots();
  }

  // 3. UPDATE
  Future<void> updateProgram(String id, Map<String, dynamic> data) async {
    // Parse the date to DateTime (handle both string and Timestamp)
    if (data.containsKey('date')) {
      DateTime programDate;
      if (data['date'] is Timestamp) {
        programDate = (data['date'] as Timestamp).toDate();
      } else if (data['date'] is String) {
        try {
          programDate = DateTime.parse(data['date']);
        } catch (e) {
          programDate = DateTime.now();
        }
      } else {
        programDate = DateTime.now();
      }

      // Store as Timestamp for Firestore
      data['date'] = Timestamp.fromDate(programDate);
    }

    await _programsCollection.doc(id).update(data);
  }

  // 4. DELETE
  Future<void> deleteProgram(String id) async {
    await _programsCollection.doc(id).delete();
  }

  // 5. UPDATE STATUS (Specific Helper)
  Future<void> markAsCompleted(String id) async {
    await _programsCollection.doc(id).update({
      'status': 'Completed',
      'isActive': false,
    });
  }
}

// ---------------------------------------------------------
// 1. MAIN SCREEN
// ---------------------------------------------------------
class ProgramSchedule extends StatefulWidget {
  // --- ADDED FLAG FOR TAB COMPATIBILITY ---
  final bool enableBackButton;
  final String? autoOpenProgramId;

  const ProgramSchedule({
    super.key,
    this.enableBackButton = true, // Defaults to true (show back button)
    this.autoOpenProgramId,
  });

  @override
  State<ProgramSchedule> createState() => _ProgramScheduleState();
}

class _ProgramScheduleState extends State<ProgramSchedule> {
  // Instance of the service we created above
  final ProgramFirestoreService _firestoreService = ProgramFirestoreService();

  String _activeFilter = 'All';
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  // Pagination State
  int _currentPage = 1;
  final int _itemsPerPage = 6;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.toLowerCase();
        _currentPage = 1;
      });
    });

    // Auto-open program edit sheet if programId is provided
    if (widget.autoOpenProgramId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (mounted) {
          await _autoOpenProgramSheet(widget.autoOpenProgramId!);
        }
      });
    }
  }

  Future<void> _autoOpenProgramSheet(String programId) async {
    try {
      // Fetch the program data from Firestore
      final programDoc = await FirebaseFirestore.instance
          .collection('programs')
          .doc(programId)
          .get();

      if (programDoc.exists && mounted) {
        final programData = programDoc.data();
        if (programData != null) {
          _showProgramSheet(existingData: programData, docId: programId);
        }
      }
    } catch (e) {
      print('Error auto-opening program: $e');
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // --- FIRESTORE LOGIC HANDLERS ---

  void _handleAddOrUpdate(
    Map<String, dynamic> programData,
    String? docId,
  ) async {
    if (docId != null) {
      // It's an update
      await _firestoreService.updateProgram(docId, programData);
    } else {
      // It's a new entry
      await _firestoreService.addProgram(programData);
    }
  }

  void _deleteProgram(String id) {
    _firestoreService.deleteProgram(id);
  }

  void _markAsCompleted(String id) {
    _firestoreService.markAsCompleted(id);
  }

  void _showProgramSheet({Map<String, dynamic>? existingData, String? docId}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return ValueListenableBuilder<Language>(
          valueListenable: languageNotifier,
          builder: (context, language, child) {
            String t(String key) =>
                AppLocalizations.t(key, language.languageCode);
            return _CreateProgramSheet(
              existingData: existingData,
              docId: docId, // Pass the Firestore ID if editing
              onSubmit: (data) => _handleAddOrUpdate(data, docId),
              t: t,
            );
          },
        );
      },
    );
  }

  // --- UI COMPONENTS ---
  Widget _buildFilterButton(String text) {
    final bool isActive = _activeFilter == text;
    return GestureDetector(
      onTap: () => setState(() {
        _activeFilter = text;
        _currentPage = 1;
      }),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        margin: const EdgeInsets.only(right: 10),
        decoration: BoxDecoration(
          color: isActive ? primaryGreen : Colors.white,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(
            color: isActive ? primaryGreen : Colors.grey.shade300,
          ),
          boxShadow: isActive
              ? [
                  BoxShadow(
                    color: primaryGreen.withOpacity(0.4),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ]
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
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
              ),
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
                    icon: const Icon(
                      Icons.arrow_back_ios_new,
                      size: 20,
                      color: kDarkBlue,
                    ),
                    onPressed: () => Navigator.pop(context),
                  )
                : null,
            title: Text(
              t('program_schedule') == 'program_schedule'
                  ? 'Program Scheduling'
                  : t('program_schedule'),
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.bold,
                fontSize: 18,
                color: kDarkBlue,
              ),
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
                        BoxShadow(
                          color: primaryGreen.withOpacity(0.5),
                          blurRadius: 10,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: const Icon(Icons.add, color: kDarkBlue, size: 24),
                  ),
                ),
              ),
            ],
          ),
          body: Column(
            children: [
              // SEARCH BAR
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: TextField(
                  controller: _searchController,
                  style: GoogleFonts.poppins(fontSize: 14),
                  decoration: InputDecoration(
                    hintText: t('search_programs') == 'search_programs'
                        ? 'Search programs...'
                        : t('search_programs'),
                    hintStyle: GoogleFonts.poppins(color: Colors.grey.shade500),
                    prefixIcon: const Icon(Icons.search, color: Colors.grey),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: BorderSide.none,
                    ),
                    filled: true,
                    fillColor: Colors.grey.shade100,
                    contentPadding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),

              // FILTER BUTTONS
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

              // STREAM BUILDER REPLACES LISTVIEW
              Expanded(
                child: StreamBuilder<QuerySnapshot>(
                  stream: _firestoreService.getPrograms(),
                  builder: (context, snapshot) {
                    // 1. Handling Loading State
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return _buildShimmerLoading();
                    }

                    // 2. Handling Error
                    if (snapshot.hasError) {
                      return Center(
                        child: Text(
                          "Error loading data",
                          style: GoogleFonts.poppins(color: Colors.red),
                        ),
                      );
                    }

                    // 3. Handling Data
                    if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                      return Center(
                        child: Text(
                          t('no_programs') == 'no_programs'
                              ? "No programs found"
                              : t('no_programs'),
                          style: GoogleFonts.poppins(color: Colors.grey),
                        ),
                      );
                    }

                    final docs = snapshot.data!.docs;

                    // 4. Client-side Filtering
                    final filteredPrograms = docs.where((doc) {
                      final data = doc.data() as Map<String, dynamic>;

                      // Filter by Status Tag
                      if (_activeFilter != 'All' &&
                          data['status'] != _activeFilter)
                        return false;

                      // Filter by Search Query
                      if (_searchQuery.isNotEmpty) {
                        final title = (data['title'] ?? '')
                            .toString()
                            .toLowerCase();
                        final desc = (data['description'] ?? '')
                            .toString()
                            .toLowerCase();
                        return title.contains(_searchQuery) ||
                            desc.contains(_searchQuery);
                      }
                      return true;
                    }).toList();

                    if (filteredPrograms.isEmpty) {
                      return Center(
                        child: Text(
                          "No matches found",
                          style: GoogleFonts.poppins(color: Colors.grey),
                        ),
                      );
                    }

                    // Pagination logic
                    final totalPages = (filteredPrograms.length / _itemsPerPage)
                        .ceil();
                    final startIndex = (_currentPage - 1) * _itemsPerPage;
                    final endIndex = (startIndex + _itemsPerPage).clamp(
                      0,
                      filteredPrograms.length,
                    );
                    final paginatedPrograms = filteredPrograms.sublist(
                      startIndex,
                      endIndex,
                    );

                    return Column(
                      children: [
                        Expanded(
                          child: ListView.builder(
                            itemCount: paginatedPrograms.length,
                            padding: const EdgeInsets.only(top: 10),
                            itemBuilder: (context, index) {
                              final doc = paginatedPrograms[index];
                              final data = doc.data() as Map<String, dynamic>;
                              final String docId = doc.id; // Firestore ID

                              return _ProgramCard(
                                program: data,
                                onDelete: () => _deleteProgram(docId),
                                onStatusChange: () => _markAsCompleted(docId),
                                onEdit: () => _showProgramSheet(
                                  existingData: data,
                                  docId: docId,
                                ),
                                t: t,
                              );
                            },
                          ),
                        ),

                        // Pagination Controls
                        if (totalPages > 1)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 16.0),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                IconButton(
                                  icon: Icon(
                                    Icons.chevron_left_rounded,
                                    color: _currentPage > 1
                                        ? kDarkBlue
                                        : Colors.grey,
                                  ),
                                  onPressed: _currentPage > 1
                                      ? () => setState(() => _currentPage--)
                                      : null,
                                ),
                                Text(
                                  "Page $_currentPage / $totalPages",
                                  style: GoogleFonts.poppins(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                IconButton(
                                  icon: Icon(
                                    Icons.chevron_right_rounded,
                                    color: _currentPage < totalPages
                                        ? kDarkBlue
                                        : Colors.grey,
                                  ),
                                  onPressed: _currentPage < totalPages
                                      ? () => setState(() => _currentPage++)
                                      : null,
                                ),
                              ],
                            ),
                          ),
                      ],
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

// ---------------------------------------------------------
// 2. CREATE / EDIT MODAL SHEET
// ---------------------------------------------------------
class _CreateProgramSheet extends StatefulWidget {
  final Function(Map<String, dynamic>) onSubmit;
  final Map<String, dynamic>? existingData;
  final String? docId; // Added to distinguish edit vs create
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

  @override
  void initState() {
    super.initState();
    final data = widget.existingData;
    final now = DateTime.now();

    _titleController = TextEditingController(text: data?['title'] ?? '');

    // Handle date - convert Timestamp to string if needed
    String dateText;
    if (data?['date'] is Timestamp) {
      dateText = DateFormat(
        'yyyy-MM-dd',
      ).format((data!['date'] as Timestamp).toDate());
    } else {
      dateText = data?['date'] ?? DateFormat('yyyy-MM-dd').format(now);
    }
    _dateController = TextEditingController(text: dateText);

    _timeController = TextEditingController(
      text: data?['time'] ?? DateFormat('hh:mm a').format(now),
    );
    _descController = TextEditingController(text: data?['description'] ?? '');
    if (data != null) _selectedStatus = data['status'];
  }

  // ... (Your existing _pickDate and _pickTime methods remain exactly the same) ...
  // Paste your _pickDate and _pickTime here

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
            colorScheme: const ColorScheme.light(
              primary: kDarkBlue,
              onPrimary: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );

    if (pickedDate != null) {
      setState(() {
        _dateController.text = DateFormat('yyyy-MM-dd').format(pickedDate);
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
            colorScheme: const ColorScheme.light(
              primary: kDarkBlue,
              onPrimary: Colors.white,
              onSurface: kDarkBlue,
            ),
          ),
          child: child!,
        );
      },
    );

    if (pickedTime != null) {
      final now = DateTime.now();
      final dt = DateTime(
        now.year,
        now.month,
        now.day,
        pickedTime.hour,
        pickedTime.minute,
      );
      setState(() {
        _timeController.text = DateFormat('hh:mm a').format(dt);
      });
    }
  }

  void _submit() {
    if (_titleController.text.isEmpty) return;

    // Notice we do NOT generate an 'id' here anymore.
    // Firestore generates the ID for new items.
    final newProgram = {
      "title": _titleController.text,
      "type": "Event",
      "status": _selectedStatus,
      "date": _dateController.text,
      "time": _timeController.text,
      "description": _descController.text,
      "isActive": _selectedStatus == 'Upcoming',
    };

    widget.onSubmit(newProgram);
    Navigator.pop(context);
  }

  // ... (Your existing _buildStatusButton, _buildTextField, and build methods) ...
  // These parts of your code remain exactly the same, they just use the new _submit logic.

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
            border: Border.all(
              color: isSelected ? primaryGreen : Colors.transparent,
            ),
          ),
          child: Text(
            status,
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: isSelected ? kDarkBlue : Colors.grey[600],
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
    VoidCallback? onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.w600,
              fontSize: 14,
              color: kDarkBlue,
            ),
          ),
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
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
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
      child: SingleChildScrollView(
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

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  widget.existingData != null
                      ? (t('edit_schedule') == 'edit_schedule'
                            ? 'Edit Schedule'
                            : t('edit_schedule'))
                      : (t('new_schedule') == 'new_schedule'
                            ? 'New Schedule'
                            : t('new_schedule')),
                  style: GoogleFonts.poppins(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: kDarkBlue,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const SizedBox(height: 20),

            _buildTextField(
              label: t('title'),
              hint: 'Meeting Name',
              controller: _titleController,
            ),

            Row(
              children: [
                Expanded(
                  child: _buildTextField(
                    label: t('date'),
                    hint: 'Select Date',
                    icon: Icons.calendar_today_rounded,
                    controller: _dateController,
                    readOnly: true,
                    onTap: _pickDate,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildTextField(
                    label: t('time'),
                    hint: '09:00 AM',
                    icon: Icons.access_time_rounded,
                    controller: _timeController,
                    readOnly: true,
                    onTap: _pickTime,
                  ),
                ),
              ],
            ),

            _buildTextField(
              label: t('description'),
              hint: 'Brief details...',
              controller: _descController,
              lines: 3,
            ),

            Text(
              t('status') == 'status' ? 'Status' : t('status'),
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600,
                fontSize: 14,
                color: kDarkBlue,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                _buildStatusButton('Upcoming'),
                const SizedBox(width: 16),
                _buildStatusButton('Completed'),
              ],
            ),
            const SizedBox(height: 30),

            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: kDarkBlue,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  widget.existingData != null
                      ? (t('update') == 'update'
                            ? 'Update Schedule'
                            : t('update'))
                      : (t('create') == 'create'
                            ? 'Create Schedule'
                            : t('create')),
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
      ),
    );
  }
}

// ---------------------------------------------------------
// 3. INDIVIDUAL CARD
// ---------------------------------------------------------
class _ProgramCard extends StatefulWidget {
  final Map<String, dynamic> program;
  final VoidCallback onDelete;
  final VoidCallback onStatusChange;
  final VoidCallback onEdit;
  final Function(String) t; // Add translation helper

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

  String _formatDate(dynamic date) {
    if (date is Timestamp) {
      return DateFormat('MMM dd, yyyy').format(date.toDate());
    } else if (date is String) {
      try {
        final parsedDate = DateTime.parse(date);
        return DateFormat('MMM dd, yyyy').format(parsedDate);
      } catch (e) {
        return date.toString();
      }
    }
    return date.toString();
  }

  @override
  Widget build(BuildContext context) {
    final statusText = widget.program['status'];
    final isUpcoming = statusText == 'Upcoming';

    final badgeColor = isUpcoming
        ? const Color(0xFFFFF4E5)
        : const Color(0xFFE8F5E9);
    final badgeText = isUpcoming
        ? const Color(0xFFFF9800)
        : const Color(0xFF4CAF50);
    final t = widget.t;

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
          ),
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
                      child: const Icon(
                        Icons.calendar_month_outlined,
                        color: kDarkBlue,
                        size: 22,
                      ),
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
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: kDarkBlue,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${_formatDate(widget.program['date'])} • ${widget.program['time']}',
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: Colors.grey[500],
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: badgeColor,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        statusText,
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: badgeText,
                        ),
                      ),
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
                        Text(
                          t('description') == 'description'
                              ? "Description"
                              : t('description'),
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          widget.program['description'],
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            color: kDarkBlue,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 20),

                        Row(
                          children: [
                            if (isUpcoming)
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: widget.onStatusChange,
                                  style: OutlinedButton.styleFrom(
                                    side: const BorderSide(color: primaryGreen),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 12,
                                    ),
                                  ),
                                  child: Text(
                                    t('complete') == 'complete'
                                        ? "Complete"
                                        : t('complete'),
                                    style: GoogleFonts.poppins(
                                      fontWeight: FontWeight.w600,
                                      color: Colors.green[700],
                                    ),
                                  ),
                                ),
                              ),
                            if (isUpcoming) const SizedBox(width: 10),

                            Expanded(
                              child: ElevatedButton(
                                onPressed: widget.onEdit,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: kDarkBlue,
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 12,
                                  ),
                                ),
                                child: Text(
                                  t('edit') == 'edit' ? "Edit" : t('edit'),
                                  style: GoogleFonts.poppins(
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),

                            Container(
                              decoration: BoxDecoration(
                                color: Colors.red[50],
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: IconButton(
                                onPressed: widget.onDelete,
                                icon: const Icon(
                                  Icons.delete_outline_rounded,
                                  color: Colors.red,
                                ),
                              ),
                            ),
                          ],
                        ),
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
