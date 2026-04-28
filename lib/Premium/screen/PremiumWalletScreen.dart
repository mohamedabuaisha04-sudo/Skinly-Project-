import 'package:flutter/material.dart';

import '../../core/resources/ColorsManager.dart';
import '../../core/resources/RoutesManager.dart';
import '../../l10n/app_localizations.dart';

class PremiumWalletScreen extends StatefulWidget {
  const PremiumWalletScreen({super.key});

  @override
  State<PremiumWalletScreen> createState() => _PremiumWalletScreenState();
}

class _PremiumWalletScreenState extends State<PremiumWalletScreen> {
  final TextEditingController _phoneController = TextEditingController(text: '01012345678');
  String _wallet = 'Vodafone Cash';

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  void _pay() {
    Navigator.pushNamed(
      context,
      RoutesManager.PremiumSuccessScreen,
      arguments: 'Mobile Wallet',
    );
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
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 20),
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(28),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        l10n.t('wallet.title'),
                        style: TextStyle(
                          color: theme.textTheme.bodyLarge?.color,
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.t('wallet.subtitle'),
                    style: TextStyle(color: theme.textTheme.bodySmall?.color),
                  ),
                  const SizedBox(height: 18),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      _WalletChip(label: 'Vodafone Cash', selected: _wallet == 'Vodafone Cash', onTap: () => setState(() => _wallet = 'Vodafone Cash')),
                      _WalletChip(label: 'Etisalat Cash', selected: _wallet == 'Etisalat Cash', onTap: () => setState(() => _wallet = 'Etisalat Cash')),
                      _WalletChip(label: 'Orange Cash', selected: _wallet == 'Orange Cash', onTap: () => setState(() => _wallet = 'Orange Cash')),
                      _WalletChip(label: 'WE Pay', selected: _wallet == 'WE Pay', onTap: () => setState(() => _wallet = 'WE Pay')),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Text(
                    l10n.t('wallet.phone_number'),
                    style: TextStyle(color: theme.textTheme.bodySmall?.color),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.phone_outlined),
                      filled: true,
                      fillColor: Theme.of(context).brightness == Brightness.dark ? const Color(0xFF101010) : Colors.white,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.t('wallet.otp_notice'),
                    style: TextStyle(color: theme.textTheme.bodySmall?.color, fontSize: 12),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEAF2FF),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.lock_outline, color: Color(0xFF3366FF)),
                        const SizedBox(width: 10),
                        Expanded(child: Text(l10n.t('wallet.secure_info'), style: const TextStyle(color: Color(0xFF3355AA)))),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Theme.of(context).brightness == Brightness.dark ? const Color(0xFF111111) : const Color(0xFFF7F8FB),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(l10n.t('premium.summary.plan'), style: TextStyle(color: theme.textTheme.bodySmall?.color)),
                            const SizedBox(height: 8),
                            Text(l10n.t('premium.summary.billing'), style: TextStyle(color: theme.textTheme.bodySmall?.color)),
                          ],
                        ),
                        const Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text('199 EGP', style: TextStyle(fontWeight: FontWeight.w700)),
                            SizedBox(height: 8),
                            Text('Monthly'),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _pay,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: ColorsManager.greenColor,
                        foregroundColor: Colors.white,
                        minimumSize: const Size.fromHeight(52),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      child: Text(l10n.t('wallet.pay_button')),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Center(
                    child: TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text(l10n.t('premium.subscription.maybe_later')),
                    ),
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

class _WalletChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _WalletChip({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFFFEBF0) : Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: selected ? Colors.red : Theme.of(context).dividerColor),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.red : Theme.of(context).textTheme.bodyMedium?.color,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
