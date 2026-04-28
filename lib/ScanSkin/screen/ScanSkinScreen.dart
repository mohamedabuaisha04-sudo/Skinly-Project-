import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

import '../../core/config/app_env.dart';
import '../../core/resources/ColorsManager.dart';
import '../../core/services/skin_scan_history_service.dart';
import '../../l10n/app_localizations.dart';

class ScanSkinScreen extends StatefulWidget {
  const ScanSkinScreen({super.key});

  @override
  State<ScanSkinScreen> createState() => _ScanSkinScreenState();
}

class _ScanSkinScreenState extends State<ScanSkinScreen> {
  final ImagePicker _picker = ImagePicker();
  final TextEditingController _promptController = TextEditingController();

  Uint8List? _imageBytes;
  String? _imageName;
  String? _analysisText;
  String _analysisSource = 'pending';
  bool _isAnalyzing = false;
  bool _hasImage = false;

  @override
  void dispose() {
    _promptController.dispose();
    super.dispose();
  }

  bool get _canOpenCamera {
    return !kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.android ||
            defaultTargetPlatform == TargetPlatform.iOS);
  }

  Future<void> _openCamera() async {
    if (!_canOpenCamera) {
      await _pickImageFromFiles();
      return;
    }

    final image = await _picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 88,
    );

    if (image == null) return;
    final bytes = await image.readAsBytes();
    await _setImage(bytes, image.name.isNotEmpty ? image.name : 'skin_scan.jpg');
  }

  Future<void> _pickImageFromFiles() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      withData: true,
    );
    final file = result?.files.single;
    if (file == null || file.bytes == null) return;
    await _setImage(file.bytes!, file.name);
  }

  Future<void> _setImage(Uint8List bytes, String name) async {
    setState(() {
      _imageBytes = bytes;
      _imageName = name;
      _hasImage = true;
      _analysisText = null;
      _analysisSource = 'pending';
    });
  }

  Future<void> _analyzeImage() async {
    if (_imageBytes == null) return;
    if (_isAnalyzing) return;

    final prompt = _promptController.text.trim().isEmpty
        ? 'Please analyze this skin image and describe any visible skin concerns in simple, cautious language.'
        : _promptController.text.trim();

    setState(() {
      _isAnalyzing = true;
      _analysisText = null;
      _analysisSource = 'pending';
    });

    try {
      final response = await http
          .post(
            Uri.parse('${AppEnv.baseUrl}/api/chatbot/message'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({
              'message': prompt,
              'history': const [],
              'attachment': {
                'name': _imageName ?? 'skin_scan.jpg',
                'mimeType': 'image/jpeg',
                'base64': base64Encode(_imageBytes!),
              },
            }),
          )
          .timeout(const Duration(seconds: 30));

      if (!mounted) return;

      final decoded = response.body.isNotEmpty
          ? jsonDecode(response.body) as Map<String, dynamic>
          : <String, dynamic>{};
      final reply = decoded['reply']?.toString().trim() ?? '';
      final source = decoded['source']?.toString().trim() ?? 'unknown';

      if (response.statusCode < 200 || response.statusCode >= 300 || reply.isEmpty) {
        throw Exception(decoded['message']?.toString() ?? 'Unable to analyze this scan right now.');
      }

      setState(() {
        _analysisText = reply;
        _analysisSource = source;
      });

      await SkinScanHistoryService.instance.addRecord(
        SkinScanHistoryRecord.fromAnalysis(
          imageName: _imageName ?? 'skin_scan.jpg',
          prompt: prompt,
          result: reply,
          source: source,
        ),
      );
    } catch (error) {
      if (!mounted) return;
      final clean = error.toString().replaceFirst('Exception: ', '');
      setState(() {
        _analysisText = clean;
        _analysisSource = 'fallback';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isAnalyzing = false;
        });
      }
    }
  }

  Future<void> _openGallery() async {
    await _pickImageFromFiles();
  }

  String _sourceLabel(String source) {
    if (source == 'fallback') return 'Fallback';
    if (source == 'pending') return 'Pending';
    return 'Real';
  }

  Color _sourceColor(String source) {
    if (source == 'fallback') return const Color(0xFFFFA07A);
    if (source == 'pending') return ColorsManager.textFieldFocusedColor;
    return const Color(0xFF0F9D58);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(l10n.t('scan.title')),
        backgroundColor: theme.appBarTheme.backgroundColor,
        surfaceTintColor: theme.appBarTheme.backgroundColor,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _HeroCard(
              title: l10n.t('scan.title'),
              subtitle: l10n.t('scan.subtitle'),
            ),
            const SizedBox(height: 14),
            _ActionGrid(
              onCameraTap: _openCamera,
              onGalleryTap: _openGallery,
            ),
            const SizedBox(height: 14),
            _TipCard(text: l10n.t('scan.tip')),
            const SizedBox(height: 14),
            _ImagePreviewCard(
              imageBytes: _imageBytes,
              imageName: _imageName,
              onClear: _imageBytes == null
                  ? null
                  : () {
                      setState(() {
                        _imageBytes = null;
                        _imageName = null;
                        _analysisText = null;
                        _analysisSource = 'pending';
                        _hasImage = false;
                      });
                    },
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _promptController,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: l10n.t('scan.prompt_hint'),
                filled: true,
                fillColor: theme.cardColor,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: theme.dividerColor),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: theme.dividerColor),
                ),
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _hasImage && !_isAnalyzing ? _analyzeImage : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: ColorsManager.greenColor,
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(52),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                icon: _isAnalyzing
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : const Icon(Icons.auto_awesome_outlined),
                label: Text(_isAnalyzing ? l10n.t('scan.analyzing') : l10n.t('scan.analyze')),
              ),
            ),
            const SizedBox(height: 18),
            if (_analysisText != null) ...[
              _ResultCard(
                result: _analysisText!,
                sourceLabel: _sourceLabel(_analysisSource),
                sourceColor: _sourceColor(_analysisSource),
              ),
              const SizedBox(height: 18),
            ],
            Text(
              l10n.t('scan.recent'),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            FutureBuilder<List<SkinScanHistoryRecord>>(
              future: SkinScanHistoryService.instance.loadHistory(),
              builder: (context, snapshot) {
                final items = snapshot.data ?? <SkinScanHistoryRecord>[];
                if (items.isEmpty) {
                  return _EmptyHistoryCard(message: l10n.t('history.empty'));
                }
                return Column(
                  children: items.take(3).map((item) => _HistoryMiniCard(record: item)).toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  final String title;
  final String subtitle;

  const _HeroCard({required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: Theme.of(context).brightness == Brightness.dark
              ? [const Color(0xFF111111), const Color(0xFF191919)]
              : [ColorsManager.greenColor, ColorsManager.green],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.document_scanner_outlined, color: Colors.white, size: 36),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            style: const TextStyle(color: Colors.white70, height: 1.45),
          ),
        ],
      ),
    );
  }
}

class _ActionGrid extends StatelessWidget {
  final VoidCallback onCameraTap;
  final VoidCallback onGalleryTap;

  const _ActionGrid({required this.onCameraTap, required this.onGalleryTap});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _ScanActionCard(
            icon: Icons.photo_camera_outlined,
            title: AppLocalizations.of(context).t('scan.camera'),
            subtitle: AppLocalizations.of(context).t('scan.camera_subtitle'),
            onTap: onCameraTap,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _ScanActionCard(
            icon: Icons.photo_library_outlined,
            title: AppLocalizations.of(context).t('scan.gallery'),
            subtitle: AppLocalizations.of(context).t('scan.gallery_subtitle'),
            onTap: onGalleryTap,
          ),
        ),
      ],
    );
  }
}

class _ScanActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ScanActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Theme.of(context).dividerColor),
        ),
        child: Column(
          children: [
            Icon(icon, color: ColorsManager.greenColor, size: 32),
            const SizedBox(height: 10),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Theme.of(context).textTheme.bodySmall?.color,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TipCard extends StatelessWidget {
  final String text;

  const _TipCard({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark ? const Color(0xFF111111) : const Color(0xFFEAF8F4),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Row(
        children: [
          const Icon(Icons.lightbulb_outline, color: ColorsManager.greenColor),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: TextStyle(color: Theme.of(context).textTheme.bodyMedium?.color),
            ),
          ),
        ],
      ),
    );
  }
}

class _ImagePreviewCard extends StatelessWidget {
  final Uint8List? imageBytes;
  final String? imageName;
  final VoidCallback? onClear;

  const _ImagePreviewCard({required this.imageBytes, required this.imageName, required this.onClear});

  @override
  Widget build(BuildContext context) {
    if (imageBytes == null) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 26, horizontal: 18),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Theme.of(context).dividerColor),
        ),
        child: Column(
          children: [
            const Icon(Icons.camera_alt_outlined, color: ColorsManager.greenColor, size: 42),
            const SizedBox(height: 10),
            Text(
              AppLocalizations.of(context).t('scan.no_image'),
              style: TextStyle(fontWeight: FontWeight.w700, color: Theme.of(context).textTheme.bodyMedium?.color),
            ),
            const SizedBox(height: 6),
            Text(
              AppLocalizations.of(context).t('scan.no_image_subtitle'),
              textAlign: TextAlign.center,
              style: TextStyle(color: Theme.of(context).textTheme.bodySmall?.color),
            ),
          ],
        ),
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Image.memory(
              imageBytes!,
              height: 240,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text(
                  imageName ?? 'skin_scan.jpg',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              if (onClear != null)
                TextButton.icon(
                  onPressed: onClear,
                  icon: const Icon(Icons.close),
                  label: Text(AppLocalizations.of(context).t('clear')),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  final String result;
  final String sourceLabel;
  final Color sourceColor;

  const _ResultCard({required this.result, required this.sourceLabel, required this.sourceColor});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark ? const Color(0xFF101010) : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                AppLocalizations.of(context).t('scan.result'),
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: sourceColor.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  sourceLabel,
                  style: TextStyle(color: sourceColor, fontWeight: FontWeight.w700, fontSize: 12),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(result, style: TextStyle(color: Theme.of(context).textTheme.bodyMedium?.color, height: 1.5)),
        ],
      ),
    );
  }
}

class _EmptyHistoryCard extends StatelessWidget {
  final String message;

  const _EmptyHistoryCard({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Column(
        children: [
          const Icon(Icons.inbox_outlined, size: 36, color: ColorsManager.greenColor),
          const SizedBox(height: 8),
          Text(message, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

class _HistoryMiniCard extends StatelessWidget {
  final SkinScanHistoryRecord record;

  const _HistoryMiniCard({required this.record});

  @override
  Widget build(BuildContext context) {
    final sourceColor = record.isFallback ? const Color(0xFFFFA07A) : const Color(0xFF0F9D58);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: sourceColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.camera_alt_outlined, color: sourceColor),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(record.imageName, style: const TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text(
                  record.shortResult,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: Theme.of(context).textTheme.bodySmall?.color),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _Chip(label: record.sourceLabel, color: sourceColor),
                    const SizedBox(width: 8),
                    Text(
                      '${record.createdAt.month}/${record.createdAt.day}/${record.createdAt.year}',
                      style: TextStyle(color: Theme.of(context).textTheme.bodySmall?.color, fontSize: 12),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final Color color;

  const _Chip({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 11)),
    );
  }
}
