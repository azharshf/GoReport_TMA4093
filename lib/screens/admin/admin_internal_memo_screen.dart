import 'package:flutter/material.dart';

class InternalMemoPopup extends StatefulWidget {
  const InternalMemoPopup({super.key});

  @override
  State<InternalMemoPopup> createState() => _InternalMemoPopupState();
}

class _InternalMemoPopupState extends State<InternalMemoPopup> {
  final TextEditingController _messageController = TextEditingController();

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
      child: InternalMemoPopupContent(
        headerBuilder: (ctx) => _buildHeader(),
        conversationBuilder: (ctx) => _buildConversationArea(),
        messageInputBuilder: (ctx) => _buildMessageInput(),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF9AFF00),
            Color(0xFF9AFF00),
          ],
        ),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(16),
          topRight: Radius.circular(16),
        ),
      ),
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          // Left Icon
          Container(
            width: 48,
            height: 48,
            decoration: const BoxDecoration(
              color: Color(0xFF9AFF00),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.chat_bubble_outline,
              color: Colors.white,
              size: 24,
            ),
          ),

          const SizedBox(width: 16),

          // Title and Subtitle
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Internal Memo',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1D2838),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Team collaboration space',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),

          // Close Button
          GestureDetector(
            onTap: () => Navigator.of(context).pop(),
            child: Container(
              width: 32,
              height: 32,
              alignment: Alignment.center,
              child: Icon(
                Icons.close,
                color: Colors.grey[700],
                size: 24,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConversationArea() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(20),
      child: ListView(
        children: [
          _buildMessage(
            iconColor: const Color(0xFFFF4F4F),
            icon: Icons.shield_outlined,
            userName: 'Admin',
            userRole: 'Administrator',
            timestamp: '10:30 AM',
            message: 'Please review the objectives section',
          ),
          const SizedBox(height: 20),
          _buildMessage(
            iconColor: const Color(0xFF4F9DFF),
            icon: Icons.groups_outlined,
            userName: 'Manager',
            userRole: 'Project Manager',
            timestamp: '11:15 AM',
            message: 'Looks good, approved!',
          ),
        ],
      ),
    );
  }

  Widget _buildMessage({
    required Color iconColor,
    required IconData icon,
    required String userName,
    required String userRole,
    required String timestamp,
    required String message,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // User Icon
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: iconColor,
            shape: BoxShape.circle,
          ),
          child: Icon(
            icon,
            color: Colors.white,
            size: 20,
          ),
        ),

        const SizedBox(width: 12),

        // Message Content
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // User Name, Role, and Timestamp
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          userName,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1D2838),
                          ),
                        ),
                        Text(
                          userRole,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    timestamp,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[500],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 8),

              // Message Bubble
              Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F5F5),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Colors.grey[200]!,
                    width: 1,
                  ),
                ),
                child: Text(
                  message,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF1D2838),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMessageInput() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(
            color: Colors.grey[200]!,
            width: 1,
          ),
        ),
      ),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          // Input Field
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFFEEEEEE),
                borderRadius: BorderRadius.circular(24),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: TextField(
                controller: _messageController,
                decoration: InputDecoration(
                  hintText: 'Type a message...',
                  hintStyle: TextStyle(
                    color: Colors.grey[500],
                    fontSize: 14,
                  ),
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding: EdgeInsets.zero,
                ),
                style: const TextStyle(
                  fontSize: 14,
                  color: Color(0xFF1D2838),
                ),
              ),
            ),
          ),

          const SizedBox(width: 12),

          // Send Button
          GestureDetector(
            onTap: () {
              // Handle send message
              if (_messageController.text.isNotEmpty) {
                // Add message logic here
                _messageController.clear();
              }
            },
            child: Container(
              width: 48,
              height: 48,
              decoration: const BoxDecoration(
                color: Color(0xFF6BFF4F),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.send,
                color: Colors.white,
                size: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Extracted popup body so it can be reused inside a dialog or a bottom sheet.
class InternalMemoPopupContent extends StatelessWidget {
  final WidgetBuilder? headerBuilder;
  final WidgetBuilder? conversationBuilder;
  final WidgetBuilder? messageInputBuilder;

  const InternalMemoPopupContent({
    super.key,
    this.headerBuilder,
    this.conversationBuilder,
    this.messageInputBuilder,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.75,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          // Header Section
          if (headerBuilder != null)
            headerBuilder!(context)
          else
            const SizedBox.shrink(),

          // Conversation Area
          Expanded(
            child: conversationBuilder != null
                ? conversationBuilder!(context)
                : const SizedBox.shrink(),
          ),

          // Message Input Area
          if (messageInputBuilder != null)
            messageInputBuilder!(context)
          else
            const SizedBox.shrink(),
        ],
      ),
    );
  }
}

// Helper function to show the popup
void showInternalMemoPopup(BuildContext context) {
  showDialog(
    context: context,
    barrierColor: Colors.black54,
    builder: (BuildContext context) {
      return const InternalMemoPopup();
    },
  );
}

/// Shows the internal memo UI as a bottom sheet occupying half the screen height.
void showInternalMemoBottomSheet(BuildContext context) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (BuildContext ctx) {
      return const InternalMemoBottomSheet();
    },
  );
}

// Helper placeholder to reuse private widget-building methods
// We can't directly instantiate _InternalMemoPopupState, so provide a lightweight
// class with the same building methods used above by forwarding to new implementations.
class InternalMemoBottomSheet extends StatefulWidget {
  const InternalMemoBottomSheet({super.key});

  @override
  State<InternalMemoBottomSheet> createState() =>
      _InternalMemoBottomSheetState();
}

class _InternalMemoBottomSheetState extends State<InternalMemoBottomSheet> {
  final TextEditingController _messageController = TextEditingController();
  final List<Map<String, String>> _messages = [
    {
      'userName': 'Admin',
      'userRole': 'Administrator',
      'timestamp': '10:30 AM',
      'message': 'Please review the objectives section',
    },
    {
      'userName': 'Manager',
      'userRole': 'Project Manager',
      'timestamp': '11:15 AM',
      'message': 'Looks good, approved!',
    },
  ];

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  void _sendMessage() {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _messages.add({
        'userName': 'You',
        'userRole': 'Member',
        'timestamp': TimeOfDay.now().format(context),
        'message': text,
      });
      _messageController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: DraggableScrollableSheet(
        initialChildSize: 0.85,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        expand: false,
        builder: (context, scrollController) {
          return Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
            ),
            child: Column(
              children: [
                // Header
                Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color(0xFFE8F5E9),
                        Color(0xFFFFFFFF),
                      ],
                    ),
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(16),
                      topRight: Radius.circular(16),
                    ),
                  ),
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: const BoxDecoration(
                          color: Color(0xFF6BFF4F),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.chat_bubble_outline,
                            color: Colors.white, size: 24),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Internal Memo',
                                style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF1D2838))),
                            const SizedBox(height: 4),
                            Text('Team collaboration space',
                                style: TextStyle(
                                    fontSize: 14, color: Colors.grey[600])),
                          ],
                        ),
                      ),
                      GestureDetector(
                        onTap: () => Navigator.of(context).pop(),
                        child: Container(
                            width: 32,
                            height: 32,
                            alignment: Alignment.center,
                            child: Icon(Icons.close,
                                color: Colors.grey[700], size: 24)),
                      ),
                    ],
                  ),
                ),

                // Conversation list
                Expanded(
                  child: Container(
                    color: Colors.white,
                    padding: const EdgeInsets.all(20),
                    child: ListView.builder(
                      controller: scrollController,
                      itemCount: _messages.length,
                      itemBuilder: (context, index) {
                        final m = _messages[index];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: _buildMessage(
                            iconColor: index % 2 == 0
                                ? const Color(0xFFFF4F4F)
                                : const Color(0xFF4F9DFF),
                            icon: index % 2 == 0
                                ? Icons.shield_outlined
                                : Icons.groups_outlined,
                            userName: m['userName'] ?? '',
                            userRole: m['userRole'] ?? '',
                            timestamp: m['timestamp'] ?? '',
                            message: m['message'] ?? '',
                          ),
                        );
                      },
                    ),
                  ),
                ),

                // Message input
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border(
                        top: BorderSide(color: Colors.grey[200]!, width: 1)),
                  ),
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                              color: const Color(0xFFEEEEEE),
                              borderRadius: BorderRadius.circular(24)),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 12),
                          child: TextField(
                            controller: _messageController,
                            decoration: InputDecoration(
                              hintText: 'Type a message...',
                              hintStyle: TextStyle(
                                  color: Colors.grey[500], fontSize: 14),
                              border: InputBorder.none,
                              isDense: true,
                              contentPadding: EdgeInsets.zero,
                            ),
                            style: const TextStyle(
                                fontSize: 14, color: Color(0xFF1D2838)),
                            onSubmitted: (_) => _sendMessage(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      GestureDetector(
                        onTap: _sendMessage,
                        child: Container(
                          width: 48,
                          height: 48,
                          decoration: const BoxDecoration(
                              color: Color(0xFF6BFF4F), shape: BoxShape.circle),
                          child: const Icon(Icons.send,
                              color: Colors.white, size: 20),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildMessage({
    required Color iconColor,
    required IconData icon,
    required String userName,
    required String userRole,
    required String timestamp,
    required String message,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(color: iconColor, shape: BoxShape.circle),
          child: Icon(icon, color: Colors.white, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(userName,
                            style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1D2838))),
                        Text(userRole,
                            style: TextStyle(
                                fontSize: 12, color: Colors.grey[600])),
                      ],
                    ),
                  ),
                  Text(timestamp,
                      style: TextStyle(fontSize: 12, color: Colors.grey[500])),
                ],
              ),
              const SizedBox(height: 8),
              Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                    color: const Color(0xFFF5F5F5),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey[200]!, width: 1)),
                child: Text(message,
                    style: const TextStyle(
                        fontSize: 14, color: Color(0xFF1D2838))),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
