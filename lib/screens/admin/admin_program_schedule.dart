import 'package:flutter/material.dart';

// Define the primary green color used across the design
const Color primaryGreen = Color(0xFF67E83D);

// Note: We're not using the 'intl' package for formatting the date/time strings
// in this version, as they are already provided in the mock data.

final List<Map<String, dynamic>> _programs = [
  {
    "title": "Annual Board Meeting",
    "type": "Event",
    "status": "Upcoming",
    "date": "2024-03-15",
    "time": "10:00 AM",
    "description": "Quarterly review and strategic planning session.", // NEW FIELD
    "visibility": "Public",
    "isActive": true,
    "isExpanded": false,
  },
  {
    "title": "Team Building Workshop",
    "type": "Training",
    "status": "Completed",
    "date": "2024-02-20",
    "time": "02:00 PM",
    "description": "Fun activities to enhance team cohesion and communication.", // NEW FIELD
    "visibility": "Team",
    "isActive": false,
    "isExpanded": false,
  },
  {
    "title": "Product Launch Event",
    "type": "Project",
    "status": "Upcoming",
    "date": "2024-03-25",
    "time": "09:00 AM",
    "description": "Introducing the new flagship product to partners and media.", // NEW FIELD
    "visibility": "Private",
    "isActive": true,
    "isExpanded": false,
  },
  {
    "title": "Training Session",
    "type": "Training",
    "status": "Completed",
    "date": "2024-02-10",
    "time": "11:00 AM",
    "description": "In-depth training on new CRM software features.", // NEW FIELD
    "visibility": "Team",
    "isActive": false,
    "isExpanded": false,
  },
  {
    "title": "Client Presentation",
    "type": "Meeting",
    "status": "Upcoming",
    "date": "2024-03-30",
    "time": "03:00 PM",
    "description": "Final review of the project proposal with key clients.", // NEW FIELD
    "visibility": "Public",
    "isActive": true,
    "isExpanded": false,
  },
];

// 1. The Add Program Form (Modal Bottom Sheet)
class _CreateProgramSheet extends StatefulWidget {
  const _CreateProgramSheet();

  @override
  State<_CreateProgramSheet> createState() => __CreateProgramSheetState();
}

class __CreateProgramSheetState extends State<_CreateProgramSheet> {
  String _selectedStatus = 'Upcoming'; // Default status

  Widget _buildStatusButton(String status, bool isSelected) {
    return Expanded(
      child: TextButton(
        onPressed: () {
          setState(() {
            _selectedStatus = status;
          });
        },
        style: TextButton.styleFrom(
          backgroundColor: isSelected ? primaryGreen : Colors.grey.shade200,
          foregroundColor: isSelected ? Colors.white : Colors.black87,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          elevation: 0,
        ),
        child: Text(
          status,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  // FIX APPLIED HERE: Added 'required' to 'label' and 'hint'
  Widget _buildTextField({required String label, required String hint, IconData? icon}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.black87),
          ),
          const SizedBox(height: 8),
          TextField(
            maxLines: label == 'Description' ? 5 : 1,
            decoration: InputDecoration(
              hintText: hint,
              suffixIcon: icon != null ? Icon(icon, color: Colors.grey) : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: primaryGreen, width: 2),
              ),
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- Header ---
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Create Program',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const Divider(height: 20),

            // --- Title Field ---
            _buildTextField(label: 'Title', hint: 'Program title...'),

            // --- Date & Time Fields (Side by side) ---
            Row(
              children: [
                Expanded(
                  child: _buildTextField(label: 'Date', hint: '-/-', icon: Icons.calendar_today_outlined),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildTextField(label: 'Time', hint: '00:00 AM'),
                ),
              ],
            ),

            // --- Description Field ---
            _buildTextField(label: 'Description', hint: 'Program description...'),

            // --- Status Buttons ---
            const Text(
              'Status',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.black87),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                _buildStatusButton('Upcoming', _selectedStatus == 'Upcoming'),
                const SizedBox(width: 16),
                _buildStatusButton('Completed', _selectedStatus == 'Completed'),
              ],
            ),
            const SizedBox(height: 24),

            // --- Create Program Button ---
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  // Handle program creation logic here
                  Navigator.pop(context); // Close the modal after submission
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryGreen,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  elevation: 0,
                ),
                child: const Text(
                  'Create Program',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

// 2. The Program Card Widget (No change needed here, keeping for completeness)
class _ProgramCard extends StatefulWidget {
  final Map<String, dynamic> program;

  const _ProgramCard({required this.program});

  @override
  State<_ProgramCard> createState() => _ProgramCardState();
}

class _ProgramCardState extends State<_ProgramCard> {
  // State to track if this specific card is expanded
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    // Access data using keys from the map
    final String statusText = widget.program['status'] as String;
    final bool isUpcoming = statusText == 'Upcoming';

    // Determine badge color based on status
    final Color badgeColor = isUpcoming ? Colors.orange.shade100 : Colors.lightGreen.shade100;
    final Color textColor = isUpcoming ? Colors.amber.shade700 : Colors.green.shade700;
    
    return Card(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
        side: BorderSide(color: Colors.grey.shade200, width: 1),
      ),
      child: InkWell(
        // Use InkWell to handle the tap event on the entire card
        onTap: () {
          setState(() {
            _isExpanded = !_isExpanded;
          });
        },
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --- ROW 1: Title, Badge, and Toggle Icon ---
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      widget.program['title'] as String,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                  Icon(
                    _isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                    color: Colors.grey.shade600,
                  ),
                ],
              ),
              const SizedBox(height: 4),

              // --- ROW 2: Date, Time, and Status Badge ---
              Row(
                children: [
                  Text(
                    '${widget.program['date']} • ${widget.program['time']}',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: badgeColor,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      statusText,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                    ),
                  ),
                ],
              ),
              
              // --- CONDITIONAL EXPANDED CONTENT ---
              if (_isExpanded)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Divider(height: 24, thickness: 1, color: Colors.black12),
                    
                    // Description
                    const Text(
                      'Description:',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: Colors.black54,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.program['description'] as String,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade700,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Action Buttons Row
                    Row(
                      children: [
                        // Completed Button
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () {
                              // Handle mark completed action
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primaryGreen,
                              foregroundColor: Colors.black,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              elevation: 0,
                            ),
                            child: const Text('Completed', style: TextStyle(fontSize: 14)),
                          ),
                        ),
                        const SizedBox(width: 8),

                        // Edit Button
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () {
                              // Handle edit action
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.grey.shade200,
                              foregroundColor: Colors.black,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              elevation: 0,
                            ),
                            child: const Text('Edit', style: TextStyle(fontSize: 14)),
                          ),
                        ),
                        const SizedBox(width: 8),

                        // Delete Button (Icon Button)
                        Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            color: Colors.red.shade100,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: IconButton(
                            onPressed: () {
                              // Handle delete action
                            },
                            icon: const Icon(Icons.delete_outline, color: Colors.red),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// 3. The Main Screen Widget (ProgramSchedule)
class ProgramSchedule extends StatefulWidget {
  const ProgramSchedule({super.key});

  @override
  State<ProgramSchedule> createState() => _ProgramScheduleState();
}

class _ProgramScheduleState extends State<ProgramSchedule> {
  String _activeFilter = 'All';

  // Function to show the Create Program modal sheet
  void _showCreateProgramSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true, // Allows the sheet to take up more space
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25.0)),
      ),
      builder: (context) {
        return const _CreateProgramSheet();
      },
    );
  }

  Widget _buildFilterButton(String text, Color primaryColor) {
    final bool isActive = _activeFilter == text;
    final Color activeColor = text == 'All' ? primaryGreen : primaryGreen;
    
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4.0),
        child: TextButton(
          onPressed: () {
            setState(() {
              _activeFilter = text;
            });
          },
          style: TextButton.styleFrom(
            backgroundColor: isActive ? activeColor : Colors.transparent,
            foregroundColor: isActive ? Colors.white : Colors.grey.shade600,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            padding: const EdgeInsets.symmetric(vertical: 12),
            minimumSize: Size.zero, 
          ),
          child: Text(
            text,
            style: TextStyle(
              fontSize: 14,
              fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPaginationButton(String text, bool isNumber, bool isActive) {
    Color bgColor = isActive ? primaryGreen : Colors.transparent;
    Color fgColor = isActive ? Colors.white : Colors.grey.shade600;

    return Container(
      width: 36,
      height: 36,
      margin: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
        border: !isActive && isNumber
            ? Border.all(color: Colors.grey.shade300)
            : null,
      ),
      child: Center(
        child: Text(
          text,
          style: TextStyle(
            color: fgColor,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    // --- FILTERING LOGIC ---
    final List<Map<String, dynamic>> filteredPrograms = _programs.where((program) {
      if (_activeFilter == 'All') {
        return true;
      }
      return program['status'] == _activeFilter;
    }).toList();
    // ----------------------------


    return Scaffold(
      backgroundColor: Colors.white, // Ensure the entire background is white
      appBar: AppBar(
        backgroundColor: Colors.white, // Set AppBar background to white
        surfaceTintColor: Colors.white, // Removes shade on scroll on newer Flutter versions
        automaticallyImplyLeading: false,
        title: const Text(
          'Program Scheduling',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        actions: [
          // --- Action: Plus Icon to show the modal ---
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _showCreateProgramSheet, // Call the function here
          ),
        ],
      ),
      body: Column(
        children: [
          // --- Search Bar ---
          Padding(
            padding: const EdgeInsets.only(left: 16.0, right: 16.0, top: 8.0, bottom: 16.0),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search programs...',
                prefixIcon: const Icon(Icons.search, color: Colors.grey),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Colors.grey.shade200,
                contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
              ),
            ),
          ),

          // --- Filter/Tab Buttons ---
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: BorderRadius.circular(15),
              ),
              child: Row(
                children: [
                  _buildFilterButton('All', primaryGreen),
                  _buildFilterButton('Upcoming', primaryGreen),
                  _buildFilterButton('Completed', primaryGreen),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),

          // --- Program List ---
          Expanded(
            child: ListView.builder(
              itemCount: filteredPrograms.length,
              padding: EdgeInsets.zero,
              itemBuilder: (context, index) {
                return _ProgramCard(program: filteredPrograms[index]);
              },
            ),
          ),

        ],
      ),
      // --- Bottom Navigation Bar ---
    );
  }
}