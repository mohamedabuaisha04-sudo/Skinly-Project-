import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;

import '../../core/config/app_env.dart';
import '../../core/resources/ColorsManager.dart';
import '../../l10n/app_localizations.dart';

class ChatBotScreen extends StatefulWidget {
  const ChatBotScreen({super.key});

  @override
  State<ChatBotScreen> createState() => _ChatBotScreenState();
}

class _ChatBotScreenState extends State<ChatBotScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ImagePicker _imagePicker = ImagePicker();

  bool _chatStarted = false;
  bool _showUploadArea = false;
  bool _isSending = false;

  final List<_ChatMessage> _messages = [];
  _ChatAttachment? _pendingAttachment;

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  void _startChat() {
    setState(() {
      _chatStarted = true;
      _messages.add(
        _ChatMessage(
          text: AppLocalizations.of(context).t('chat_welcome'),
          isBot: true,
          timeLabel: '02:10 PM',
          source: 'system',
        ),
      );
    });
  }

  void _sendMessage() {
    _sendMessageToGemini();
  }

  Future<void> _pickPhotoFromGallery() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['png', 'jpg', 'jpeg', 'webp', 'gif'],
      withData: true,
    );
    final file = result?.files.single;
    if (file == null || file.bytes == null) return;
    await _setPendingAttachment(
      bytes: file.bytes!,
      name: file.name,
      mimeType: _mimeTypeForFile(file.name),
      isImage: true,
    );
  }

  Future<void> _scanWithCamera() async {
    if (!kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.android ||
            defaultTargetPlatform == TargetPlatform.iOS)) {
      final picked = await _imagePicker.pickImage(source: ImageSource.camera);
      if (picked == null) return;
      await _setPendingAttachment(
        bytes: await picked.readAsBytes(),
        name: picked.name.isNotEmpty ? picked.name : 'scan.jpg',
        mimeType: 'image/jpeg',
        isImage: true,
      );
      return;
    }

    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['png', 'jpg', 'jpeg', 'webp', 'gif'],
      withData: true,
    );
    final file = result?.files.single;
    if (file == null || file.bytes == null) return;
    await _setPendingAttachment(
      bytes: file.bytes!,
      name: file.name,
      mimeType: _mimeTypeForFile(file.name),
      isImage: true,
    );
  }

  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles(withData: true);
    final file = result?.files.single;
    if (file == null || file.bytes == null) return;

    await _setPendingAttachment(
      bytes: file.bytes!,
      name: file.name,
      mimeType: _mimeTypeForFile(file.name),
      isImage: _isImageFile(file.name),
    );
  }

  Future<void> _setPendingAttachment({
    required Uint8List bytes,
    required String name,
    required String mimeType,
    required bool isImage,
  }) async {
    setState(() {
      _pendingAttachment = _ChatAttachment(
        name: name,
        mimeType: mimeType,
        base64: base64Encode(bytes),
        isImage: isImage,
      );
      _chatStarted = true;
      _showUploadArea = true;
    });
  }

  String _mimeTypeForFile(String name) {
    final lower = name.toLowerCase();
    if (lower.endsWith('.pdf')) return 'application/pdf';
    if (lower.endsWith('.png')) return 'image/png';
    if (lower.endsWith('.jpg') || lower.endsWith('.jpeg')) return 'image/jpeg';
    if (lower.endsWith('.txt')) return 'text/plain';
    return 'application/octet-stream';
  }

  bool _isImageFile(String name) {
    final lower = name.toLowerCase();
    return lower.endsWith('.png') ||
        lower.endsWith('.jpg') ||
        lower.endsWith('.jpeg');
  }

  Future<void> _sendMessageToGemini() async {
    final text = _messageController.text.trim();
    if (_isSending) return;
    if (text.isEmpty && _pendingAttachment == null) return;

    final prompt = text.isEmpty
        ? 'Please analyze the attached file or image and explain what you can see.'
        : text;
    final attachment = _pendingAttachment;

    setState(() {
      _messages.add(
          _ChatMessage(
            text: prompt,
            isBot: false,
            timeLabel: 'Now',
            attachmentName: attachment?.name,
            attachmentType: attachment == null
                ? null
                : attachment.isImage
                    ? 'photo'
                    : 'file',
            source: 'user',
          ),
      );
      _messageController.clear();
      _showUploadArea = false;
      _chatStarted = true;
      _isSending = true;
      _pendingAttachment = null;
    });

    try {
      final response = await http
          .post(
            Uri.parse('${AppEnv.baseUrl}/api/chatbot/message'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({
              'message': prompt,
              'history': _messages
                  .where((message) => message.text.isNotEmpty)
                  .map(
                    (message) => {'text': message.text, 'isBot': message.isBot},
                  )
                  .toList(),
              if (attachment != null)
                'attachment': {
                  'name': attachment.name,
                  'mimeType': attachment.mimeType,
                  'base64': attachment.base64,
                },
            }),
          )
          .timeout(const Duration(seconds: 20));

      if (!mounted) return;

      if (response.statusCode < 200 || response.statusCode >= 300) {
        final decoded = response.body.isNotEmpty
            ? jsonDecode(response.body) as Map<String, dynamic>
            : <String, dynamic>{};
        throw Exception(
          decoded['message']?.toString() ?? 'Unable to get a reply right now.',
        );
      }

      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      final reply = decoded['reply']?.toString().trim();
      final source = decoded['source']?.toString() ?? 'unknown';

      if (reply == null || reply.isEmpty) {
        throw Exception('The assistant returned an empty response.');
      }

      setState(() {
        _messages.add(_ChatMessage(text: reply, isBot: true, timeLabel: 'Now', source: source));
      });
    } catch (error) {
      if (!mounted) return;
      final raw = error.toString();
      final cleanMessage = raw.startsWith('Exception: ')
          ? raw.substring('Exception: '.length)
          : raw;
      setState(() {
        _messages.add(
          _ChatMessage(
            text: cleanMessage,
            isBot: true,
            timeLabel: 'Now',
            source: 'fallback',
          ),
        );
      });
    } finally {
      if (mounted) {
        setState(() {
          _isSending = false;
        });
      }
    }
  }

  Future<void> _openAttachMenu() async {
    final selected = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Theme.of(context).cardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        final l10n = AppLocalizations.of(context);
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.photo_library_outlined),
                title: Text(l10n.t('upload_photo')),
                onTap: () => Navigator.pop(context, 'photo'),
              ),
              ListTile(
                leading: const Icon(Icons.document_scanner_outlined),
                title: Text(l10n.t('scan_camera')),
                onTap: () => Navigator.pop(context, 'scan'),
              ),
              ListTile(
                leading: const Icon(Icons.insert_drive_file_outlined),
                title: Text(l10n.t('upload_file')),
                onTap: () => Navigator.pop(context, 'file'),
              ),
            ],
          ),
        );
      },
    );

    if (selected == null) return;

    if (selected == 'photo') {
      await _pickPhotoFromGallery();
    } else if (selected == 'scan') {
      await _scanWithCamera();
    } else if (selected == 'file') {
      await _pickFile();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(l10n.t('action.chat')),
        backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
        surfaceTintColor: Theme.of(context).appBarTheme.backgroundColor,
      ),
      body: Padding(
        padding: const EdgeInsets.all(14),
        child: Container(
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Theme.of(context).dividerColor),
          ),
          child: Column(
            children: [
              const _ChatHeader(),
              if (!_chatStarted)
                Expanded(child: _ChatWelcome(onStartChat: _startChat))
              else
                Expanded(
                  child: Column(
                    children: [
                      const _AgentCard(),
                      Expanded(
                        child: ListView.builder(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          itemCount: _messages.length,
                          itemBuilder: (context, index) {
                            final message = _messages[index];
                            return _MessageBubble(message: message);
                          },
                        ),
                      ),
                      if (_showUploadArea)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
                          child: _AttachmentPreview(
                            attachment: _pendingAttachment,
                            onClear: () {
                              setState(() {
                                _pendingAttachment = null;
                                _showUploadArea = false;
                              });
                            },
                          ),
                        ),
                    ],
                  ),
                ),
              Container(
                padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
                decoration: const BoxDecoration(
                  border: Border(top: BorderSide(color: Color(0xFFE8EDF4))),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _messageController,
                        enabled: !_isSending,
                        onSubmitted: (_) => _sendMessage(),
                        decoration: InputDecoration(
                          hintText: l10n.t('write_message'),
                          border: InputBorder.none,
                          isDense: true,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: _openAttachMenu,
                      icon: const Icon(Icons.attach_file),
                    ),
                    if (_pendingAttachment != null)
                      IconButton(
                        onPressed: () {
                          setState(() {
                            _pendingAttachment = null;
                            _showUploadArea = false;
                          });
                        },
                        icon: const Icon(Icons.close),
                      ),
                    if (_isSending)
                      const Padding(
                        padding: EdgeInsets.all(10),
                        child: SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      )
                    else
                      IconButton(
                        onPressed: _sendMessage,
                        color: ColorsManager.greenColor,
                        icon: const Icon(Icons.send_rounded),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChatHeader extends StatelessWidget {
  const _ChatHeader();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: Theme.of(context).dividerColor)),
      ),
      child: Row(
        children: [
          Icon(Icons.more_horiz, color: ColorsManager.textFieldFocusedColor),
          Spacer(),
          Text(l10n.t('chat_with_us'), style: const TextStyle(fontWeight: FontWeight.w600)),
          Spacer(),
          Icon(Icons.remove, color: ColorsManager.textFieldFocusedColor),
          SizedBox(width: 6),
          Icon(Icons.close, color: ColorsManager.textFieldFocusedColor),
        ],
      ),
    );
  }
}

class _ChatWelcome extends StatelessWidget {
  final VoidCallback onStartChat;

  const _ChatWelcome({required this.onStartChat});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Container(
          width: 300,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Theme.of(context).brightness == Brightness.dark ? const Color(0xFF1E1E1E) : const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(29),
                ),
                child: const Icon(
                  Icons.support_agent,
                  color: ColorsManager.greenColor,
                  size: 34,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                l10n.t('chat_welcome'),
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Theme.of(context).textTheme.bodyMedium?.color ?? ColorsManager.textFieldFocusedColor,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: onStartChat,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ColorsManager.greenColor,
                    foregroundColor: Colors.white,
                  ),
                  child: Text(l10n.t('start.chat')),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AgentCard extends StatelessWidget {
  const _AgentCard();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: Theme.of(context).dividerColor)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: Theme.of(context).colorScheme.primary.withValues(alpha: 0.12),
            child: Icon(Icons.support_agent, color: ColorsManager.greenColor),
          ),
          SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Skinly', style: const TextStyle(fontWeight: FontWeight.w700)),
              Text(
                l10n.t('support_agent'),
                style: TextStyle(color: Theme.of(context).textTheme.bodySmall?.color ?? ColorsManager.textFieldFocusedColor),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  final _ChatMessage message;

  const _MessageBubble({required this.message});

  @override
  Widget build(BuildContext context) {
    final align = message.isBot ? Alignment.centerLeft : Alignment.centerRight;
    final bubbleColor = message.isBot
        ? Theme.of(context).brightness == Brightness.dark ? const Color(0xFF2A2A2A) : const Color(0xFFF2F5FA)
        : ColorsManager.greenColor;
    final textColor = message.isBot ? ColorsManager.grayColor : Colors.white;

    return Align(
      alignment: align,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 280),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: bubbleColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (message.attachmentName != null) ...[
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        message.attachmentType == 'photo'
                            ? Icons.image_outlined
                            : Icons.insert_drive_file_outlined,
                        size: 16,
                        color: textColor,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          message.attachmentName!,
                          style: TextStyle(
                            color: textColor,
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                ],
                Text(
                  message.text,
                  style: TextStyle(color: textColor, height: 1.35),
                ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (message.isBot) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: message.source == 'fallback' ? const Color(0xFFFFE5D0) : const Color(0xFFDFF7EC),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            message.source == 'fallback' ? 'Fallback' : (message.source == 'system' ? 'System' : 'Real'),
                            style: TextStyle(
                              color: message.source == 'fallback' ? const Color(0xFF8A4B00) : const Color(0xFF0F5F2E),
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                      ],
                      Text(
                        message.timeLabel,
                        style: TextStyle(
                          color: message.isBot
                              ? ColorsManager.textFieldFocusedColor
                              : const Color(0xE8FFFFFF),
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ChatMessage {
  final String text;
  final bool isBot;
  final String timeLabel;
  final String? attachmentName;
  final String? attachmentType;
  final String source;

  const _ChatMessage({
    required this.text,
    required this.isBot,
    required this.timeLabel,
    this.attachmentName,
    this.attachmentType,
    this.source = 'unknown',
  });
}

class _ChatAttachment {
  final String name;
  final String mimeType;
  final String base64;
  final bool isImage;

  const _ChatAttachment({
    required this.name,
    required this.mimeType,
    required this.base64,
    required this.isImage,
  });
}

class _AttachmentPreview extends StatelessWidget {
  final _ChatAttachment? attachment;
  final VoidCallback onClear;

  const _AttachmentPreview({required this.attachment, required this.onClear});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (attachment == null) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 26),
        decoration: BoxDecoration(
          color: Theme.of(context).brightness == Brightness.dark ? const Color(0xFF222222) : const Color(0xFFD2F1ED),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Theme.of(context).dividerColor),
        ),
        child: Column(
          children: [
            const Icon(
              Icons.cloud_upload_outlined,
              size: 42,
              color: ColorsManager.greenColor,
            ),
            const SizedBox(height: 8),
            Text(
              l10n.t('upload_photo_file_scan'),
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: Theme.of(context).textTheme.bodyMedium?.color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              l10n.t('photos_pdf_supported'),
              style: TextStyle(
                color: Theme.of(context).textTheme.bodySmall?.color ?? ColorsManager.textFieldFocusedColor,
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark ? const Color(0xFF1E1E1E) : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              attachment!.isImage
                  ? Icons.image_outlined
                  : Icons.insert_drive_file_outlined,
              color: ColorsManager.greenColor,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  attachment!.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                Text(
                  attachment!.isImage
                      ? l10n.t('image_ready_send')
                      : l10n.t('file_ready_send'),
                  style: TextStyle(
                    color: Theme.of(context).textTheme.bodySmall?.color ?? ColorsManager.textFieldFocusedColor,
                  ),
                ),
              ],
            ),
          ),
          IconButton(onPressed: onClear, icon: const Icon(Icons.close)),
        ],
      ),
    );
  }
}
