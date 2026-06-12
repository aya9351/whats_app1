import 'package:flutter/material.dart';

class MessageModel {
  final String id;
  String text;
  final bool isSent;
  final String time;
  bool isEdited;
  String? replyTo;
  bool isReplySent;

  MessageModel({
    required this.id,
    required this.text,
    required this.isSent,
    required this.time,
    this.isEdited = false,
    this.replyTo,
    this.isReplySent = false,
  });
}

class ChatDetailsScreen extends StatefulWidget {
  const ChatDetailsScreen({
    super.key,
    required this.name,
    required this.imagePath,
  });

  final String name;
  final String imagePath;

  @override
  State<ChatDetailsScreen> createState() => _ChatDetailsScreenState();
}

class _ChatDetailsScreenState extends State<ChatDetailsScreen> {
  final TextEditingController _msgController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  MessageModel? _replyMessage;
  MessageModel? _editMessage;

  final List<MessageModel> _messages = [
    MessageModel(
        id: '1', text: 'السلام عليكم', isSent: false, time: '10:00 PM'),
    MessageModel(
        id: '2', text: 'وعليكم السلام', isSent: true, time: '10:01 PM'),
    MessageModel(id: '3', text: 'كيف الحال', isSent: false, time: '10:01 PM'),
    MessageModel(
        id: '4', text: 'الحمدلله بخير وأنت ', isSent: true, time: '10:02 PM'),
    MessageModel(id: '5', text: 'بخير', isSent: false, time: '10:04 PM'),
  ];

  void _sendMessage() {
    if (_msgController.text.trim().isEmpty) return;

    final now = TimeOfDay.now();
    final timeStr = '${now.hour}:${now.minute.toString().padLeft(2, '0')}';

    if (_editMessage != null) {
      setState(() {
        _editMessage!.text = _msgController.text.trim();
        _editMessage!.isEdited = true;
        _editMessage = null;
        _msgController.clear();
      });
    } else {
      setState(() {
        _messages.add(MessageModel(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          text: _msgController.text.trim(),
          isSent: true,
          time: timeStr,
          replyTo: _replyMessage?.text,
          isReplySent: _replyMessage?.isSent ?? false,
        ));
        _replyMessage = null;
        _msgController.clear();
      });

      Future.delayed(const Duration(milliseconds: 100), () {
        if (_scrollController.hasClients) {
          _scrollController.animateTo(
            _scrollController.position.maxScrollExtent,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
          );
        }
      });
    }
  }

  void _showMessageOptions(MessageModel message) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1F2C34),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                margin: const EdgeInsets.all(12),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: message.isSent
                      ? const Color(0xFF005C4B)
                      : const Color(0xFF1E2D35),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  message.text,
                  style: const TextStyle(color: Colors.white),
                  textDirection: TextDirection.rtl,
                ),
              ),
              const Divider(color: Colors.white24),
              ListTile(
                leading: const Icon(Icons.reply, color: Colors.white70),
                title: const Text('رد', style: TextStyle(color: Colors.white)),
                onTap: () {
                  Navigator.pop(context);
                  setState(() {
                    _replyMessage = message;
                    _editMessage = null;
                  });
                },
              ),
              if (message.isSent)
                ListTile(
                  leading: const Icon(Icons.edit, color: Colors.white70),
                  title: const Text('تعديل',
                      style: TextStyle(color: Colors.white)),
                  onTap: () {
                    Navigator.pop(context);
                    setState(() {
                      _editMessage = message;
                      _replyMessage = null;
                      _msgController.text = message.text;
                    });
                  },
                ),
              ListTile(
                leading: const Icon(Icons.delete, color: Colors.red),
                title: const Text('حذف', style: TextStyle(color: Colors.red)),
                onTap: () {
                  Navigator.pop(context);
                  _confirmDelete(message);
                },
              ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }

  void _confirmDelete(MessageModel message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1F2C34),
        title: const Text('حذف الرسالة', style: TextStyle(color: Colors.white)),
        content: const Text('هل تريد حذف هذه الرسالة؟',
            style: TextStyle(color: Colors.white70)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء', style: TextStyle(color: Colors.white70)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                _messages.removeWhere((m) => m.id == message.id);
              });
            },
            child: const Text('حذف', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  // شاشة الاتصال التفاعلية (صوت وفيديو)
  void _openCallScreen(bool isVideo) {
    showGeneralDialog(
      context: context,
      barrierDismissible: false,
      pageBuilder: (context, animation, secondaryAnimation) {
        return Scaffold(
          backgroundColor: const Color(0xFF0F1C24),
          body: SafeArea(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  children: [
                    const SizedBox(height: 40),
                    const Icon(Icons.lock, color: Colors.white38, size: 16),
                    const SizedBox(height: 8),
                    const Text('تشفير تام بين الطرفين',
                        style: TextStyle(color: Colors.white38, fontSize: 12)),
                    const SizedBox(height: 40),
                    CircleAvatar(
                      radius: 60,
                      foregroundImage: AssetImage(widget.imagePath),
                      backgroundColor: Colors.grey,
                    ),
                    const SizedBox(height: 20),
                    Text(widget.name,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 26,
                            fontWeight: FontWeight.bold)),
                    const SizedBox(height: 10),
                    Text(isVideo ? 'اتصال فيديو جاري...' : 'رنين...',
                        style: const TextStyle(
                            color: Colors.white70, fontSize: 16)),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.only(bottom: 40),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      IconButton(
                          icon: const Icon(Icons.volume_up,
                              color: Colors.white, size: 28),
                          onPressed: () {}),
                      IconButton(
                          icon: Icon(
                              isVideo ? Icons.videocam_off : Icons.mic_off,
                              color: Colors.white,
                              size: 28),
                          onPressed: () {}),
                      FloatingActionButton(
                        backgroundColor: Colors.red,
                        onPressed: () => Navigator.pop(context),
                        child: const Icon(Icons.call_end,
                            color: Colors.white, size: 28),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // قائمة الدبوس (المرفقات) الأسفلية
  void _showAttachmentMenu() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          height: 300,
          margin: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF1F2C34),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildAttachmentItem(
                        Icons.insert_drive_file, Colors.indigo, "مستند"),
                    _buildAttachmentItem(
                        Icons.camera_alt, Colors.pink, "كاميرا"),
                    _buildAttachmentItem(
                        Icons.insert_photo, Colors.purple, "المعرض"),
                  ],
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildAttachmentItem(Icons.headset, Colors.orange, "صوت"),
                    _buildAttachmentItem(
                        Icons.location_pin, Colors.teal, "الموقع"),
                    _buildAttachmentItem(
                        Icons.person, Colors.blue, "جهة اتصال"),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildAttachmentItem(IconData icon, Color bgColor, String text) {
    return Column(
      children: [
        CircleAvatar(
          radius: 28,
          backgroundColor: bgColor,
          child: Icon(icon, size: 24, color: Colors.white),
        ),
        const SizedBox(height: 8),
        Text(text, style: const TextStyle(color: Colors.white70, fontSize: 13)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B141A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1F2C34),
        automaticallyImplyLeading: false,
        titleSpacing: 0,
        title: Row(
          children: [
            IconButton(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.arrow_back, color: Colors.white, size: 22),
            ),
            CircleAvatar(
              radius: 18,
              foregroundImage: AssetImage(widget.imagePath),
              backgroundColor: Colors.grey,
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.name,
                    style: const TextStyle(color: Colors.white, fontSize: 16)),
                const Text('متصل الآن',
                    style: TextStyle(color: Colors.white70, fontSize: 12)),
              ],
            ),
          ],
        ),
        actions: <Widget>[
          IconButton(
              icon: const Icon(Icons.videocam, color: Colors.white, size: 22),
              onPressed: () => _openCallScreen(true)),
          IconButton(
              icon: const Icon(Icons.call, color: Colors.white, size: 20),
              onPressed: () => _openCallScreen(false)),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, color: Colors.white, size: 20),
            color: const Color(0xFF1F2C34),
            onSelected: (value) {},
            itemBuilder: (BuildContext context) => [
              const PopupMenuItem(
                  value: '1',
                  child: Text('عرض جهة الاتصال',
                      style: TextStyle(color: Colors.white))),
              const PopupMenuItem(
                  value: '2',
                  child: Text('الوسائط والروابط',
                      style: TextStyle(color: Colors.white))),
              const PopupMenuItem(
                  value: '3',
                  child: Text('بحث', style: TextStyle(color: Colors.white))),
              const PopupMenuItem(
                  value: '4',
                  child: Text('كتم الإشعارات',
                      style: TextStyle(color: Colors.white))),
              const PopupMenuItem(
                  value: '5',
                  child: Text('خلفية الشاشة',
                      style: TextStyle(color: Colors.white))),
              const PopupMenuItem(
                  value: '6',
                  child: Text('المزيد', style: TextStyle(color: Colors.white))),
            ],
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                return _buildMessageBubble(_messages[index]);
              },
            ),
          ),
          if (_replyMessage != null || _editMessage != null)
            _buildReplyEditBar(),
          _buildInputBar(),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(MessageModel message) {
    return GestureDetector(
      onLongPress: () => _showMessageOptions(message),
      child: Align(
        alignment:
            message.isSent ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 5, horizontal: 4),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          constraints: BoxConstraints(
              maxWidth: MediaQuery.of(context).size.width * 0.75),
          decoration: BoxDecoration(
            color: message.isSent
                ? const Color(0xFF005C4B)
                : const Color(0xFF1E2D35),
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(12),
              topRight: const Radius.circular(12),
              bottomLeft: message.isSent
                  ? const Radius.circular(12)
                  : const Radius.circular(0),
              bottomRight: message.isSent
                  ? const Radius.circular(0)
                  : const Radius.circular(12),
            ),
          ),
          child: Column(
            crossAxisAlignment: message.isSent
                ? CrossAxisAlignment.end
                : CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (message.replyTo != null)
                Container(
                  margin: const EdgeInsets.only(bottom: 6),
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.black26,
                    borderRadius: BorderRadius.circular(6),
                    border: Border(
                      left: BorderSide(
                        color: message.isReplySent ? Colors.green : Colors.blue,
                        width: 3,
                      ),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        message.isReplySent ? 'أنت' : widget.name,
                        style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 11,
                            fontWeight: FontWeight.bold),
                      ),
                      Text(
                        message.replyTo!,
                        style: const TextStyle(
                            color: Colors.white70, fontSize: 11),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              Text(
                message.text,
                style: const TextStyle(color: Colors.white, fontSize: 15),
                textDirection: TextDirection.rtl,
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (message.isEdited)
                    const Text('معدلة  ',
                        style: TextStyle(color: Colors.white54, fontSize: 10)),
                  Text(message.time,
                      style:
                          const TextStyle(color: Colors.white54, fontSize: 11)),
                  if (message.isSent) ...[
                    const SizedBox(width: 4),
                    const Icon(Icons.done_all,
                        size: 14, color: Color(0xFF53BDEB)),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildReplyEditBar() {
    final isEdit = _editMessage != null;
    final message = isEdit ? _editMessage! : _replyMessage!;
    return Container(
      color: const Color(0xFF1F2C34),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFF2A3942),
                borderRadius: BorderRadius.circular(8),
                border: Border(
                  left: BorderSide(
                      color: isEdit ? Colors.yellow : Colors.green, width: 3),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    isEdit
                        ? 'تعديل الرسالة'
                        : (message.isSent ? 'أنت' : widget.name),
                    style: TextStyle(
                        color: isEdit ? Colors.yellow : Colors.green,
                        fontSize: 13,
                        fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    message.text,
                    style: const TextStyle(color: Colors.white70, fontSize: 13),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ),
          IconButton(
            onPressed: () {
              setState(() {
                _replyMessage = null;
                _editMessage = null;
                _msgController.clear();
              });
            },
            icon: const Icon(Icons.close, color: Colors.white70),
          ),
        ],
      ),
    );
  }

  Widget _buildInputBar() {
    return Container(
      color: const Color(0xFF1F2C34),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFF2A3942),
                borderRadius: BorderRadius.circular(25),
              ),
              child: Row(
                children: [
                  const SizedBox(width: 12),
                  const Icon(Icons.emoji_emotions_outlined,
                      color: Colors.white54, size: 22),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _msgController,
                      style: const TextStyle(color: Colors.white),
                      textDirection: TextDirection.rtl,
                      maxLines: 4,
                      minLines: 1,
                      decoration: const InputDecoration(
                        hintText: 'رسالة',
                        hintStyle: TextStyle(color: Colors.white54),
                        border: InputBorder.none,
                        hintTextDirection: TextDirection.rtl,
                      ),
                      cursorColor: const Color(0xFF00A884),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: const Icon(Icons.attach_file,
                        color: Colors.white54, size: 22),
                    onPressed: _showAttachmentMenu,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                  const SizedBox(width: 12),
                  const Icon(Icons.camera_alt_outlined,
                      color: Colors.white54, size: 22),
                  const SizedBox(width: 12),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: _sendMessage,
            child: Container(
              width: 48,
              height: 48,
              decoration: const BoxDecoration(
                color: Color(0xFF00A884),
                shape: BoxShape.circle,
              ),
              child: Icon(
                _editMessage != null ? Icons.check : Icons.send,
                color: Colors.white,
                size: 22,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _msgController.dispose();
    _scrollController.dispose();
    super.dispose();
  }
}
