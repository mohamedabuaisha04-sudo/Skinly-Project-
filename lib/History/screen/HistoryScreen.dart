import 'package:flutter/material.dart';

import '../../core/resources/ColorsManager.dart';
import '../../core/resources/RoutesManager.dart';
import '../../core/services/skin_scan_history_service.dart';
import '../../l10n/app_localizations.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  late Future<List<SkinScanHistoryRecord>> _historyFuture;

  @override
  void initState() {
    super.initState();
    _historyFuture = SkinScanHistoryService.instance.loadHistory();
  }

  Future<void> _reload() async {
    setState(() {
      _historyFuture = SkinScanHistoryService.instance.loadHistory();
    });
  }

  Future<void> _clearHistory() async {
    await SkinScanHistoryService.instance.clearHistory();
    await _reload();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(l10n.t('history.title')),
        backgroundColor: theme.appBarTheme.backgroundColor,
        surfaceTintColor: theme.appBarTheme.backgroundColor,
        actions: [
          TextButton.icon(
            onPressed: _clearHistory,
            icon: const Icon(Icons.delete_outline),
            label: Text(l10n.t('history.clear')),
          ),
        ],
      ),
      body: FutureBuilder<List<SkinScanHistoryRecord>>(
        future: _historyFuture,
        builder: (context, snapshot) {
          final records = snapshot.data ?? <SkinScanHistoryRecord>[];
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          return RefreshIndicator(
            onRefresh: _reload,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _HeaderCard(recordCount: records.length),
                const SizedBox(height: 14),
                if (records.isEmpty)
                  _EmptyState(onStartScan: () {
                    Navigator.pushNamed(context, RoutesManager.SkinScanScreen);
                  })
                else
                  ...records.map((record) => _HistoryCard(record: record)),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _HeaderCard extends StatelessWidget {
  final int recordCount;

  const _HeaderCard({required this.recordCount});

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
          const Icon(Icons.history, color: Colors.white, size: 34),
          const SizedBox(height: 10),
          Text(
            'Skin scan history',
            style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(
            '$recordCount saved scans',
            style: const TextStyle(color: Colors.white70),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final VoidCallback onStartScan;

  const _EmptyState({required this.onStartScan});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Column(
        children: [
          const Icon(Icons.inbox_outlined, color: ColorsManager.greenColor, size: 42),
          const SizedBox(height: 10),
          Text(
            AppLocalizations.of(context).t('history.empty'),
            textAlign: TextAlign.center,
            style: TextStyle(color: Theme.of(context).textTheme.bodyMedium?.color),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: onStartScan,
              style: ElevatedButton.styleFrom(
                backgroundColor: ColorsManager.greenColor,
                foregroundColor: Colors.white,
              ),
              icon: const Icon(Icons.photo_camera_outlined),
              label: Text(AppLocalizations.of(context).t('start.scan')),
            ),
          ),
        ],
      ),
    );
  }
}

class _HistoryCard extends StatelessWidget {
  final SkinScanHistoryRecord record;

  const _HistoryCard({required this.record});

  @override
  Widget build(BuildContext context) {
    final sourceColor = record.isFallback ? const Color(0xFFFFA07A) : const Color(0xFF0F9D58);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: sourceColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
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
                      record.createdAt.toLocal().toString().split('.').first,
                      style: TextStyle(color: Theme.of(context).textTheme.bodySmall?.color, fontSize: 12),
                    ),
                  ],
                ),
              ),
              _Chip(label: record.sourceLabel, color: sourceColor),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            record.prompt,
            style: TextStyle(
              color: Theme.of(context).textTheme.bodySmall?.color,
              fontStyle: FontStyle.italic,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            record.result,
            style: TextStyle(color: Theme.of(context).textTheme.bodyMedium?.color, height: 1.45),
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
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w700),
      ),
    );
  }
}
