import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shimmer/shimmer.dart';
import 'package:intl/intl.dart'; 
import 'dart:async';

// --- ADDED IMPORTS FOR LOCALIZATION ---
import '../common/change_language_screen.dart'; 
import '../../services/language_service.dart'; 

const Color primaryGreen = Color(0xFF67E83D);
const Color kDarkBlue = Color(0xFF1E1E2C);

// ---------------------------------------------------------
// 1. MAIN SCREEN
// ---------------------------------------------------------
class ProgramSchedule extends StatefulWidget {
  // --- ADDED FLAG FOR TAB COMPATIBILITY ---
  final bool enableBackButton;

  const ProgramSchedule({
    super.key, 
    this.enableBackButton = true // Defaults to true (show back button)
  });

  @override
  State<ProgramSchedule> createState() => _ProgramScheduleState();
}

class _ProgramScheduleState extends State<ProgramSchedule> {
  String _activeFilter = 'All';
  String _searchQuery = '';
  bool _isLoading = true;
  
  final TextEditingController _searchController = TextEditingController();

  // Mock Data
  // In real app, this would come from an API or database
  final List<Map<String, dynamic>> _programs = [
    {
      "id": "1",
      "title": "Annual Board Meeting",
      "type": "Event",
      "status": "Upcoming",
      "date": "2024-03-15",
      "time": "10:00 AM",
      "description": "Quarterly review and strategic planning session.",
      "isActive": true,
    },
    {
      "id": "2",
      "title": "Team Building Workshop",
      "type": "Training",
      "status": "Completed",
      "date": "2024-02-20",
      "time": "02:00 PM",
      "description": "Fun activities to enhance team cohesion and communication.",
      "isActive": false,
    },
    {
      "id": "3",
      "title": "Product Launch Event",
      "type": "Project",
      "status": "Upcoming",
      "date": "2024-03-25",
      "time": "09:00 AM",
      "description": "Introducing the new flagship product to partners and media.",
      "isActive": true,
    },
  ];

  @override
  void initState() {
    super.initState();
    // Simulate API Loading
    Timer(const Duration(seconds: 2), () {
      if (mounted) setState(() => _isLoading = false);
    });

    _searchController.addListener(() {
      setState(() => _searchQuery = _searchController.text.toLowerCase());
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // --- LOGIC: Based on Create / Update ---
  void _addOrUpdateProgram(Map<String, dynamic> programData) {
    setState(() {
      int index = _programs.indexWhere((p) => p['id'] == programData['id']);
      
      if (index != -1) {
        // UPDATE: Remove old and insert updated at TOP (Most recent update)
        _programs.removeAt(index);
        _programs.insert(0, programData);
      } else {
        // CREATE: Insert at TOP (Most recent created)
        _programs.insert(0, programData);
      }
    });
  }

  void _deleteProgram(String id) {
    setState(() {
      _programs.removeWhere((p) => p['id'] == id);
    });
  }

  void _markAsCompleted(String id) {
    setState(() {
      int index = _programs.indexWhere((p) => p['id'] == id);
      if (index != -1) {
        // Update status and move to top
        var item = _programs[index];
        item['status'] = 'Completed';
        item['isActive'] = false;
        
        _programs.removeAt(index);
        _programs.insert(0, item);
      }
    });
  }

  void _showProgramSheet({Map<String, dynamic>? existingData}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        // Note: We are not passing 't' down here, but you could if needed.
        // For now, the modal manages its own state, or you can wrap it in the builder too.
        return ValueListenableBuilder<Language>(
          valueListenable: languageNotifier,
          builder: (context, language, child) {
             String t(String key) => AppLocalizations.t(key, language.languageCode);
             return _CreateProgramSheet(
                existingData: existingData,
                onSubmit: _addOrUpdateProgram,
                t: t, // Pass translation function
            );
          }
        );
      },
    );
  }

  // --- UI COMPONENTS ---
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
    // Filter Logic
    final List<Map<String, dynamic>> filteredPrograms = _programs.where((program) {
      if (_activeFilter != 'All' && program['status'] != _activeFilter) return false;
      if (_searchQuery.isNotEmpty) {
        final title = program['title'].toString().toLowerCase();
        final desc = program['description'].toString().toLowerCase();
        return title.contains(_searchQuery) || desc.contains(_searchQuery);
      }
      return true;
    }).toList();

    // --- WRAPPED IN LANGUAGE LISTENER ---
    return ValueListenableBuilder<Language>(
      valueListenable: languageNotifier,
      builder: (context, language, child) {
        // Helper for translation
        String t(String key) => AppLocalizations.t(key, language.languageCode);

        return Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(
            backgroundColor: Colors.white,
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            automaticallyImplyLeading: false,
            centerTitle: true,
            // --- CONDITIONAL BACK BUTTON ---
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
                        BoxShadow(color: primaryGreen.withOpacity(0.5), blurRadius: 10, offset: const Offset(0,2))
                      ]
                    ),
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
                    _buildFilterButton('All'), // You can translate these if you have keys like 'filter_all'
                    _buildFilterButton('Upcoming'),
                    _buildFilterButton('Completed'),
                  ],
                ),
              ),
              const SizedBox(height: 10),

              Expanded(
                child: _isLoading 
                ? _buildShimmerLoading() 
                : filteredPrograms.isEmpty 
                  ? Center(child: Text(t('no_programs') == 'no_programs' ? "No programs found" : t('no_programs'), style: GoogleFonts.poppins(color: Colors.grey)))
                  : ListView.builder(
                      itemCount: filteredPrograms.length,
                      padding: const EdgeInsets.only(top: 10),
                      itemBuilder: (context, index) {
                        return _ProgramCard(
                          program: filteredPrograms[index],
                          onDelete: () => _deleteProgram(filteredPrograms[index]['id']),
                          onStatusChange: () => _markAsCompleted(filteredPrograms[index]['id']),
                          onEdit: () => _showProgramSheet(existingData: filteredPrograms[index]),
                          t: t, // Pass translation helper
                        );
                      },
                    ),
              ),
            ],
          ),
        );
      }
    );
  }
}

// ---------------------------------------------------------
// 2. CREATE / EDIT MODAL SHEET
// ---------------------------------------------------------
class _CreateProgramSheet extends StatefulWidget {
  final Function(Map<String, dynamic>) onSubmit;
  final Map<String, dynamic>? existingData;
  final Function(String) t; // Add translation function

  const _CreateProgramSheet({
    required this.onSubmit, 
    this.existingData,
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

    // IF NEW: Default to "Now". IF EDIT: Use existing data.
    _titleController = TextEditingController(text: data?['title'] ?? '');
    
    _dateController = TextEditingController(
      text: data?['date'] ?? DateFormat('yyyy-MM-dd').format(now)
    );
    
    _timeController = TextEditingController(
      text: data?['time'] ?? DateFormat('hh:mm a').format(now)
    );
    
    _descController = TextEditingController(text: data?['description'] ?? '');
    if(data != null) _selectedStatus = data['status'];
  }

  // DATE PICKER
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
        _dateController.text = DateFormat('yyyy-MM-dd').format(pickedDate);
      });
    }
  }

  // TIME PICKER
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
      // Format TimeOfDay to String (e.g., 10:00 AM)
      final now = DateTime.now();
      final dt = DateTime(now.year, now.month, now.day, pickedTime.hour, pickedTime.minute);
      setState(() {
        _timeController.text = DateFormat('hh:mm a').format(dt);
      });
    }
  }

  void _submit() {
    if (_titleController.text.isEmpty) return;

    final newProgram = {
      "id": widget.existingData?['id'] ?? DateTime.now().millisecondsSinceEpoch.toString(),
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
    final t = widget.t; // Helper alias
    
    return Container(
      padding: EdgeInsets.only(
        left: 24, right: 24, top: 24,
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
            Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(10)))),
            const SizedBox(height: 20),
            
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  widget.existingData != null 
                    ? (t('edit_schedule') == 'edit_schedule' ? 'Edit Schedule' : t('edit_schedule')) 
                    : (t('new_schedule') == 'new_schedule' ? 'New Schedule' : t('new_schedule')), 
                  style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.bold, color: kDarkBlue)
                ),
                IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
              ],
            ),
            const SizedBox(height: 20),

            _buildTextField(label: t('title'), hint: 'Meeting Name', controller: _titleController),
            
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
                  )
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildTextField(
                    label: t('time'), 
                    hint: '09:00 AM', 
                    icon: Icons.access_time_rounded,
                    controller: _timeController,
                    readOnly: true, // Key: Keyboard won't open
                    onTap: _pickTime, // Opens Clock
                  )
                ),
              ],
            ),
            
            _buildTextField(label: t('description'), hint: 'Brief details...', controller: _descController, lines: 3),

            Text(t('status') == 'status' ? 'Status' : t('status'), style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 14, color: kDarkBlue)),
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
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  elevation: 0,
                ),
                child: Text(
                  widget.existingData != null 
                    ? (t('update') == 'update' ? 'Update Schedule' : t('update')) 
                    : (t('create') == 'create' ? 'Create Schedule' : t('create')),
                  style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)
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

  @override
  Widget build(BuildContext context) {
    final statusText = widget.program['status'];
    final isUpcoming = statusText == 'Upcoming';
    
    final badgeColor = isUpcoming ? const Color(0xFFFFF4E5) : const Color(0xFFE8F5E9);
    final badgeText = isUpcoming ? const Color(0xFFFF9800) : const Color(0xFF4CAF50);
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
                            '${widget.program['date']} • ${widget.program['time']}',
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
                        Text(t('description') == 'description' ? "Description" : t('description'), 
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
                                  child: Text(t('complete') == 'complete' ? "Complete" : t('complete'), 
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
                                child: Text(t('edit') == 'edit' ? "Edit" : t('edit'), 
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