import 'package:flutter/material.dart';

import '../../core/resources/ColorsManager.dart';
import '../../core/resources/RoutesManager.dart';
import '../../core/services/subscription_service.dart';
import '../../l10n/app_localizations.dart';

class PremiumSuccessScreen extends StatefulWidget {
  final String method;

  const PremiumSuccessScreen({super.key, required this.method});

  @override
  State<PremiumSuccessScreen> createState() => _PremiumSuccessScreenState();
}

class _PremiumSuccessScreenState extends State<PremiumSuccessScreen> {
  bool _saved = false;

  @override
  void initState() {
    super.initState();
    _save();
  }

  Future<void> _save() async {
    await SubscriptionService.instance.activatePremium(paymentMethod: widget.method);
    if (!mounted) return;
    setState(() => _saved = true);
  }

  void _goHome() {
    Navigator.pushNamedAndRemoveUntil(context, RoutesManager.HomeScreen, (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: ColorsManager.greenColor,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Container(
              constraints: const BoxConstraints(maxWidth: 360),
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 22),
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(28),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      color: ColorsManager.greenColor,
                      borderRadius: BorderRadius.circular(36),
                    ),
                    child: const Icon(Icons.check, color: Colors.white, size: 40),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    l10n.t('payment.success_title'),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: theme.textTheme.bodyLarge?.color,
                      fontSize: 26,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    _saved
                        ? l10n.t('payment.success_message').replaceFirst('{method}', widget.method)
                        : l10n.t('payment.saving'),
                    textAlign: TextAlign.center,
                    style: TextStyle(color: theme.textTheme.bodyMedium?.color, height: 1.5),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Theme.of(context).brightness == Brightness.dark ? const Color(0xFF111111) : const Color(0xFFEAF8F4),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.workspace_premium_outlined, color: ColorsManager.greenColor),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            l10n.t('payment.success_badge'),
                            style: TextStyle(color: theme.textTheme.bodyMedium?.color),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _goHome,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: ColorsManager.greenColor,
                        foregroundColor: Colors.white,
                        minimumSize: const Size.fromHeight(52),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      child: Text(l10n.t('payment.go_home')),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextButton(
                    onPressed: () {
                      Navigator.pushNamed(context, RoutesManager.HistoryScreen);
                    },
                    child: Text(l10n.t('payment.view_history')),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
